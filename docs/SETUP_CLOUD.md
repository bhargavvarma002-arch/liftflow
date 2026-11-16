# LiftFlow cloud setup

This is a development setup. The complete app and hosted integrations remain in progress; see `phase-reports/complete_app_work_in_progress.md`. Do not merge or deploy without owner approval.

1. In the existing Codex cloud checkout, run `bash tool/cloud_setup.sh` to install or refresh the pinned toolchain. Source it in a new shell with `source tool/cloud_setup.sh`. The owner does not need to install Flutter, Android Studio or Supabase CLI on a laptop. iOS compilation requires a macOS runner; signing additionally needs the owner's Apple setup.
2. Copy `config/development.example.json` to the ignored `config/development.json`. Add the intended Supabase development project URL, its **public** `sb_publishable_...` key and actual HTTPS privacy/terms links. Use the registered mobile redirect. A build uses `flutter run --dart-define-from-file=config/development.json`; shell variables alone do not populate Dart compile-time settings.
3. Follow `supabase/README.md` for Google OAuth consent, the web client and exact Supabase callback, then configure Supabase's allowed mobile callback. On iOS, configure Apple as the equivalent provider before enabling `ENABLE_APPLE_SIGN_IN`. The current example application/bundle identifiers must be replaced with the owner's approved IDs before store release.
4. Configure RevenueCat and platform store products/test accounts. Add only the RevenueCat public Android/iOS SDK keys to the ignored app configuration. Set the server-only RevenueCat secret API key, entitlement ID and webhook authorization in the Supabase project secret store. Never put those secrets, the database password or a service-role key in app configuration, GitHub, screenshots or chat. Follow `supabase/README.md` for migration/function review and deployment prerequisites.
5. Install with `flutter pub get --enforce-lockfile`. Run `flutter analyze --no-pub`; `flutter test --no-pub --concurrency=1` runs all tests. Existing reference images were produced on Windows, so three Linux golden cases differ; CI runs the complete suite on Windows. Build Android with `flutter build apk --debug --no-pub`; this creates an unsigned-for-release debug artifact, not a store submission.
6. Isolated backend checks: `node --test supabase/tests/functions/*.test.mjs`, and the PostgreSQL commands in `.github/workflows/flutter.yml`. Those tests use disposable database/auth stubs and do not prove hosted Supabase behavior. Never execute their bootstrap against a real project. Deploy migrations/functions only to the approved target after review and explicit deployment approval.
7. With all services configured, verify Google/Apple sign-in and callbacks, onboarding, offline workout/restart, account isolation, checkout/restore/cancel/expiry and real store sandbox behavior on devices. Sync restore/conflicts and deletion must be accepted against an isolated real project on two devices before being advertised as verified.

Local reminders use the device time zone and inexact Android scheduling, so delivery can be delayed by battery settings. Permission is requested only when the user enables a reminder day. Sign-out/account changes clear the prior schedule; native behavior, reboot rescheduling, DST and photo-library permission must be checked on Android/iOS devices. The Flutter tests exercise scheduling logic and denied permissions with doubles, not native delivery.

The client currently upgrades SQLite to schema 5. Hosted setup still uses the
three checked-in SQL migrations in order. Deploy `entitlement`,
`revenuecat-webhook`, `ai-coach` and `delete-account` only after project review
and deployment approval. Account deletion requires signing out/in within the
last ten minutes, exact DELETE confirmation and an online server response.
`.env.example` documents variable names; it is not loaded or bundled by Flutter.

## In-app legal review

Onboarding displays `PRIVACY_TEXT_BASE64` and `TERMS_TEXT_BASE64` from the build's Dart defines inside scrollable dialogs. Add the UTF-8, base64-encoded final reviewed text of each document as JSON strings in the ignored development configuration. Both must be nonempty before onboarding consent is available. Do not use incomplete drafts or placeholder text; agree an actual version and update `AppConfig.consentVersion` when the text changes. The public `PRIVACY_URL` and `TERMS_URL` settings remain separate for other app screens and store requirements.

These settings are part of the installed app, not secrets. Changes require a new build. Check the signing certificate before replacing an installed debug APK: uninstalling can erase local-only data. Verify cloud recovery before replacing it.
