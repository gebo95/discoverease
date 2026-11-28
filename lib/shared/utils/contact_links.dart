/// Helpers for the WhatsApp number and Instagram handle a listing can show.
///
/// Both are stored in a plain, checkable form so a bad value can never be
/// saved and later opened: WhatsApp as digits with the country code and no
/// plus sign ("12425551234"), Instagram as the handle without "@".
library;

final RegExp _whatsappDigits = RegExp(r'^[1-9][0-9]{6,14}$');
final RegExp _instagramHandle = RegExp(r'^[A-Za-z0-9._]{1,30}$');

/// Instagram page names that are not accounts.
const Set<String> _notHandles = {
  'p', 'reel', 'reels', 'explore', 'stories', 'accounts', 'direct', 'tv',
};

/// Digits (with country code) from something a person typed, such as
/// "+1 (242) 555-1234", "001 242 555 1234" or a wa.me link. Null if it is
/// not a plausible international number.
String? parseWhatsappNumber(String raw) {
  var value = raw.trim();
  if (value.isEmpty) return null;
  final link = RegExp(
    r'^(?:https?://)?(?:www\.)?wa\.me/\+?([0-9]+)(?:[/?#].*)?$',
    caseSensitive: false,
  ).firstMatch(value);
  if (link != null) value = link.group(1)!;
  if (!RegExp(r'^\+?[0-9\s().\-]+$').hasMatch(value)) return null;
  var digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('00')) digits = digits.substring(2);
  return _whatsappDigits.hasMatch(digits) ? digits : null;
}

bool isValidWhatsapp(String raw) => parseWhatsappNumber(raw) != null;

/// What to save: empty stays empty, a valid number becomes digits, anything
/// else is returned trimmed so a validator can reject it.
String normalizeWhatsapp(String raw) => parseWhatsappNumber(raw) ?? raw.trim();

/// Link that opens a chat with [stored], or null if it is not valid.
Uri? whatsappUri(String stored) {
  final digits = parseWhatsappNumber(stored);
  return digits == null ? null : Uri.https('wa.me', '/$digits');
}

/// "+1 242 555 1234" style display of a stored number.
String whatsappDisplay(String stored) {
  final digits = parseWhatsappNumber(stored);
  return digits == null ? stored : '+$digits';
}

/// The handle from "@name", "name" or an instagram.com link. Null if invalid.
String? parseInstagramHandle(String raw) {
  var value = raw.trim();
  if (value.isEmpty) return null;
  final link = RegExp(
    r'^(?:https?://)?(?:www\.)?instagram\.com/([^/?#\s]+)',
    caseSensitive: false,
  ).firstMatch(value);
  if (link != null) value = link.group(1)!;
  if (value.startsWith('@')) value = value.substring(1);
  if (!_instagramHandle.hasMatch(value)) return null;
  if (_notHandles.contains(value.toLowerCase())) return null;
  return value;
}

bool isValidInstagram(String raw) => parseInstagramHandle(raw) != null;

String normalizeInstagram(String raw) => parseInstagramHandle(raw) ?? raw.trim();

Uri? instagramUri(String stored) {
  final handle = parseInstagramHandle(stored);
  return handle == null ? null : Uri.https('www.instagram.com', '/$handle');
}
