class BusinessDailyAnalytics {
  const BusinessDailyAnalytics({
    this.views = 0,
    this.likes = 0,
    this.shares = 0,
    this.saves = 0,
    this.directionsTaps = 0,
    this.phoneTaps = 0,
    this.websiteTaps = 0,
    this.bookingTaps = 0,
    this.whatsappTaps = 0,
    this.instagramTaps = 0,
  });

  final int views;
  final int likes;
  final int shares;
  final int saves;

  /// People who tapped each contact button (once per person, button and day).
  final int directionsTaps;
  final int phoneTaps;
  final int websiteTaps;
  final int bookingTaps;
  final int whatsappTaps;
  final int instagramTaps;

  /// All contact-button taps together.
  int get contactTaps =>
      directionsTaps +
      phoneTaps +
      websiteTaps +
      bookingTaps +
      whatsappTaps +
      instagramTaps;

  factory BusinessDailyAnalytics.fromJson(Map<String, Object?> data) =>
      BusinessDailyAnalytics(
        views: (data['views'] as num?)?.toInt() ?? 0,
        likes: (data['likes'] as num?)?.toInt() ?? 0,
        shares: (data['shares'] as num?)?.toInt() ?? 0,
        saves: (data['saves'] as num?)?.toInt() ?? 0,
        directionsTaps: (data['directionsTaps'] as num?)?.toInt() ?? 0,
        phoneTaps: (data['phoneTaps'] as num?)?.toInt() ?? 0,
        websiteTaps: (data['websiteTaps'] as num?)?.toInt() ?? 0,
        bookingTaps: (data['bookingTaps'] as num?)?.toInt() ?? 0,
        whatsappTaps: (data['whatsappTaps'] as num?)?.toInt() ?? 0,
        instagramTaps: (data['instagramTaps'] as num?)?.toInt() ?? 0,
      );

  BusinessDailyAnalytics operator +(BusinessDailyAnalytics other) =>
      BusinessDailyAnalytics(
        views: views + other.views,
        likes: likes + other.likes,
        shares: shares + other.shares,
        saves: saves + other.saves,
        directionsTaps: directionsTaps + other.directionsTaps,
        phoneTaps: phoneTaps + other.phoneTaps,
        websiteTaps: websiteTaps + other.websiteTaps,
        bookingTaps: bookingTaps + other.bookingTaps,
        whatsappTaps: whatsappTaps + other.whatsappTaps,
        instagramTaps: instagramTaps + other.instagramTaps,
      );
}

/// Lifetime figures for one listing that are not tied to a date range.
class BusinessAnalyticsSummary {
  const BusinessAnalyticsSummary({this.uniqueSharers = 0});

  /// Number of different accounts that have shared the listing. Counts only;
  /// the business never sees who they are.
  final int uniqueSharers;

  factory BusinessAnalyticsSummary.fromJson(Map<String, Object?> data) =>
      BusinessAnalyticsSummary(
        uniqueSharers: (data['uniqueSharers'] as num?)?.toInt() ?? 0,
      );
}
