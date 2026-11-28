import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Crash reports and basic usage events.
///
/// Off unless [init] is called with `enabled: true` (production, non-debug
/// builds), so tests, local runs and the dev project never send anything and
/// every call here is then a harmless no-op. Events carry only app-level
/// details such as a category or button name: no names, emails, search text or
/// account ids.
class AppTelemetry {
  AppTelemetry._();

  static bool _on = false;

  /// True once collection has been switched on.
  static bool get isOn => _on;

  static bool get _crashlyticsSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  static Future<void> init({required bool enabled}) async {
    _on = false;
    try {
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(enabled);
      if (_crashlyticsSupported) {
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(enabled);
      }
      if (!enabled) return;
      if (_crashlyticsSupported) {
        FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };
      }
      _on = true;
    } catch (error) {
      // Telemetry must never stop the app from starting.
      if (kDebugMode) debugPrint('[DiscoverEase telemetry] Not started: $error');
    }
  }

  /// Records an event. [params] values must be short, non-personal text or
  /// numbers.
  static void logEvent(String name, [Map<String, Object>? params]) {
    if (!_on) return;
    try {
      unawaited(
        FirebaseAnalytics.instance
            .logEvent(name: name, parameters: params)
            .catchError((Object _) {}),
      );
    } catch (_) {
      // Best effort.
    }
  }

  /// Records screen changes. Empty while telemetry is off.
  static List<NavigatorObserver> get observers => _on
      ? [FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)]
      : const [];
}
