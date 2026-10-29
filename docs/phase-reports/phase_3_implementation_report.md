# Phase 3 — Authentication and fitness onboarding

Date: 29 October 2026. Branch: `feat/phase-3-auth-onboarding`.
Base: `4b66146f940152d9dccae8608b4d2db9af3f8007` (approved Phase 2).

**Status: implementation prepared for review; hosted acceptance is
`NEEDS_OWNER_CONFIGURATION`.** This is not completion of the full MVP or a claim
that real Supabase/Apple accounts have been tested. Nothing has been merged,
signed for distribution, or deployed to an external backend.

## Implemented behavior

- Real Supabase SDK adapters for email signup/sign-in, email confirmation,
  password-reset PKCE/recovery, password update/cancel and sign-out. Apple
  browser OAuth is explicitly opt-in, not a simulated/native Apple flow.
- Session credentials use platform secure storage. Missing/invalid setup or
  secure-startup failure leaves auth unavailable; there is no fake login or
  unencrypted fallback. Public app configuration rejects backend secret keys.
- Eight real Flutter onboarding questions, editable review, inline validation,
  optional constraint skipping and legal links/consent. Heights support cm or
  separate feet/inches; weights support kg/lb, normalized without unit-toggle
  drift. Input and keyboard/safe-area behavior are tested.
- Account-specific durable Drift drafts with separate local, acknowledged-local
  and remote revisions. Queued edits, retries and explicit keep-device/use-cloud
  conflict resolution retain newer answers. Identity is checked after async
  boundaries; network requests retain the captured user's bearer identity.
- Supabase migration with owner-only reads, RPC-only writes, revision
  compare-and-swap, strict profile validation and atomic consent/finalization.
  Completion is bound to the exact validated draft revision. Client booleans,
  old completion timestamps and late responses cannot grant completion/premium.
- Additive SQLite schema 2 → 3 migration. Existing workouts, session snapshots,
  set logs, recovery deadlines and outbox rows are not modified, uploaded,
  deleted on logout or silently assigned to a newly signed-in account.
- Loading/error/recovery-aware routing. Completed profiles reach a truthful
  profile-ready boundary; this phase generates no AI plan and grants no paid
  access. The existing explicit development fixture remains isolated and is
  disabled when real Supabase settings are supplied.
- Android production Internet permission and mobile callback; iOS callback and
  Keychain entitlement configuration. Android automatic backup is disabled so
  encrypted session data is not restored without its device key. This does not
  erase SQLite records during upgrades/restarts. iOS signing/device validation
  remains outstanding.
- Pinned cloud tool setup/activation and CI jobs for Linux checks, the complete
  Windows test suite and an unsigned iOS compile. Workflow presence does not
  establish that hosted CI or native device tests have passed.

## Verification performed in this cloud machine

Flutter 3.47.7 / Dart 3.13.5; verified Temurin JDK 21.0.13+9; Android SDK 35/36,
NDK 28.2 and CMake. Java uses the environment's trusted system CA store; TLS and
package/checksum verification remain enabled.

| Check | Actual result |
|---|---|
| Base `4b66146` analysis | No issues |
| Base full tests | 30 passed, 3 golden-test failures |
| Final formatting / analysis | Passed; no issues |
| Final full `flutter test --no-pub --concurrency=1 --reporter expanded` | **114 passed, 3 failed**, runner exit 1 |
| Windows CI complete suite | **117 passed**, including every golden with the fixed clock |
| Golden regression comparison | The initial seven outputs matched Phase 2 byte-for-byte; after fixing its test clock, only the first-persisted timer reference was intentionally corrected from a reviewed Windows capture |
| Real populated SQLite v2 → v3 upgrade | Passed, including unchanged workouts, sets, recovery and pending outbox values |
| Auth/remote adapter tests | Actual Supabase SDK against test-only loopback HTTP; PKCE, requests, safe errors and captured-identity/revision checks passed |
| Onboarding repository/controller tests | Real SQLite plus explicit test auth/remote fixtures; offline/retry, account switching, stale acknowledgements and completion checks passed |
| PostgreSQL authorization tests | Standalone suite passed locally and in CI on disposable PostgreSQL 17 with local-only auth-role stubs; ownership, invalid payloads, CAS, revision-bound completion and replay |
| Hosted Supabase pgTAP | 32 assertions supplied, **not run against hosted Supabase** |
| Android debug APK | Built successfully; not installed/run on an emulator/device |
| Web release build | Passed |
| Release browser smoke | Welcome opens real account form; unconfigured signup disabled; no browser errors |
| Widget screenshot capture | Passed separately; fixture onboarding captures and real unconfigured account state |
| iOS compile / device / Apple login | Unsigned iOS compile passed in GitHub macOS CI. Signing, native-device checks and Apple login remain unverified |
| Real email delivery, hosted RLS, real sign-in/profile sync | Not run; owner project/setup still required |

