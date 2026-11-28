import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../shared/utils/contact_links.dart';
import '../shared/utils/web_link.dart';
import '../models/business_profile.dart';

/// Firestore operations for owner-submitted business profiles and experiences.
/// Publishing remains an admin review action enforced by Firestore Rules.
class FirebaseBusinessService {
  FirebaseBusinessService({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _functions =
           functions ?? FirebaseFunctions.instanceFor(region: 'us-central1');

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  Future<void> _manage({
    required String uid,
    required String experienceId,
    required String action,
    String? message,
    DateTime? endsAt,
    String? photoUrl,
  }) async {
    try {
      await _functions.httpsCallable('manageExperience').call({
        'businessId': uid,
        'experienceId': experienceId,
        'action': action,
        'message': ?message,
        'photoUrl': ?photoUrl,
        if (action == 'set_end_date')
          'endsAt': endsAt?.toUtc().toIso8601String(),
      });
    } on FirebaseFunctionsException catch (error) {
      // Server messages are written for owners ("The end date must be in the
      // future."), so they are safe to show as they are.
      throw StateError(error.message ?? 'Could not update this experience.');
    }
  }

  /// Makes one of the experience's already-approved photos the cover. Takes
  /// effect right away and needs no review, because it adds no new content.
  Future<void> setCoverPhoto({
    required String uid,
    required String experienceId,
    required String photoUrl,
  }) => _manage(
    uid: uid,
    experienceId: experienceId,
    action: 'set_cover',
    photoUrl: photoUrl,
  );

  /// Fixes the business name. It applies right away, and a Cloud Function
  /// copies it onto the business's public listings.
  Future<void> renameBusiness({required String uid, required String name}) async {
    final cleaned = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty || cleaned.length > 100) {
      throw StateError('Enter a business name up to 100 characters.');
    }
    await _business(uid).update({'name': cleaned});
  }

  /// A fresh experience id, so photos can be uploaded to their folder before
  /// the experience itself is submitted.
  String newExperienceId(String uid) =>
      _business(uid).collection('experiences').doc().id;

  /// Takes a live experience off the public list for now. Travelers who saved
  /// it see it as temporarily unavailable, with [message] if given.
  Future<void> hideExperience({
    required String uid,
    required String experienceId,
    String message = '',
  }) => _manage(
    uid: uid,
    experienceId: experienceId,
    action: 'hide',
    message: message,
  );

  Future<void> showExperience({
    required String uid,
    required String experienceId,
  }) => _manage(uid: uid, experienceId: experienceId, action: 'unhide');

  /// Permanently deletes an experience. Travelers who saved it see it as no
  /// longer available, with [message] if given.
  Future<void> deleteExperience({
    required String uid,
    required String experienceId,
    String message = '',
  }) => _manage(
    uid: uid,
    experienceId: experienceId,
    action: 'delete',
    message: message,
  );

  /// Sets or (with null) clears the date after which the experience ends on
  /// its own. A new date on an ended experience runs it again.
  Future<void> setEndDate({
    required String uid,
    required String experienceId,
    required DateTime? endsAt,
  }) => _manage(
    uid: uid,
    experienceId: experienceId,
    action: 'set_end_date',
    endsAt: endsAt,
  );

  DocumentReference<Map<String, dynamic>> _business(String uid) =>
      _firestore.collection('businesses').doc(uid);

  /// The id of the business this account owns, or null if it has none yet.
  /// A business made by signing up has the account's own id; one that was
  /// claimed keeps the id it was given, so the id is looked up, not assumed.
  Stream<String?> watchOwnedBusinessId(String uid) => _firestore
      .collection('businesses')
      .where('ownerUid', isEqualTo: uid)
      .limit(1)
      .snapshots()
      .map((snapshot) => snapshot.docs.isEmpty ? null : snapshot.docs.first.id);

  Stream<DocumentSnapshot<Map<String, dynamic>>> watchBusiness(String uid) =>
      _business(uid).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchExperiences(String uid) =>
      _business(uid).collection('experiences').snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchDailyAnalytics({
    required String businessId,
    required String listingId,
    required int days,
  }) {
    final now = DateTime.now().toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    final firstDay = today.subtract(Duration(days: days - 1));
    return _business(businessId)
        .collection('analytics')
        .doc(listingId)
        .collection('daily')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(firstDay))
        .orderBy('date')
        .snapshots();
  }

  /// Lifetime per-listing figures (for example unique sharers). The document
  /// may not exist until the first share is recorded.
  Stream<DocumentSnapshot<Map<String, dynamic>>> watchAnalyticsSummary({
    required String businessId,
    required String listingId,
  }) => _business(businessId).collection('analytics').doc(listingId).snapshots();

