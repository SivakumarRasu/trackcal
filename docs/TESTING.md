# Verification
Run `dart format lib test`, `flutter analyze`, and `flutter test`. The database test uses a temporary SQLite file and reopens it to check persistence. The widget test overrides the repository, navigates branches and exercises back dismissal of Add. Device smoke check: open offline, select Dark in Profile, restart and confirm the setting is applied.

Phase 2 tests cover adult formulas, unit conversions, rounding, invalid values, minor and professional-guidance paths, portion scaling, optional exercise adjustments, v1 migration, draft resumption and isolated guest copying. Widget tests exercise registration consent, reset mode and completion of offline setup. On Windows run the local email lifecycle smoke test with `firebase emulators:exec --project demo-nutritrack --only auth "powershell -NoProfile -File test/emulator/auth_smoke.ps1"`. It uses the emulator REST API and requires no production project. Native OAuth needs separate device verification.

Later phases add diary snapshot invariants, retry cases and offline integration tests. Use the Firebase Emulator Suite for guest migration, owner-only access, invalid fields, conflict handling and deletion. Use mocked AI only.

Advanced device checks: deny microphone access and confirm text search remains available; allow it and dictate a short food phrase, then confirm the food picker still requires a portion review. Deny health access and confirm the journal remains usable; grant read-only weight, steps and active-energy access, import twice, and confirm stable source IDs prevent duplicates.