The web smoke covers Welcome and unconfigured account access only. Phase 2's
Drift initializer is native; authenticated browser storage additionally requires
web/WASM options/assets and is not established by the successful web compile.
This increment targets Android/iOS and native SQLite tests. `flutter run`
requires a supported attached target; no emulator/device execution is claimed.

The Linux failing cases are the two Welcome goldens and the Phase 2 persistence
golden scenario: seven platform-sensitive images across three cases. No image
assertions were disabled. Linux CI runs non-golden checks and Windows runs the
complete suite on the platform that produced the reference images.

Windows CI also exposed an inherited date-dependent fixture defect. The fake
repository used 23 October while the controller used real time, so its rest bar
expired as the calendar advanced. A shared injectable clock now defaults to
`DateTime.now` in production and is fixed consistently in the golden fixture.
The test additionally asserts one persisted set and `Rest 1:30`. The single
`03_first_set_persisted.png` reference was corrected using the actual Windows
CI capture, manually reviewed: its isolated difference contains only the timer
text (`99:59` → `1:30`). All six other reference images remain untouched. The
historical Phase 2 screenshot/report is retained. This is an explicit fixture
correction, not regeneration to hide a product regression.

Final review also added same-account token-refresh, latest-local fallback and
nonblocking typing regressions. A token refresh no longer reloads/unmounts the
wizard, and delayed local saves leave numeric input enabled.

Current-instance logs and comparison images are retained outside the checkout
under `/workspace/reports/phase-3/`. The APK is
`build/app/outputs/flutter-apk/app-debug.apk`; it is a debug build, not a release
artifact or store submission.

## Screenshots actually produced

`docs/screenshots/phase_3/` contains the unconfigured account screen, eight
question/review widget captures and release-browser Welcome/account captures.
Files ending `_widget_fixture.png` use explicitly supplied test answers and
do **not** demonstrate a live Supabase user, server save or emulator execution.

- [Account setup state](../screenshots/phase_3/00_account_setup_required.png)
- [Measurements](../screenshots/phase_3/04_measurements_widget_fixture.png)
- [Editable review](../screenshots/phase_3/09_review_widget_fixture.png)
- [Release browser account screen](../screenshots/phase_3/11_release_account_setup_required.png)

Reproduce UI captures with `flutter test tool/capture_phase3_test.dart`.

## Owner configuration and manual acceptance

No private value should be sent in chat. Follow [backend setup](../../supabase/README.md).

1. Supply the development project's HTTPS URL and **publishable** client key.
   The app intentionally accepts the public `sb_publishable_...` key format,
   not opaque legacy JWT/service-role credentials.
2. Review [the migration](../../supabase/migrations/202610290001_phase3_auth_onboarding.sql).
   Apply it only to the intended empty development project using the dashboard
   SQL Editor/authorized migration tooling, or explicitly approve a deployment
   path. The agent has not deployed it. Existing backend schemas require review
   and an adapted non-destructive migration, not dropping tables.
3. Enable email auth; configure confirmation/recovery delivery and test users.
   Allow `com.liftflow.app://login-callback/` and keep the app/native settings
   consistent. Enter actual HTTPS terms/privacy URLs in an ignored public
   `config/development.json` copied from the example.
4. Run in this cloud with
   `flutter run --dart-define-from-file=config/development.json`; no tool
   installation on the owner's computer is required. For native callbacks use
   the APK on a supported device/emulator; browser checks do not replace that.
5. Verify signup/confirmation/sign-in, reset/update/cancel and cold restart.
   Complete a partial wizard, interrupt/reopen, switch units/back/edit, then
   finish review. Test offline edits/reconnect and two-account isolation. Verify
   a real server profile and matching revision before marking live acceptance.
