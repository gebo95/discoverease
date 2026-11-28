import 'package:discoverease/services/app_telemetry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('is off and harmless until it has been started', () {
    expect(AppTelemetry.isOn, isFalse);
    expect(AppTelemetry.observers, isEmpty);
    // No Firebase here: these must quietly do nothing rather than throw.
    AppTelemetry.logEvent('save_listing', {'category': 'Dining'});
    AppTelemetry.logEvent('open_listing');
  });

  test('a failed start leaves it off without throwing', () async {
    await AppTelemetry.init(enabled: true);
    expect(AppTelemetry.isOn, isFalse);
  });
}
