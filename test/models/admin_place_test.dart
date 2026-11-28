import 'package:discoverease/mock_data/nassau_seed.dart';
import 'package:discoverease/models/admin_place.dart';
import 'package:discoverease/models/experience_options.dart';
import 'package:discoverease/models/listing.dart';
import 'package:flutter_test/flutter_test.dart';

AdminPlace place({
  String title = 'Test Beach',
  String category = 'Activities',
  String destinationId = 'nassau',
  String imageUrl = '',
  String description = '',
  double? latitude,
  double? longitude,
  bool published = false,
}) => AdminPlace(
  id: 'p1',
  title: title,
  category: category,
  destinationId: destinationId,
  destination: 'Nassau',
  imageUrl: imageUrl,
  description: description,
  latitude: latitude,
  longitude: longitude,
  published: published,
);

void main() {
  group('AdminPlace.problem', () {
    test('a draft needs only a name, category and destination', () {
      expect(place().problem(), isNull);
      expect(place(title: '  ').problem(), isNotNull);
      expect(place(category: 'Nope').problem(), isNotNull);
      expect(place(destinationId: '').problem(), isNotNull);
    });

    test('publishing needs a cover photo and a description', () {
      expect(place().problem(forPublishing: true), contains('cover photo'));
      expect(
        place(imageUrl: 'https://x/a.jpg').problem(forPublishing: true),
        contains('description'),
      );
      expect(
        place(
          imageUrl: 'https://x/a.jpg',
          description: 'A lovely public beach near the port.',
        ).problem(forPublishing: true),
        isNull,
      );
    });

    test('contact buttons must be valid when filled in', () {
      AdminPlace withContact({String whatsapp = '', String instagram = ''}) =>
          place().copyWith(whatsapp: whatsapp, instagram: instagram);
      expect(withContact(whatsapp: '+1 242 555 1234', instagram: '@nassau.eats').problem(), isNull);
      expect(withContact(whatsapp: 'call me').problem(), contains('WhatsApp'));
      expect(withContact(instagram: 'has space').problem(), contains('Instagram'));
      final json = withContact(whatsapp: '+1 242 555 1234', instagram: '@nassau.eats').toCatalogJson();
      expect(json['whatsapp'], '12425551234');
      expect(json['instagram'], 'nassau.eats');
    });

    test('the map pin needs both numbers and sensible values', () {
      expect(place(latitude: 25.0).problem(), isNotNull);
      expect(place(latitude: 95, longitude: 10).problem(), isNotNull);
      expect(place(latitude: 25.0, longitude: -77.3).problem(), isNull);
    });
  });

  group('catalog shape', () {
    test('a draft stays out of the public catalog and marks its source', () {
      final json = place().toCatalogJson();
      expect(json['status'], 'draft');
      expect(json['source'], 'admin');
      expect(json.containsKey('businessId'), isFalse);
      expect(json.containsKey('latitude'), isFalse);
    });

    test('round trips and is readable as an ordinary listing', () {
      final original = place(
        imageUrl: 'https://x/a.jpg',
        description: 'A lovely public beach near the port.',
        latitude: 25.0,
        longitude: -77.3,
        published: true,
      ).copyWith(subcategories: ['Beach', 'Water Sports'], areaId: 'cable-beach', location: 'Cable Beach');
      final json = original.toCatalogJson();
      expect(json['status'], 'published');
      final back = AdminPlace.fromCatalogJson('p1', json);
      expect(back.title, 'Test Beach');
      expect(back.subcategories, ['Beach', 'Water Sports']);
      expect(back.areaId, 'cable-beach');
      expect(back.published, isTrue);
      expect(back.latitude, 25.0);

      final listing = Listing.fromCatalogJson({...json, 'id': 'p1'});
      expect(listing.title, 'Test Beach');
      expect(listing.businessId, isNull);
      expect(listing.location, 'Cable Beach');
      expect(listing.imageUrl, 'https://x/a.jpg');
    });
  });

  group('Nassau starter places', () {
    test('are valid unpublished drafts with unique ids', () {
      expect(nassauSeedPlaces.length, greaterThanOrEqualTo(10));
      final ids = nassauSeedPlaces.map((p) => p.id).toSet();
      expect(ids.length, nassauSeedPlaces.length);
      for (final p in nassauSeedPlaces) {
        expect(p.problem(), isNull, reason: p.title);
        expect(p.published, isFalse, reason: p.title);
        expect(p.imageUrl, isEmpty, reason: p.title);
        expect(p.destinationId, 'nassau');
        expect(p.latitude, isNotNull, reason: p.title);
        expect(p.perfectFor.length, lessThanOrEqualTo(maxTagChoices), reason: p.title);
        expect(p.subcategories.length, lessThanOrEqualTo(maxSubcategories), reason: p.title);
        // Seeds never invent contact details or prices.
        expect(p.phone, isEmpty);
        expect(p.hours, isEmpty);
        expect(p.price, isEmpty);
      }
    });

    test('only use areas and types that exist', () {
      const areas = {'downtown-nassau', 'paradise-island', 'cable-beach', 'west-nassau', 'nassau'};
      final allTypes = {for (final list in subcategoryOptions.values) ...list};
      for (final p in nassauSeedPlaces) {
        expect(areas, contains(p.areaId), reason: p.title);
        expect(placeCategories, contains(p.category), reason: p.title);
        for (final type in p.subcategories) {
          expect(allTypes, contains(type), reason: '${p.title}: $type');
        }
      }
    });
  });
}
