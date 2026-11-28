import '../shared/utils/contact_links.dart';
import 'experience_options.dart';

const List<String> placeCategories = [
  'Activities',
  'Dining',
  'Tours',
  'Entertainment',
  'Shopping',
  'Other',
];

/// A public place an admin adds directly (no business account behind it yet).
/// It lives in the public `catalog` like any approved experience, marked
/// `source: 'admin'`, and stays a draft until it has a cover photo and the
/// admin publishes it. A business can claim it later.
class AdminPlace {
  const AdminPlace({
    required this.id,
    required this.title,
    required this.category,
    this.subcategories = const [],
    required this.destinationId,
    required this.destination,
    this.areaId,
    this.location = '',
    this.address = '',
    this.phone = '',
    this.whatsapp = '',
    this.instagram = '',
    this.website = '',
    this.hours = '',
    this.price = '',
    this.description = '',
    this.whyYoullLoveIt = '',
    this.perfectFor = const [],
    this.imageUrl = '',
    this.gallery = const [],
    this.latitude,
    this.longitude,
    this.published = false,
  });

  final String id;
  final String title;
  final String category;
  final List<String> subcategories;
  final String destinationId;
  final String destination;
  final String? areaId;

  /// Neighbourhood or area name shown on cards ("Downtown Nassau").
  final String location;
  final String address;
  final String phone;
  final String whatsapp;
  final String instagram;
  final String website;
  final String hours;
  final String price;
  final String description;
  final String whyYoullLoveIt;
  final List<String> perfectFor;
  final String imageUrl;
  final List<String> gallery;
  final double? latitude;
  final double? longitude;
  final bool published;

  static const int titleMax = 80;
  static const int descriptionMax = 1200;

  /// Why this place cannot be saved (or published) yet, or null if it is fine.
  /// Drafts only need a name, a type and a destination; publishing also needs
  /// a cover photo and a description so travelers never see an empty card.
  String? problem({bool forPublishing = false}) {
    if (title.trim().isEmpty) return 'Add a name.';
    if (title.trim().length > titleMax) return 'The name is too long.';
    if (!placeCategories.contains(category)) return 'Pick a category.';
    if (destinationId.isEmpty) return 'Pick a destination.';
    if (description.length > descriptionMax) return 'The description is too long.';
    if (whatsapp.trim().isNotEmpty && !isValidWhatsapp(whatsapp)) {
      return 'Enter the WhatsApp number with its country code, for example +1 242 555 1234.';
    }
    if (instagram.trim().isNotEmpty && !isValidInstagram(instagram)) {
      return 'Enter an Instagram handle like @yourplace, or a profile link.';
    }
    if (latitude != null && latitude!.abs() > 90) return 'Latitude must be between -90 and 90.';
    if (longitude != null && longitude!.abs() > 180) return 'Longitude must be between -180 and 180.';
    if ((latitude == null) != (longitude == null)) {
      return 'Add both latitude and longitude, or neither.';
    }
    if (forPublishing) {
      if (imageUrl.isEmpty) return 'Add a cover photo before publishing.';
      if (description.trim().length < 20) return 'Add a short description before publishing.';
    }
    return null;
  }

  AdminPlace copyWith({
    String? title,
    String? category,
    List<String>? subcategories,
    String? destinationId,
    String? destination,
    String? areaId,
    String? location,
    String? address,
    String? phone,
    String? whatsapp,
    String? instagram,
    String? website,
    String? hours,
    String? price,
    String? description,
    String? whyYoullLoveIt,
    List<String>? perfectFor,
    String? imageUrl,
    List<String>? gallery,
    double? latitude,
    double? longitude,
    bool clearPin = false,
    bool? published,
  }) => AdminPlace(
    id: id,
    title: title ?? this.title,
    category: category ?? this.category,
    subcategories: subcategories ?? this.subcategories,
    destinationId: destinationId ?? this.destinationId,
    destination: destination ?? this.destination,
    areaId: areaId ?? this.areaId,
    location: location ?? this.location,
    address: address ?? this.address,
    phone: phone ?? this.phone,
    whatsapp: whatsapp ?? this.whatsapp,
    instagram: instagram ?? this.instagram,
    website: website ?? this.website,
    hours: hours ?? this.hours,
    price: price ?? this.price,
    description: description ?? this.description,
    whyYoullLoveIt: whyYoullLoveIt ?? this.whyYoullLoveIt,
    perfectFor: perfectFor ?? this.perfectFor,
    imageUrl: imageUrl ?? this.imageUrl,
    gallery: gallery ?? this.gallery,
    latitude: clearPin ? null : latitude ?? this.latitude,
    longitude: clearPin ? null : longitude ?? this.longitude,
    published: published ?? this.published,
  );

  /// The catalog document. Same shape the approval flow writes, so the rest
  /// of the app treats it as any other listing. `publishedAt` is added by the
  /// service when it first goes live.
  Map<String, Object?> toCatalogJson() => {
    'schemaVersion': 1,
    'id': id,
    'source': 'admin',
    'businessName': '',
    'title': title.trim(),
    'subtitle': location,
    'category': category,
    'subcategory': subcategories.join(', '),
    'destinationId': destinationId,
    'destination': destination,
    'areaId': ?areaId,
    'location': location,
    'address': address.trim(),
    'website': website.trim(),
    'bookingUrl': '',
    'phone': phone.trim(),
    'whatsapp': normalizeWhatsapp(whatsapp),
    'instagram': normalizeInstagram(instagram),
    'hours': hours.trim(),
    'schedule': '',
    'imageUrl': imageUrl,
    'gallery': gallery,
    'rating': null,
    'reviewCount': 0,
    'price': price,
    'status': published ? 'published' : 'draft',
    'description': description.trim(),
    'whyYoullLoveIt': whyYoullLoveIt.trim(),
    'perfectFor': perfectFor,
    'features': <String>[],
    'latitude': ?latitude,
    'longitude': ?longitude,
    'highlight': '',
    'pairedListingIds': <String>[],
    'continueDayIds': <String>[],
  };

  factory AdminPlace.fromCatalogJson(String id, Map<String, Object?> json) {
    String text(String key) => json[key] is String ? json[key] as String : '';
    List<String> strings(String key) => json[key] is List
        ? (json[key] as List).whereType<String>().toList(growable: false)
        : const [];
    double? number(String key) => json[key] is num ? (json[key] as num).toDouble() : null;
    return AdminPlace(
      id: id,
      title: text('title'),
      category: text('category'),
      subcategories: splitSubcategories(text('subcategory')),
      destinationId: text('destinationId'),
      destination: text('destination'),
      areaId: text('areaId').isEmpty ? null : text('areaId'),
      location: text('location'),
      address: text('address'),
      phone: text('phone'),
      whatsapp: text('whatsapp'),
      instagram: text('instagram'),
      website: text('website'),
      hours: text('hours'),
      price: text('price'),
      description: text('description'),
      whyYoullLoveIt: text('whyYoullLoveIt'),
      perfectFor: strings('perfectFor'),
      imageUrl: text('imageUrl'),
      gallery: strings('gallery'),
      latitude: number('latitude'),
      longitude: number('longitude'),
      published: text('status') == 'published',
    );
  }
}
