# Application architecture
main starts ProviderScope. NutriTrackApp watches the appearance stream and the GoRouter instance. StatefulShellRoute.indexedStack retains Home, Diary, Progress and Profile branch navigators. Add opens a modal above the active branch, so Android back returns to the same page.

Profile calls AppearanceController. The controller depends on AppearanceRepository, which LocalAppearanceRepository implements with a reactive Drift query and an atomic upsert. The single preference operation needs no additional use-case class. Add use cases when features coordinate multiple records or implement nutrition rules.

Database opening is lazy and native SQL runs on a background isolate. System appearance applies during startup. Profile surfaces storage errors and provides retry. A failed setting write displays a recoverable message. Application storage and the router close with the provider container.

Phase 2 adds an account provider and a journal gate shared by all navigation branches. The gate resolves the SDK session, selects the corresponding SQLite owner, then presents welcome, an unfinished setup step, or the journal. New accounts may copy the guest profile explicitly. FirebaseAccounts owns native login, verification, recovery and reauthentication. When the cloud-enabled build cannot initialize accounts, the gate offers retry or a guest session. Sync remains disabled.

ProfileRepository checkpoints setup steps. Nutrition is pure Dart. It converts display units to canonical measures before calculating, uses the five activity factors and rounds only the final daily target. Exercise inclusion is opt-in. Missing nutrient values propagate as unknown. Journal-only mode applies to minors and to people indicating that goals need professional guidance.

The native UI maps the 14 reference documents in `ui/` to the account, onboarding, journal, progress, profile, search/scanner, quick-add and planner layers. Shared colors and typography live in `app/theme.dart`; Inter and Plus Jakarta Sans are bundled under `assets/fonts/` with their SIL OFL licenses, so UI startup does not fetch fonts. Screen summaries and charts are derived from owner-scoped journal queries. Remote mockup avatars and food photos are not runtime assets, and photo-based AI scanning stays disabled.
