import 'package:discoverease/models/business_analytics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('contact taps are read from daily records and added up', () {
    final day1 = BusinessDailyAnalytics.fromJson({
      'views': 10,
      'saves': 2,
      'whatsappTaps': 3,
      'instagramTaps': 1,
      'directionsTaps': 2,
    });
    final day2 = BusinessDailyAnalytics.fromJson({
      'views': 5,
      'phoneTaps': 4,
      'whatsappTaps': 1,
      'websiteTaps': 2,
      'bookingTaps': 1,
    });
    final total = day1 + day2;
    expect(total.views, 15);
    expect(total.whatsappTaps, 4);
    expect(total.instagramTaps, 1);
    expect(total.phoneTaps, 4);
    expect(total.directionsTaps, 2);
    expect(total.websiteTaps, 2);
    expect(total.bookingTaps, 1);
    expect(total.contactTaps, 14);
  });

  test('records from before taps existed count as zero', () {
    final old = BusinessDailyAnalytics.fromJson({'views': 3, 'likes': 1});
    expect(old.contactTaps, 0);
    expect(old.whatsappTaps, 0);
  });
}
