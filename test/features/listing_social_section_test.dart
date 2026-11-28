import 'package:discoverease/features/listing/widgets/listing_social_section.dart';
import 'package:discoverease/models/listing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Listing listing({String whatsapp = '', String instagram = ''}) => Listing(
  id: 'l1',
  title: 'Fish Fry',
  subtitle: '',
  category: 'Dining',
  subcategory: 'Seafood',
  destinationId: 'nassau',
  destination: 'Nassau',
  location: 'Arawak Cay',
  imageUrl: '',
  rating: null,
  price: '',
  status: '',
  description: '',
  whyYoullLoveIt: '',
  whatsapp: whatsapp,
  instagram: instagram,
);

Future<void> pump(WidgetTester tester, Listing l, void Function(Uri, String) onOpen) =>
    tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ListingSocialSection(listing: l, onOpen: onOpen)),
      ),
    );

// Compared by glyph code: the package's icon objects are not guaranteed to be
// the same instance.
Finder _faIcon(FaIconData icon) => find.byWidgetPredicate(
  (widget) =>
      widget is FaIcon &&
      (widget.icon as dynamic)?.codePoint == (icon as dynamic).codePoint,
);

void main() {
  testWidgets('shows each social with its own logo and reports taps', (tester) async {
    final opened = <(String, String)>[];
    await pump(
      tester,
      listing(whatsapp: '12425551234', instagram: 'fish.fry'),
      (uri, kind) => opened.add((kind, uri.toString())),
    );
    expect(find.text('Social'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Message +12425551234'), findsOneWidget);
    expect(find.text('Instagram'), findsOneWidget);
    expect(find.text('@fish.fry'), findsOneWidget);
    expect(_faIcon(FontAwesomeIcons.whatsapp), findsOneWidget);
    expect(_faIcon(FontAwesomeIcons.instagram), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('social-whatsapp')));
    await tester.tap(find.byKey(const ValueKey('social-instagram')));
    expect(opened, [
      ('whatsapp', 'https://wa.me/12425551234'),
      ('instagram', 'https://www.instagram.com/fish.fry'),
    ]);
  });

  testWidgets('only shows the accounts the listing has', (tester) async {
    await pump(tester, listing(instagram: '@fish.fry'), (_, _) {});
    expect(find.text('Instagram'), findsOneWidget);
    expect(find.text('WhatsApp'), findsNothing);
  });

  testWidgets('shows nothing without usable links', (tester) async {
    expect(hasSocialLinks(listing()), isFalse);
    expect(hasSocialLinks(listing(whatsapp: 'call me', instagram: 'bad handle')), isFalse);
    expect(hasSocialLinks(listing(whatsapp: '12425551234')), isTrue);
    await pump(tester, listing(whatsapp: 'call me'), (_, _) {});
    expect(find.text('Social'), findsNothing);
  });
}
