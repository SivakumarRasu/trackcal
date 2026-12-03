# Optional accounts
The default build skips Dart Firebase initialization and supports guest onboarding and goals offline. Use a separate configured mobile build to enable accounts. The dependencies for Firebase Core, Authentication and Google Sign-in are included.

## Local Auth emulator
Install the Firebase CLI. From the repository root run `firebase emulators:start --only auth --project demo-nutritrack`. The committed firebase.json binds Auth to loopback port 9099. With an Android emulator, run `flutter run --dart-define=AUTH_EMULATOR_HOST=10.0.2.2`. For an iOS simulator use 127.0.0.1. This debug-only path uses FlutterFire's demo project support. Retrieve verification and reset links from the emulator. Use a real configured OAuth client for native Google account selection.

## Spark account build
1. Create or select a Firebase Spark project without linking billing. Register the actual package and bundle IDs. Enable Email/Password and Google in Authentication and set the Google support email.
2. Install the Firebase CLI, run `firebase login`, and install the FlutterFire CLI with `dart pub global activate flutterfire_cli`. Run `flutterfire configure --project=<project-id> --platforms=android,ios`. Include the project's native google-services.json and GoogleService-Info.plist in the configured build, apply the Google services Gradle plugin there, and verify the iOS plist is included in Runner. FirebaseAccounts initializes the default app using native configuration. Keep guest-only builds free of project configuration.
3. Run `android\gradlew.bat -p android signingReport`, register the signing key's SHA-1 and SHA-256 fingerprints and refresh the Android configuration. Set the iOS reversed client ID as a URL scheme and configure GIDClientID for google_sign_in_ios. Use the project's web OAuth client ID as the Android server client ID if it is absent from generated resources.
4. Launch with `flutter run`. Firebase Authentication initializes from the configured native Firebase app. If needed append `--dart-define=GOOGLE_WEB_CLIENT_ID=<web-client-id>`. Exercise registration, verification, reset, Google, logout, session recovery and deletion with designated test identities. Default Firebase-hosted action links handle email verification and password reset. No custom link service is needed.
5. Firestore sync is enabled by default for verified accounts in Firebase-configured builds. SQLite remains the offline copy. Review and test owner rules and cleanup before deployment; deployment requires separate approval. App Check remains a separate configuration.

[Flutter setup](https://firebase.google.com/docs/flutter/setup) · [Email authentication](https://firebase.google.com/docs/auth/flutter/password-auth) · [Federated authentication](https://firebase.google.com/docs/auth/flutter/federated-auth) · [Authentication limits](https://firebase.google.com/docs/auth/limits) · [Privacy](https://firebase.google.com/support/privacy) · [Terms](https://firebase.google.com/terms)

## Firestore synchronization
In a Firebase-configured build, verified accounts automatically sync their profile/goals and supported journal records; guest data remains local until copied into an account. Set `--dart-define=ENABLE_FIRESTORE_SYNC=false` to disable sync. Photos, appearance preferences and catalog caches remain local. See [the sync architecture](./SYNC_ARCHITECTURE.md) for ownership, limits and conflict behavior.

The local rules and indexes still require Auth/Firestore emulator testing and review before deployment. `firebase.json` configures local Auth and Firestore emulators, but this app currently exposes an Auth emulator host only; end-to-end Firestore emulator connectivity is not yet verified. Live connectivity also depends on the Firebase project configuration and deployed rules. Do not deploy rules without separate approval.

After registering free Play Integrity or App Attest and validating your distribution setup, enable client attestation with `--dart-define=ENABLE_APP_CHECK=true`.
