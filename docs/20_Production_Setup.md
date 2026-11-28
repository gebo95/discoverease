# Production setup (discoverease-prod)

Two Firebase projects: `discoverease-dev` (testing) and `discoverease-prod`
(real users). Same code, different project.

## How the app picks a project
- `flutter run` (debug) uses **dev**. Add `--dart-define=ENV=prod` to use prod.
- A **release** build (`flutter build ipa` / `appbundle` / `web --release`) uses
  **prod** unless you pass `--dart-define=ENV=dev`. A store build can never
  quietly point at dev.
- Crash reports (Crashlytics) and usage events (Analytics) switch on only for
  production release builds. Events carry a category, destination or button
  name, never names, emails, search text or account ids.

App ID: `com.discoverease.app` (Android and iOS). Name: DiscoverEase.

## One-time Firebase console setup (discoverease-prod)
1. **Authentication → Sign-in method:** enable **Email/Password** only (the app
   uses nothing else). Settings → Authorized domains: add your real web domain
   when you have one.
2. **Firestore Database:** create in production mode, in the same location as
   dev (dev project → Firestore → shows its location).
3. **Storage:** create the default bucket, same location. Then copy the CORS
   setting from dev's bucket to prod's (needed for photo uploads on web).
4. **App Check:** register the web app (reCAPTCHA v3, keep the site key for
   `--dart-define=APP_CHECK_WEB_SITE_KEY=...`), Android (Play Integrity) and iOS
   (App Attest). Enforcement for Functions is already in the code.
5. **Project settings → Your apps:** done for you by `flutterfire configure`.

## Connect the app
```
dart pub global activate flutterfire_cli     # once
flutterfire configure --project=discoverease-prod \
  --out=lib/firebase_options_prod.dart \
  --platforms=android,ios,web \
  --android-package-name=com.discoverease.app \
  --ios-bundle-id=com.discoverease.app
```
If it asks about overwriting `lib/firebase_options_prod.dart`, say yes (the
current file is a placeholder). It must NOT touch `firebase_options_dev.dart`.

## Deploy the backend to prod
```
firebase functions:secrets:set RESEND_API_KEY      --project prod
firebase functions:secrets:set STRIPE_SECRET_KEY   --project prod
firebase functions:secrets:set STRIPE_WEBHOOK_SECRET --project prod
cp functions/.env.example functions/.env.discoverease-prod   # then fill in
firebase deploy --project prod --only firestore:rules,firestore:indexes,storage,functions
```
Use Stripe **test mode** keys and prices until you are ready to take real
payments (see the go-live list in the roadmap). `APP_URL` is your real web
address once you have one.

## First admin on prod
1. Sign up in a prod build, copy the UID from Firebase console → Authentication.
2. `cd backend/admin-tools && FIREBASE_PROJECT_ID=discoverease-prod npm run grant-admin -- <UID>`
3. Sign out and back in.
Then Admin → Places → "Add Nassau starter places", add photos, publish.

## Store builds
- **Android:** needs a release signing key (the app currently signs with debug
  keys). Create an upload keystore, keep it and its passwords safe, and wire it
  into `android/app/build.gradle.kts`. Then `flutter build appbundle`.
- **iOS:** open `ios/Runner.xcworkspace` in Xcode, set your Team and
  automatic signing for `com.discoverease.app`, then
  `flutter build ipa` and upload to App Store Connect (TestFlight).
- A privacy policy web address is required by both stores before any outside
  tester or submission.
