import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../mock_data/nassau_seed.dart';
import '../models/admin_place.dart';
import '../shared/utils/photo_files.dart';

/// Admin only: places added straight to the public catalog. Firestore and
/// Storage rules independently require the admin claim.
class FirebaseAdminPlacesService {
  FirebaseAdminPlacesService({FirebaseFirestore? firestore, FirebaseStorage? storage})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> get _catalog => _firestore.collection('catalog');

  /// Every admin-added place, drafts included, newest names first sorted A-Z.
  Stream<List<AdminPlace>> watchPlaces() => _catalog
      .where('source', isEqualTo: 'admin')
      .snapshots()
      .map((snapshot) {
        final places = [
          for (final doc in snapshot.docs)
            AdminPlace.fromCatalogJson(doc.id, Map<String, Object?>.from(doc.data())),
        ]..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        return places;
      });

  String newId() => _catalog.doc().id;

  /// Saves a place. Publishing needs a cover photo and description. The first
  /// time a place goes live it gets a "New" tag and a published time.
  Future<void> save(AdminPlace place) async {
    final problem = place.problem(forPublishing: place.published);
    if (problem != null) throw StateError(problem);
    final ref = _catalog.doc(place.id);
    final existing = await ref.get();
    final wasLive = existing.data()?['publishedAt'] != null;
    await ref.set({
      ...place.toCatalogJson(),
      if (place.published && !wasLive) ...{
        'displayStatus': 'New',
        'publishedAt': FieldValue.serverTimestamp(),
      } else if (wasLive) ...{
        'displayStatus': existing.data()?['displayStatus'] ?? '',
        'publishedAt': existing.data()?['publishedAt'],
      },
    });
  }

  Future<void> delete(String id) => _catalog.doc(id).delete();

  /// Uploads one photo to the public admin folder and returns its address.
  Future<String> uploadPhoto({
    required String placeId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    final extension = photoExtension(fileName);
    if (extension == null) throw StateError('Use a JPEG, PNG or WebP photo.');
    if (bytes.isEmpty) throw StateError('That photo appears to be empty.');
    if (bytes.length > maxPhotoBytes) throw StateError('Each photo must be under 5 MB.');
    final ref = _storage.ref('public/admin/$placeId/${newPhotoFileName(extension)}');
    await ref.putData(
      bytes,
      SettableMetadata(contentType: photoContentType(extension)),
    );
    return ref.getDownloadURL();
  }

  /// Adds the Nassau starter places as drafts, skipping any that already
  /// exist so a second tap never overwrites edits. Returns how many were added.
  Future<int> addNassauStarters() async {
    var added = 0;
    for (final place in nassauSeedPlaces) {
      final ref = _catalog.doc(place.id);
      if ((await ref.get()).exists) continue;
      await ref.set(place.toCatalogJson());
      added++;
    }
    return added;
  }
}
