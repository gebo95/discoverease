import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

import 'firebase_options_dev.dart' as dev;
import 'firebase_options_prod.dart' as prod;

/// Which Firebase project the app talks to.
enum AppEnvironment { dev, prod }

/// Chooses the environment. An explicit `--dart-define=ENV=dev|prod` always
/// wins. Without it, a release build is production and anything else is dev,
/// so a store build can never silently point at the test project.
AppEnvironment resolveEnvironment(String explicit, {required bool release}) {
  switch (explicit.trim().toLowerCase()) {
    case 'prod':
    case 'production':
      return AppEnvironment.prod;
    case 'dev':
    case 'development':
      return AppEnvironment.dev;
    default:
      return release ? AppEnvironment.prod : AppEnvironment.dev;
  }
}

const String _explicitEnvironment = String.fromEnvironment('ENV');

/// The environment this run uses.
AppEnvironment get appEnvironment =>
    resolveEnvironment(_explicitEnvironment, release: kReleaseMode);

bool get isProduction => appEnvironment == AppEnvironment.prod;

/// Firebase settings for the current environment and platform.
FirebaseOptions get firebaseOptions => isProduction
    ? prod.DefaultFirebaseOptions.currentPlatform
    : dev.DefaultFirebaseOptions.currentPlatform;
