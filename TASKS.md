# Implementation plan
## Phase 1 acceptance
Launch in airplane mode without setup, navigate four persistent branches and the Add sheet, change appearance, restart and recover the preference. Handle database errors without clearing the file. Expose optional account and synchronization contracts. Build and test against the installed stable SDK.
## Functional scope and screen inventory
| Phase | Screens and workflows | Verification |
|---|---|---|
| 1 | Home, Diary, Add sheet, Progress, Profile appearance settings | Navigation, persistence, offline launch, light/dark themes |
| 2 | Welcome, guest onboarding, account creation/login/recovery, profile, goals | Resume onboarding, validate adult formula eligibility, custom targets, auth emulator |
| 3 | Local search, food detail, serving editor, custom food, diary meals, daily dashboard | Licensed Indian foods, aliases, immutable snapshots, reactive daily totals |
| 4 | Barcode scanner and packaged product details | Permission denial, attribution, bounded API cache, rate limits |
| 5 | Water, weight, exercise, measurements, nutrients, private photos, charts and reminders | Unit conversions, DST, device permissions |
| 6 | Sync settings, migration, account deletion | Cross-account isolation, conflict retries, quota recovery, resumable cleanup |
| 7 | Consent, text/voice entry and meal scan review | Validate mocked responses, confirm before logging, manual fallback |
| 8 | Recipe editor, saved meals, planner, grocery list, reports and optional health/fasting | Recipe portions, grocery aggregation, missing data |
| 9 | Local backup/restore, CSV export, privacy controls, release | Corrupt/duplicate import, accessibility, offline integration and signed build |
## Architecture and dependencies
SQLite owns local data. Account and sync services are optional. No network initialization during startup. Use flutter_riverpod for injection and view state, go_router for stateful branches, drift for reactive queries, path_provider and path for private native file access. Use drift_dev and build_runner during development. Resolve versions with pub against the installed SDK and keep the lockfile. Add later packages only with the owning feature.
## Data and infrastructure
See docs/DATABASE_SCHEMA.md and docs/SYNC_ARCHITECTURE.md for keys and query boundaries. Firebase setup, quotas and test gates are in docs/FIREBASE_SETUP.md, docs/FREE_TIER_LIMITS.md and docs/TESTING.md. A quota failure must leave local writes available.
## Review
The user approved implementation through the remaining phases in one pass. Production deployment requires separate approval.

## Phase 1 verification record
Flutter 3.44.5 stable / Dart 3.12.2 on Windows. Drift generation and formatting completed. Flutter analysis reported zero issues. Both automated tests passed. Android debug APK packaging succeeded with JDK 21. Flutter Doctor reported unknown Android license status. Physical-device launch and iOS builds remain unverified. No cloud project or CLI configuration was present. Phase 1 is ready for review.

## Phase 2 review
Implemented offline guest setup, owner-scoped profiles, optional guest copying, editable nutrition goals, pure Dart calculations and optional email/Google account adapters. The schema v2 migration preserves v1 appearance settings. Firebase stays disabled in the default APK. Native OAuth requires project-specific configuration.

Verification on Windows: formatting completed, static analysis reported zero issues, eight Flutter tests passed, and Android debug APK packaging succeeded using the normal package cache with Kotlin incremental compilation disabled. The Auth emulator lifecycle script was prepared; approval to launch it was declined, so its results are unverified. Real OAuth, on-device account flows and iOS compilation remain unverified. No service deployment or billing change occurred.

## Remaining phases implementation
Offline tracking, food catalog, barcode lookup, body measurements, photos, reminders, recipes, saved meals, meal planning, groceries, fasting, JSON restore and CSV export are implemented. Short-phrase device voice search, deterministic local coaching insights, and opt-in manual Apple Health/Health Connect import are also implemented. Firestore sync is enabled by default for verified accounts in Firebase-configured builds; guest use remains local and can be copied into an account. Camera meal recognition, full Tamil localization, Firebase telemetry and Remote Config remain outside the delivered build. User testing is the next review.

## Android handoff verification
The arm64 debug APK built successfully and contains the offline food asset. Flutter analysis finished cleanly on the application source. A final Flutter test rerun was declined after the earlier run exposed configuration and import errors that were corrected. Device acceptance, Firestore emulator rules and iOS compilation remain unverified. No deployment or billing change occurred.

## Advanced local intelligence verification
Added deterministic seven-day coaching insights, short-phrase device speech search with food/portion confirmation, and manual read-only Apple Health/Health Connect import for weight, steps and active energy. Imported health records use stable source IDs in the existing owner-scoped journal store. Android and iOS permission declarations are present, and denial keeps all manual journal workflows available. Formatting completed, Flutter analysis reported zero issues, and all 12 automated tests passed. A fresh APK packaging run requires the SDK/Gradle cache permission that was declined; the previously built debug APK does not include these newest native integrations. Physical-device health, speech, and iOS checks remain required.

