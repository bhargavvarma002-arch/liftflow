# LiftFlow

LiftFlow is a Flutter strength-training application focused on personalized
planning, one-tap workout logging, and conservative progression guidance.

Phase 1 establishes the cross-platform app foundation, guarded navigation,
Riverpod dependency injection, and the graphite/electric-lime design system.
Authentication, persistence, AI generation, and billing are intentionally not
implemented yet.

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

The default development build opens the Welcome screen.

To open the preserved workout prototype behind the explicit development-only
foundation preview:

```powershell
flutter run --dart-define=APP_ENV=development --dart-define=ENABLE_FOUNDATION_PREVIEW=true
```

`ENABLE_FOUNDATION_PREVIEW` is ignored when `APP_ENV=production`.

## Validate

```powershell
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```

## Product references

- Product requirements: `docs/specs/01_LiftFlow_MVP_PRD.md`
- UI/UX system: `docs/specs/02_LiftFlow_UI_UX_References.md`
- Original Stitch references: `docs/references/`
- Phase 1 captures: `docs/screenshots/phase_1/`
