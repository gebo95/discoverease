import 'package:discoverease/environment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an explicit setting always wins', () {
    expect(resolveEnvironment('prod', release: false), AppEnvironment.prod);
    expect(resolveEnvironment('PROD', release: false), AppEnvironment.prod);
    expect(resolveEnvironment('production', release: false), AppEnvironment.prod);
    expect(resolveEnvironment('dev', release: true), AppEnvironment.dev);
    expect(resolveEnvironment(' development ', release: true), AppEnvironment.dev);
  });

  test('without a setting, release builds are production and others are dev', () {
    expect(resolveEnvironment('', release: true), AppEnvironment.prod);
    expect(resolveEnvironment('', release: false), AppEnvironment.dev);
    expect(resolveEnvironment('staging', release: true), AppEnvironment.prod);
    expect(resolveEnvironment('staging', release: false), AppEnvironment.dev);
  });

  test('tests and local runs use the dev project', () {
    expect(appEnvironment, AppEnvironment.dev);
    expect(isProduction, isFalse);
  });
}
