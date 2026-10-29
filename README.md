# LiftFlow

LiftFlow is a Flutter strength-training application focused on personalized
planning, one-tap workout logging, and conservative progression guidance.

Phase 2 adds a local-first data kernel to the cross-platform app foundation.
Workout plans, immutable plan versions, active sessions, set logs, recovery
state, and a future-sync outbox are persisted in SQLite through Drift. A set is
shown as complete only after its transaction succeeds.

Phase 3 adds Supabase-backed email authentication, optional Apple OAuth,
account-specific local/cloud onboarding drafts, an eight-step fitness wizard
and review. Profile completion is validated atomically on the server. Session
credentials use platform secure storage. The existing workout tables and
device-only outbox are preserved; signing in does not claim or upload them.

Live authentication and cloud profile saving require owner configuration;
unconfigured builds show an unavailable-account state, never simulated login.
AI generation, entitlement/purchases and workout cloud synchronization remain
in their later phases. Finishing onboarding does not unlock a paid plan.

## Requirements

- Flutter 3.47.7 or a compatible stable release
- Dart 3.13.5 or a compatible SDK
- Android Studio and a valid JDK for Android builds
- macOS with Xcode for iOS compilation and signing

## Run

```powershell
flutter pub get
flutter run
```

For the Codex Linux environment, run `bash tool/cloud_setup.sh` once to
install/refresh the pinned SDKs, then `source tool/cloud_setup.sh` in new shells
to activate them. It uses the system CA store for Java TLS and limits Gradle to
two workers. No setup on the owner's computer is required.

The default build opens the Welcome screen and does not insert sample data.

To open the preserved workout prototype behind the explicit development-only
foundation preview:

```powershell
flutter run --dart-define=APP_ENV=development --dart-define=ENABLE_FOUNDATION_PREVIEW=true
```

`ENABLE_FOUNDATION_PREVIEW` is ignored when `APP_ENV=production`. In the
development preview only, an explicit deterministic workout fixture is inserted
into the local database the first time the Today screen is opened.

## Validate

```powershell
dart format lib test
flutter analyze
flutter test --concurrency=1
flutter build apk --debug
```

The serial test command avoids Windows test-runner contention in this OneDrive
workspace. On Windows, enable Developer Mode if Flutter reports that plugin
symlink support is unavailable.

## Configure authentication and onboarding

1. Create a Supabase development project and apply the reviewed migration in
   `supabase/migrations/` through its SQL editor or an authorized CLI session.
   See [backend setup and security tests](supabase/README.md).
2. Copy `config/development.example.json` to `config/development.json` (ignored
   by Git). Fill in the HTTPS project URL and **publishable** client key, plus
   actual HTTPS privacy/terms URLs. Do not put service-role keys, database
   passwords or AI credentials in this file; app configuration is extractable.
3. In Authentication, enable Email, configure confirmation/recovery delivery
   and allow `com.liftflow.app://login-callback/` as the mobile redirect. The
   Android/iOS callback scheme is registered in this branch; if changed, update
   both native declarations and `AUTH_REDIRECT_URL` together.
4. Run `flutter run --dart-define-from-file=config/development.json`.
   Shell variables alone do not populate Dart compile-time configuration.
5. Apple OAuth is opt-in with `ENABLE_APPLE_SIGN_IN=true` only after configuring
   Supabase's Apple provider, service/client identifiers and callback. This is
   a browser OAuth flow, not a claimed native Apple identity-token integration.

The generated plan/purchase phase is not active: a successfully finalized profile
reaches an honest profile-ready boundary. No fixture, premium entitlement or AI
plan is granted. The development fixture preview remains available with the
original flags only when no real Supabase settings are supplied.

The local database upgrades additively from schema 2 to 3. Account drafts have
separate local, acknowledged and server revisions. Offline edits stay on the
device; stale changes require explicit conflict resolution. Logout or account
switching never deletes or silently assigns existing Phase 2 workout records.
The original data remains device-only and is not exposed through production
premium routes in this phase.

Android automatic app backup is disabled to avoid restoring encrypted session
data without its device key. This does not remove existing SQLite data during
upgrade/restart; uninstalling or clearing app data still removes local records.
The iOS project includes the secure-storage keychain entitlement configuration;
signing and real-device Keychain/Apple testing require the owner's Apple setup.

Review screenshots can be reproduced with
`flutter test tool/capture_phase3_test.dart`. Onboarding captures explicitly use
widget fixtures; they do not demonstrate live Supabase accounts or emulators.

The web build is currently used for Welcome/account UI smoke checks. The
inherited Drift setup targets native SQLite; authenticated browser onboarding
would additionally need Drift's web/WASM storage configuration. Native
authentication acceptance should use a supported Android/iOS target or the
authorized native test workflow. `flutter run` needs an attached supported
target; a web UI smoke check is not a native-device test.

GitHub checks run Linux non-golden tests and the complete suite on Windows,
where the original visual baselines were generated. The cloud Linux baseline
has three golden-test failures; do not regenerate images to conceal them.
The first-persisted reference received one reviewed correction: the golden
fixture now shares a fixed clock between repository and controller and shows
the actual 90-second rest, rather than the old artificial `99:59`. The Windows
CI capture changed only that counter; other reference images are preserved.

## Verify offline recovery

1. Start the development preview and tap **Start Workout**.
2. Change the weight or reps, then tap **Complete Set**.
3. Close the app without uninstalling it or clearing its data.
4. Launch the same build again. The Today screen must show **Resume Workout**.
5. Resume and confirm the completed set, current set position, edited values,
   and rest deadline were restored.

The detailed Phase 2 implementation and validation report is in
`docs/phase-reports/phase_2_completion_report.md`.

## Product references

- Product requirements: `docs/specs/LiftFlow_Codex_Cloud_PRD_v2.md`
- UI/UX system: `docs/specs/02_LiftFlow_UI_UX_References.md`
- Original Stitch references: `docs/references/`
- Phase 1 captures: `docs/screenshots/phase_1/`
- Phase 2 persistence captures: `docs/screenshots/phase_2/`