## HTML design implementation
Ported all 14 `ui/<page>/code.html` references into native Flutter screens and flows:

| HTML page(s) | Flutter implementation |
|---|---|
| sign-up, sign-in, reset-password | Account page modes with validation, consent, recovery, guest access and account errors |
| goal-selection, body-metrics, activity-and-diet-preferences | Three-step onboarding with saved progress, goals, unit conversion and profile preferences |
| home-dashboard | Data-driven calorie ring, macros, meals, water, weight and coaching insight |
| food-diary | Daily intake summary, meals, hydration and journal tools |
| progress-analytics | Range selector, journal recap, weight trend, calorie chart, macro split and micronutrients |
| profile-settings | Identity, goals, macro targets, appearance, health import and local data/account actions |
| food-search-ai-scan | Local food search, recent items, custom foods and explicit AI-unavailable state |
| barcode-qr-scanner | Native camera scanner and manual barcode fallback |
| quick-add-actions | Add sheet for food, barcode, water, weight, exercise, text and device voice |
| recipes-meal-planner | Recipe library, weekly planning, groceries and fasting in Journal Tools |

The shared color tokens, 64 px header/navigation rhythm and locally bundled Inter and Plus Jakarta Sans fonts follow the references. Typography assets include their SIL Open Font License files. Journal data remains local and guest access is preserved. The reference's remote avatars/food photography are not fetched at runtime; meal-photo AI and paid-provider actions remain unavailable. Dynamic charts and account/profile values use recorded data rather than mock values.

Verification: Flutter analysis reports zero issues and the automated tests pass. No native dependency changed, so no APK packaging run was required. Physical-device screenshot comparison and iOS verification remain outstanding; do not treat pixel-level parity as device-verified.

## Goals, dark theme and TrackCal branding follow-up
Calorie mode is selectable during setup and profile edits. Existing eligible profiles with complete metrics now derive a maintenance target when no prior mode was saved; custom and estimated targets automatically provide 30/45/25 protein/carbohydrate/fat gram targets while preserving manual macro values. The home calorie and macro progress uses those targets. Food logging streaks are calculated from owner-scoped entries, continue from yesterday when nothing has been logged today, ignore future dates, and roll over at midnight.

Dark mode now uses a black app surface, neutral charcoal cards and accessible accent colors. Bottom navigation and the raised add button follow the HTML dock geometry and icon states. Firebase display name, email and photo URL are used for profile identity with initials/icon fallback. The app display name is TrackCal, and the supplied logo is installed as the Android adaptive/legacy and iOS app icon; Android adaptive icon background is black.

Verification: Flutter analysis reported zero issues; all 15 automated tests passed, including calorie/macro and streak cases. Generated Android and iOS icon dimensions were validated. Android APK packaging was not run because permission was declined; physical-device screenshot comparison remains outstanding.

## Production account entry flow
Release builds require Firebase Authentication and open directly to sign-in/sign-up when there is no authenticated session. Debug builds keep guest mode available for development. Existing guest journals remain on device and can be copied after account registration; account deletion and sign-out do not silently erase guest data. Firebase release configuration must be valid before distributing a production build.

## Firestore sync and local-first recovery
Verified accounts automatically synchronize profile fields/goals and supported journal records to owner-scoped Firestore paths when Firebase is configured. The local Drift database remains the offline source of truth; journal writes are retried, sync status and manual retry are available in Journal Tools, and guest data remains local until copied into an account. Photos, appearance preferences and catalog caches are not uploaded. The sync flag can be disabled with `--dart-define=ENABLE_FIRESTORE_SYNC=false`.

Verification: Flutter analysis reports zero issues and all 18 automated tests pass, including guest journal recovery after reopening, profile merge behavior and sync revision handling. Live Firestore connectivity, emulator integration and deployed rules are not verified; local rules have not been deployed. Do not deploy without separate approval.

## Flutter Web preview compatibility
The existing application and routes now run on Web using Drift's SQLite-WASM backend with browser-managed storage. `web/sqlite3.wasm` and `web/drift_worker.js` match the locked Drift 2.35.4 version. Android continues using native SQLite at the existing application-support database path and keeps the existing schema and migrations.

Browser-incompatible file, HTTP and health imports are isolated or replaced with Web-capable APIs. Health import, scheduled reminders and private progress photos are unavailable in the browser preview and are reported as such; barcode scanning and speech use their available browser plugin implementations and require browser permissions.

Verification in the current Codespace: release-mode Flutter Web compiled and rendered the existing sign-in and guest-onboarding screens in headless Chromium on `0.0.0.0:8080`; the matching WASM/worker assets returned HTTP 200, and all 18 Flutter tests passed. Debug mode compiles but needs the Dart Debug Chrome extension to render in a browser, so the preview is running in release mode. `flutter analyze` reports no code errors but exits non-zero on 24 Flutter 3.50 Material deprecation infos. Android APK packaging could not run because no Android SDK is installed in this Codespace.
