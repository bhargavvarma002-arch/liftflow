# LiftFlow

LiftFlow is a Flutter strength-training application focused on personalized
planning, one-tap workout logging, and conservative progression guidance.

Phase 2 adds a local-first data kernel to the cross-platform app foundation.
Workout plans, immutable plan versions, active sessions, set logs, recovery
state, and a future-sync outbox are persisted in SQLite through Drift. A set is
shown as complete only after its transaction succeeds.

The current work uses Google-first Supabase sign-in and optional iOS Apple
OAuth, secure session storage, account-specific onboarding, free local workout
logging, an exercise library, basic history/progress and user-initiated export.
A rules-based plan preview, membership flow and server-side AI interface are
under development. Store verification, live sign-in, AI and cloud workout sync
require owner configuration and further acceptance testing. The original
Phase 2 data remains on device and is not silently assigned to a new account.

This is a draft implementation, not a complete MVP or store release. See
[the work-in-progress report](docs/phase-reports/complete_app_work_in_progress.md)
for verified behavior and missing features.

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

## Configure accounts and services

Follow [cloud setup](docs/SETUP_CLOUD.md) and [Supabase setup](supabase/README.md)
for Google/Apple providers, redirects, development configuration and secure
billing/AI settings. Apply migrations and deploy functions only to the approved
target after review and explicit owner approval. Never put private credentials
in Flutter or chat.

The local database upgrades additively from schema 2, 3 or 4 to version 5. Drafts
have separate local, acknowledged and server revisions; offline edits remain on
the device. Existing unowned Phase 2 data is not automatically assigned to an
account. The sync client now queues/replays account-scoped snapshots, imports cloud changes and asks for conflict decisions. Two-database tests pass; hosted Supabase and real two-device acceptance remain unverified.

The membership screen requires server-confirmed entitlement before enabling
premium features. A locally cached entitlement alone never grants access on
restart. A currently verified in-memory entitlement can last until the earlier
of its expiry or 24 hours after verification; server AI calls verify entitlement
again. Real store purchases and AI provider calls remain unverified.

Android automatic app backup is disabled to avoid restoring encrypted session
data without its device key. This does not remove existing SQLite data during
upgrade/restart; uninstalling or clearing app data still removes local records.
The iOS project includes the secure-storage keychain entitlement configuration;
signing and real-device Keychain/Apple testing require the owner's Apple setup.

Review screenshots can be reproduced with
`flutter test tool/capture_complete_app_test.dart`. Onboarding captures explicitly use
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

- Current product requirements: `docs/specs/LiftFlow_Complete_App_PRD_Google_Login.txt`
- UI/UX system: `docs/specs/02_LiftFlow_UI_UX_References.md`
- Original Stitch references: `docs/references/`
- Phase 1 captures: `docs/screenshots/phase_1/`
- Phase 2 persistence captures: `docs/screenshots/phase_2/`

See `docs/FEATURE_STATUS.md` for the current feature status and remaining work.
`docs/SETUP_CLOUD.md`, `.env.example` and `supabase/README.md` describe public client
configuration and separate server-only secrets. No hosted integrations are
configured or deployed by this branch.
