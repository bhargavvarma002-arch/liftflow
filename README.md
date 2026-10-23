# LiftFlow

LiftFlow is a Flutter strength-training application focused on personalized
planning, one-tap workout logging, and conservative progression guidance.

Phase 2 adds a local-first data kernel to the cross-platform app foundation.
Workout plans, immutable plan versions, active sessions, set logs, recovery
state, and a future-sync outbox are persisted in SQLite through Drift. A set is
shown as complete only after its transaction succeeds.

Supabase, authentication, AI generation, cloud synchronization, and billing are
intentionally outside this phase.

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

- Product requirements: `docs/specs/01_LiftFlow_MVP_PRD.md`
- UI/UX system: `docs/specs/02_LiftFlow_UI_UX_References.md`
- Original Stitch references: `docs/references/`
- Phase 1 captures: `docs/screenshots/phase_1/`
- Phase 2 persistence captures: `docs/screenshots/phase_2/`
