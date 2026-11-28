import 'package:discoverease/models/business_profile.dart';
import 'package:discoverease/models/listing.dart';
import 'package:flutter_test/flutter_test.dart';

BusinessExperience live({String whatsapp = '', String instagram = ''}) => BusinessExperience(
  id: 'e1',
  title: 'Fish Fry',
  description: 'Local seafood',
  category: 'Dining',
  subcategory: 'Seafood',
  destinationId: 'nassau',
  destination: 'Nassau',
  location: 'Arawak Cay',
  price: r'$$',
  imageUrl: 'https://x/a.jpg',
  status: 'published',
  whatsapp: whatsapp,
  instagram: instagram,
);

ExperienceRevision revision({String whatsapp = '', String instagram = ''}) => ExperienceRevision(
  title: 'Fish Fry',
  description: 'Local seafood',
  category: 'Dining',
  subcategory: 'Seafood',
  destinationId: 'nassau',
  destination: 'Nassau',
  location: 'Arawak Cay',
  price: r'$$',
  imageUrl: 'https://x/a.jpg',
  whatsapp: whatsapp,
  instagram: instagram,
);

void main() {
  test('contact buttons round trip through an experience and its revision', () {
    final experience = live(whatsapp: '12425551234', instagram: 'fish.fry');
    final json = experience.toJson();
    expect(json['whatsapp'], '12425551234');
    expect(json['instagram'], 'fish.fry');
    final back = BusinessExperience.fromJson({...json, 'schemaVersion': 1});
    expect(back.whatsapp, '12425551234');
    expect(back.instagram, 'fish.fry');

    final rev = ExperienceRevision.fromExperience(experience);
    expect(rev.whatsapp, '12425551234');
    expect(ExperienceRevision.fromJson(rev.toJson()).instagram, 'fish.fry');
  });

  test('older records without the fields load with empty contacts', () {
    final old = BusinessExperience.fromJson({
      'schemaVersion': 1,
      'id': 'e1',
      'title': 'T',
      'category': 'Dining',
      'destinationId': 'nassau',
      'destination': 'Nassau',
    });
    expect(old.whatsapp, isEmpty);
    expect(old.instagram, isEmpty);
  });

  test('a revision saves typed values in their stored form', () {
    final normalized = revision(whatsapp: '+1 (242) 555-1234', instagram: '@Fish.Fry').normalized();
    expect(normalized.whatsapp, '12425551234');
    expect(normalized.instagram, 'Fish.Fry');
  });

  test('changing contacts shows up for the reviewer', () {
    final changes = revision(
      whatsapp: '+1 242 555 1234',
      instagram: '@fish.fry',
    ).changesFrom(live());
    expect(changes.map((c) => c.label), containsAll(['WhatsApp', 'Instagram']));
    expect(changes.firstWhere((c) => c.label == 'WhatsApp').after, '12425551234');
    expect(
      revision(whatsapp: '12425551234').changesFrom(live(whatsapp: '12425551234')),
      isEmpty,
    );
  });

  test('a catalog listing carries its contact buttons', () {
    final listing = Listing.fromCatalogJson({
      'id': 'l1',
      'title': 'Fish Fry',
      'category': 'Dining',
      'subcategory': 'Seafood',
      'destinationId': 'nassau',
      'destination': 'Nassau',
      'location': 'Arawak Cay',
      'price': r'$$',
      'status': 'published',
      'whatsapp': '12425551234',
      'instagram': 'fish.fry',
    });
    expect(listing.whatsapp, '12425551234');
    expect(listing.instagram, 'fish.fry');
    expect(
      Listing.fromCatalogJson({'id': 'l2', 'title': 'x'}).whatsapp,
      isEmpty,
    );
  });
}