  Future<void> createBusiness({
    required String uid,
    required String name,
    required String email,
    required String phone,
    required String website,
    required String instagram,
  }) async {
    final reference = _business(uid);
    final existing = await reference.get();
    if (existing.exists) {
      throw StateError('A business profile already exists for this account.');
    }
    await reference.set({
      'schemaVersion': BusinessProfile.schemaVersion,
      'id': uid,
      'ownerUid': uid,
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      'website': website.trim(),
      'instagram': instagram.trim(),
      'status': 'pending_review',
      'verified': false,
      'subscriptionTier': 'free',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<String> submitExperience({
    required String uid,
    required String title,
    required String description,
    required String category,
    required String subcategory,
    required String destinationId,
    required String destination,
    required String location,
    required String price,
    required String imageUrl,
    String address = '',
    String website = '',
    String bookingUrl = '',
    String phone = '',
    String hours = '',
    String schedule = '',
    List<String> photos = const [],
    String whyYoullLoveIt = '',
    List<String> perfectFor = const [],
    List<String> features = const [],
    double? latitude,
    double? longitude,
    String highlight = '',
    String whatsapp = '',
    String instagram = '',
    String? id,
  }) async {
    final reference = _business(uid)
        .collection('experiences')
        .doc(id ?? _business(uid).collection('experiences').doc().id);
    final experience = BusinessExperience(
      id: reference.id,
      title: title.trim(),
      description: description.trim(),
      category: category.trim(),
      subcategory: subcategory.trim(),
      destinationId: destinationId,
      destination: destination,
      location: location.trim(),
      price: price.trim(),
      imageUrl: imageUrl.trim(),
      status: 'pending_review',
      address: address.trim(),
      website: normalizeWebLink(website),
      bookingUrl: normalizeWebLink(bookingUrl),
      phone: phone.trim(),
      hours: hours.trim(),
      schedule: schedule.trim(),
      photos: photos,
      whyYoullLoveIt: whyYoullLoveIt.trim(),
      perfectFor: perfectFor,
      features: features,
      latitude: latitude,
      longitude: longitude,
      highlight: highlight.trim(),
      whatsapp: normalizeWhatsapp(whatsapp),
      instagram: normalizeInstagram(instagram),
    );
    await reference.set({
      ...experience.toJson(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return reference.id;
  }

  /// Updates an in-review experience or resubmits a rejected one.
  /// Published records are read-only here so their public catalog copy cannot
  /// drift from the moderated submission.
  /// Proposes changes to a live experience. The live version keeps showing
  /// to travelers until an admin approves the revision.
  Future<void> submitRevision({
    required String uid,
    required String experienceId,
    required ExperienceRevision revision,
  }) async {
    final reference = _business(uid).collection('experiences').doc(experienceId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) {
        throw StateError('This experience no longer exists.');
      }
      if (snapshot.data()?['status'] != 'published') {
        throw StateError('Only live experiences use review for changes.');
      }
      transaction.update(reference, {
        'pendingRevision': revision.normalized().toJson(),
        'revisionStatus': 'pending_review',
        'revisionNote': '',
        'revisionSubmittedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Withdraws a pending revision or discards a rejected one. The live
  /// experience is not touched.
  Future<void> withdrawRevision({
    required String uid,
    required String experienceId,
  }) => _business(uid).collection('experiences').doc(experienceId).update({
    'pendingRevision': FieldValue.delete(),
    'revisionStatus': FieldValue.delete(),
    'revisionNote': FieldValue.delete(),
    'revisionSubmittedAt': FieldValue.delete(),
    'updatedAt': FieldValue.serverTimestamp(),
  });

  Future<void> updateExperience({
    required String uid,
    required BusinessExperience experience,
  }) async {
    final reference = _business(uid)
        .collection('experiences')
        .doc(experience.id);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) {
        throw StateError('This experience no longer exists.');
      }
      final status = snapshot.data()?['status'];
      if (status != 'pending_review' && status != 'rejected') {
        throw StateError('Published experiences cannot be edited here.');
      }
      final resubmitting = status == 'rejected';
      transaction.update(reference, {
        'title': experience.title.trim(),
        'description': experience.description.trim(),
        'category': experience.category.trim(),
        'subcategory': experience.subcategory.trim(),
        'destinationId': experience.destinationId,
        'destination': experience.destination,
        'location': experience.location.trim(),
        'price': experience.price.trim(),
        'imageUrl': experience.imageUrl.trim(),
        'address': experience.address.trim(),
        'website': normalizeWebLink(experience.website),
        'bookingUrl': normalizeWebLink(experience.bookingUrl),
        'phone': experience.phone.trim(),
        'hours': experience.hours.trim(),
        'schedule': experience.schedule.trim(),
        'photos': experience.photos,
        'whyYoullLoveIt': experience.whyYoullLoveIt.trim(),
        'perfectFor': experience.perfectFor,
        'features': experience.features,
        'latitude': experience.latitude ?? FieldValue.delete(),
        'longitude': experience.longitude ?? FieldValue.delete(),
        'highlight': experience.highlight.trim(),
        'whatsapp': normalizeWhatsapp(experience.whatsapp),
        'instagram': normalizeInstagram(experience.instagram),
        'updatedAt': FieldValue.serverTimestamp(),
        if (resubmitting) ...{
          'status': 'pending_review',
          'reviewNote': '',
          'reviewedAt': null,
          'reviewedBy': null,
        },
      });
    });
  }
}
