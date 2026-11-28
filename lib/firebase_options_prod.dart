// PLACEHOLDER. Replace by running, from the repo root:
//
//   flutterfire configure --project=discoverease-prod \
//     --out=lib/firebase_options_prod.dart \
//     --platforms=android,ios,web \
//     --android-package-name=com.discoverease.app \
//     --ios-bundle-id=com.discoverease.app
//
// Until then, production builds stop with a clear message instead of
// quietly using the development project.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
    'The production Firebase project is not configured yet. '
    'Run the flutterfire configure command at the top of '
    'lib/firebase_options_prod.dart.',
  );
}
