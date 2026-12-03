# TrackCal
Android-first local nutrition journal built with Flutter, Riverpod and Drift. Start as a guest, complete the three-step setup and set a custom daily target, estimate adult maintenance energy or keep a journal without a calorie target. Each completed setup step survives restarting. Profile lets you edit goals, units, dietary preferences and appearance. Diary and Progress read actual logged data from the local journal.

## Run
Use Flutter 3.44.5 stable / Dart 3.12.2. Run `flutter pub get`, then `flutter run -d <android-device-id>`. Guest mode needs no credentials. For optional account builds see [Firebase setup](docs/FIREBASE_SETUP.md). Android launcher text lives in android/app/src/main/res/values/strings.xml and iOS display text in ios/Runner/Info.plist. Set the in-app name with `--dart-define="APP_NAME=My Journal"`.

## Project guide
[Roadmap](TASKS.md) · [Architecture](docs/ARCHITECTURE.md) · [Database](docs/DATABASE_SCHEMA.md) · [Build guide](docs/BUILD_GUIDE.md) · [Testing](docs/TESTING.md) · [Privacy](docs/PRIVACY.md). The native SQLite implementation targets mobile; a web build needs a web storage adapter.

## Try the tracker
Open Add to search for a food, scan a barcode, log from text, or track water, weight or exercise. Diary shows dated meals and portions. Progress shows recent totals and accepts private photos. Profile ? Journal tools opens recipes, meal plans, groceries, reminders, export and restore. The APK is under build/app/outputs/flutter-apk.
