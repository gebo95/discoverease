import 'package:discoverease/shared/utils/contact_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WhatsApp numbers', () {
    test('are reduced to digits with the country code', () {
      expect(parseWhatsappNumber('+1 (242) 555-1234'), '12425551234');
      expect(parseWhatsappNumber('001 242 555 1234'), '12425551234');
      expect(parseWhatsappNumber('12425551234'), '12425551234');
      expect(parseWhatsappNumber('https://wa.me/12425551234'), '12425551234');
      expect(parseWhatsappNumber('wa.me/+12425551234?text=hi'), '12425551234');
    });

    test('reject anything that is not a plausible international number', () {
      for (final bad in ['', 'call me', '123', '0123456789', '1242555123456789', '+1 242 abc 1234', '12425551234; rm']) {
        expect(parseWhatsappNumber(bad), isNull, reason: bad);
      }
    });

    test('normalize, link and display', () {
      expect(normalizeWhatsapp(' +1 242 555 1234 '), '12425551234');
      expect(normalizeWhatsapp('call me'), 'call me');
      expect(normalizeWhatsapp(''), '');
      expect(whatsappUri('12425551234').toString(), 'https://wa.me/12425551234');
      expect(whatsappUri('nope'), isNull);
      expect(whatsappDisplay('12425551234'), '+12425551234');
      expect(isValidWhatsapp(''), isFalse);
    });
  });

  group('Instagram handles', () {
    test('accept handles, @handles and profile links', () {
      expect(parseInstagramHandle('nassau.eats'), 'nassau.eats');
      expect(parseInstagramHandle('@nassau_eats'), 'nassau_eats');
      expect(parseInstagramHandle(' https://www.instagram.com/nassau.eats/?hl=en '), 'nassau.eats');
      expect(parseInstagramHandle('instagram.com/nassau.eats'), 'nassau.eats');
    });

    test('reject bad handles, post links and other sites', () {
      for (final bad in [
        '', '@', 'has space', 'a' * 31, 'javascript:alert(1)',
        'https://instagram.com/p/abc123', 'https://evil.com/nassau', '@@x',
      ]) {
        expect(parseInstagramHandle(bad), isNull, reason: bad);
      }
    });

    test('normalize and link', () {
      expect(normalizeInstagram('@nassau.eats'), 'nassau.eats');
      expect(normalizeInstagram('bad handle'), 'bad handle');
      expect(instagramUri('@nassau.eats').toString(), 'https://www.instagram.com/nassau.eats');
      expect(instagramUri('bad handle'), isNull);
    });
  });
}
