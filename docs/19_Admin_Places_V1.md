# Admin-added places (V1)

Admins can add public places that have no business account behind them, so the
app is not empty at launch. Admin → Places (pin icon).

## How it works
- A place is a normal `catalog/{id}` document with `source: 'admin'` and no
  `businessId`. Travelers see it like any other listing.
- `status: 'draft'` is hidden from travelers; `'published'` is public.
  Publishing needs a cover photo and a short description.
- Photos upload to `public/admin/{placeId}/...` (admin only, 5 MB, JPEG/PNG/WebP,
  never overwritten) and are stored as web addresses.
- Rules: admins can read drafts in `catalog`; everyone else only sees published.

## Nassau starter set
Admin → Places → ⋮ → "Add Nassau starter places" adds 11 well-known places as
drafts. They have names, areas, general descriptions and approximate pins only.
No photos, hours, phone numbers or prices are invented. Check each pin and
detail, add a photo you have the right to use, then publish. Tapping the menu
again never overwrites edits (existing ids are skipped).

## Later
A business that owns one of these places can claim it (link the place to the
claimable business so its listing moves under their account). Not built yet.

## Contact buttons and stats
- Optional WhatsApp number and Instagram handle per listing (business form and
  admin place form). Shown in a "Social" block with each logo.
- Taps on directions, phone, website, booking, WhatsApp and Instagram are counted
  for business listings (once per person, button and day) by the
  `recordListingTap` function and shown under Performance. Admin-added places
  have no business, so they have no stats.
