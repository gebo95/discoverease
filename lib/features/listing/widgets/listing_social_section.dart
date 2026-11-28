import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../models/listing.dart';
import '../../../shared/utils/contact_links.dart';

/// True when the listing has at least one usable social link.
bool hasSocialLinks(Listing listing) =>
    whatsappUri(listing.whatsapp) != null ||
    instagramUri(listing.instagram) != null;

/// The "Social" block on a listing: one row per social account, each with its
/// own logo. [onOpen] is told which link to open and which button was tapped
/// ('whatsapp' or 'instagram') so the page can count it.
class ListingSocialSection extends StatelessWidget {
  const ListingSocialSection({super.key, required this.listing, required this.onOpen});

  final Listing listing;
  final void Function(Uri uri, String kind) onOpen;

  @override
  Widget build(BuildContext context) {
    final whatsapp = whatsappUri(listing.whatsapp);
    final instagram = instagramUri(listing.instagram);
    final handle = parseInstagramHandle(listing.instagram);
    final rows = <({FaIconData icon, Color color, String label, String value, Uri uri, String kind})>[
      if (whatsapp != null)
        (
          icon: FontAwesomeIcons.whatsapp,
          color: const Color(0xFF25D366),
          label: 'WhatsApp',
          value: 'Message ${whatsappDisplay(listing.whatsapp)}',
          uri: whatsapp,
          kind: 'whatsapp',
        ),
      if (instagram != null && handle != null)
        (
          icon: FontAwesomeIcons.instagram,
          color: const Color(0xFFE4405F),
          label: 'Instagram',
          value: '@$handle',
          uri: instagram,
          kind: 'instagram',
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Social',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        for (final row in rows)
          ListTile(
            key: ValueKey('social-${row.kind}'),
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: row.color.withValues(alpha: 0.12),
              child: FaIcon(row.icon, color: row.color, size: 20),
            ),
            title: Text(row.label, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(row.value),
            trailing: const Icon(Icons.open_in_new_rounded, size: 18),
            onTap: () => onOpen(row.uri, row.kind),
          ),
      ],
    );
  }
}