6. Configure Apple provider/client identifiers and its browser OAuth callback
   before enabling its button; record iOS/macOS and real-device checks separately.

## Remaining phase gates

Live Phase 3 acceptance remains blocked on the owner configuration above. Later
PRD phases (catalog, server AI/protected preview, RevenueCat/store verification,
production tracker integration, progression, history, plan editing and launch)
are not represented as implemented. AI keys, backend credentials and billing
secrets never belong in the app configuration.

The branch is for review. Do not merge or deploy it without owner approval.

## File inventory

The following inventory includes generated registrations/database code and
documentation/capture evidence, not just hand-written implementation files.

```text
.github/workflows/flutter.yml
.gitignore
README.md
android/app/src/main/AndroidManifest.xml
config/development.example.json
docs/README.md
docs/phase-reports/phase_3_implementation_report.md
docs/screenshots/phase_3/00_account_setup_required.png
docs/screenshots/phase_3/01_goal_widget_fixture.png
docs/screenshots/phase_3/02_experience_widget_fixture.png
docs/screenshots/phase_3/03_age_widget_fixture.png
docs/screenshots/phase_3/04_measurements_widget_fixture.png
docs/screenshots/phase_3/05_equipment_widget_fixture.png
docs/screenshots/phase_3/06_training_days_widget_fixture.png
docs/screenshots/phase_3/07_duration_widget_fixture.png
docs/screenshots/phase_3/08_optional_constraints_widget_fixture.png
docs/screenshots/phase_3/09_review_widget_fixture.png
docs/screenshots/phase_3/10_release_welcome.png
docs/screenshots/phase_3/11_release_account_setup_required.png
docs/specs/LiftFlow_Codex_Cloud_PRD_v2.md
ios/Runner.xcodeproj/project.pbxproj
ios/Runner/Info.plist
ios/Runner/Runner.entitlements
lib/app/config/app_config.dart
lib/app/router/app_route_guard.dart
lib/app/router/app_route_paths.dart
lib/app/router/app_router.dart
lib/app/state/app_access_controller.dart
lib/app/state/app_access_state.dart
lib/core/auth/secure_session_storage.dart
lib/core/database/app_database.dart
lib/core/database/app_database.g.dart
lib/features/auth/application/auth_providers.dart
lib/features/auth/data/supabase_auth_repository.dart
lib/features/auth/domain/auth_repository.dart
lib/features/auth/presentation/account_access_screen.dart
lib/features/onboarding/application/onboarding_controller.dart
lib/features/onboarding/data/onboarding_repository.dart
lib/features/onboarding/domain/onboarding_draft.dart
lib/features/onboarding/presentation/onboarding_page.dart
lib/features/onboarding/presentation/onboarding_screen.dart
lib/features/onboarding/presentation/profile_ready_screen.dart
lib/features/workout/application/workout_providers.dart
lib/features/workout/presentation/screens/today_workout_screen.dart
lib/main.dart
linux/flutter/generated_plugin_registrant.cc
linux/flutter/generated_plugins.cmake
macos/Flutter/GeneratedPluginRegistrant.swift
pubspec.lock
pubspec.yaml
supabase/README.md
supabase/migrations/202610290001_phase3_auth_onboarding.sql
supabase/tests/onboarding_security.test.sql
supabase/tests/standalone/bootstrap.sql
supabase/tests/standalone/onboarding_security.sql
test/app/config/supabase_config_test.dart
test/app/router/app_route_guard_test.dart
test/core/database/app_database_test.dart
test/core/database/onboarding_migration_test.dart
test/features/auth/account_access_screen_test.dart
test/features/auth/supabase_auth_repository_test.dart
test/features/onboarding/application/onboarding_controller_test.dart
test/features/onboarding/data/onboarding_repository_test.dart
test/features/onboarding/data/supabase_onboarding_remote_test.dart
test/features/onboarding/domain/onboarding_draft_test.dart
test/features/onboarding/presentation/onboarding_screen_test.dart
test/features/welcome/presentation/welcome_screen_test.dart
test/goldens/baselines/phase_2/03_first_set_persisted.png
test/goldens/workout_persistence_golden_test.dart
tool/capture_phase3_test.dart
tool/cloud_setup.sh
windows/flutter/generated_plugin_registrant.cc
windows/flutter/generated_plugins.cmake
```
