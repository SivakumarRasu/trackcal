# Build and run
Use the Flutter stable SDK with compatible Dart (tested toolchain 3.44.5 / 3.12.2), Android SDK and JDK. Run `flutter doctor -v` and review Android licenses with `flutter doctor --android-licenses`. Use `flutter devices` to select an Android target.

Run `flutter pub get`. Generated Drift code is included. After schema changes, run `dart run build_runner build`. Run tests and analysis before `flutter build apk --debug`; the APK is under build/app/outputs/flutter-apk. Debug builds are for local testing. Before distributing release builds, replace the inherited example application ID and configure release signing.

The Android Gradle configuration disables Kotlin incremental compilation. On this Windows workstation, Kotlin's plugin cache could not store paths spanning the C: package cache and D: project. This setting applies only at build time.

iOS compilation requires macOS with Xcode and an iOS 15.0 or newer target. Simulator testing can use `flutter run` on a configured Mac. The inherited desktop and web scaffolds are outside the mobile verification scope. On first build, allow the package manager and Gradle to download build dependencies.
