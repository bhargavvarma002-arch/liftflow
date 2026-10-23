# LiftFlow Phase 2 completion report

Date: 2026-10-23
Scope: Local Data Kernel and Offline Persistence

## Outcome

Phase 2 is implemented. LiftFlow now persists workout definitions, immutable
plan versions, active workout state, exercise snapshots, completed set data,
and future synchronization operations in a local SQLite database through
Drift. Workout UI state advances only after the corresponding database
transaction commits successfully.

The approved Phase 1 state is preserved by the annotated Git tag
`phase-1-approved`, which points to commit `8b91bb1` (`feat: complete phase 1
foundation`).

No Supabase, authentication, cloud synchronization worker, AI generation,
RevenueCat, or Phase 3 feature was added.

## Dependencies

Added runtime packages:

- `drift: ^2.35.2`
- `drift_flutter: ^0.3.1`
- `uuid: ^4.6.0`

Added development packages:

- `drift_dev: ^2.35.1`
- `build_runner: ^2.16.2`

The resolved dependency graph is recorded in `pubspec.lock`.

## File inventory

Created implementation files:

- `lib/core/database/app_database.dart`
- `lib/core/database/app_database.g.dart`
- `lib/core/database/database_providers.dart`
- `lib/core/ids/id_generator.dart`
- `lib/features/workout/data/development_workout_fixture.dart`
- `lib/features/workout/data/local/drift_workout_store.dart`
- `lib/features/workout/domain/repositories/sync_outbox_repository.dart`
- `lib/features/workout/domain/repositories/workout_session_repository.dart`

Created test and evidence files:

- `test/core/database/app_database_test.dart`
- `test/features/workout/data/drift_workout_store_test.dart`
- `test/helpers/fake_workout_session_repository.dart`
- `test/goldens/workout_persistence_golden_test.dart`
- `test/goldens/baselines/phase_2/01_today_fresh.png`
- `test/goldens/baselines/phase_2/02_active_workout.png`
- `test/goldens/baselines/phase_2/03_first_set_persisted.png`
- `test/goldens/baselines/phase_2/04_recovery_after_restart.png`
- `test/goldens/baselines/phase_2/05_workout_complete.png`
- `docs/phase-reports/phase_2_completion_report.md`
- `docs/screenshots/phase_2/00_emulator_system_ui_failure.png`
- `docs/screenshots/phase_2/01_today_fresh.png` through
  `05_workout_complete.png`

Modified files:

- `README.md` and `docs/README.md`
- `pubspec.yaml` and `pubspec.lock`
- `lib/app/router/app_router.dart`
- `lib/app/theme/app_theme.dart`
- `lib/features/workout/application/workout_providers.dart`
- `lib/features/workout/application/workout_session_controller.dart`
- `lib/features/workout/data/mock_workout_repository.dart`
- `lib/features/workout/domain/models/exercise_prescription.dart`
- `lib/features/workout/domain/models/logged_set.dart`
- `lib/features/workout/domain/models/workout_plan.dart`
- `lib/features/workout/domain/models/workout_session_state.dart`
- `lib/features/workout/domain/repositories/workout_repository.dart`
- `lib/features/workout/presentation/screens/active_workout_screen.dart`
- `lib/features/workout/presentation/screens/today_workout_screen.dart`
- `lib/features/workout/presentation/widgets/primary_action_button.dart`
- `test/features/workout/application/workout_session_controller_test.dart`
- `test/features/workout/presentation/workout_flow_test.dart`
- `linux/flutter/generated_plugins.cmake`
- `windows/flutter/generated_plugins.cmake`

## Implementation

### Database

The database lives at `lib/core/database/app_database.dart`, uses schema version
2, enables SQLite foreign keys on open, and contains these tables:

| Table | Purpose |
| --- | --- |
| `exercise_catalog_entries` | Stable exercise identity and equipment/load metadata |
| `exercise_definitions` | Versioned exercise definition content |
| `workout_plans` | Stable workout plan identity |
| `workout_plan_versions` | Immutable named/scheduled plan versions |
| `workout_plan_exercises` | Ordered prescription snapshots for a plan version |
| `workout_sessions` | Active/completed state, draft inputs, position, rest deadline, revisions, and timestamps |
| `session_exercises` | Immutable exercise prescriptions copied into a session |
| `workout_set_logs` | Target and actual weight/reps, nullable RPE, set type, completion/deletion timestamps, and revisions |
| `sync_outbox_entries` | Stable operation ID, entity/revision, payload, status, retry schedule, attempts, and errors |

Foreign keys preserve the plan/session hierarchy. Unique constraints prevent a
duplicate plan version, duplicate position within a plan/session, duplicate set
number and type for an exercise, and duplicate outbox operation for an entity
revision and operation kind.

Schema migration coverage creates the sync outbox when upgrading a version 1
database to version 2. New databases create the complete schema.

### Repository and transaction behavior

`DriftWorkoutStore` implements the workout plan, workout session, and sync
outbox repository contracts. Riverpod exposes the database and repository
instances to the application.

- Starting a workout creates the session and immutable exercise snapshots in
  one transaction.
- Weight and rep edits are persisted as session draft state.
- Completing a set writes target and actual values, RPE, type, timestamp,
  session position/rest state, revisions, and outbox operations atomically.
- A stale concurrent complete-set command is a no-op, and the database unique
  key provides a second duplicate barrier.
- If any outbox write fails, the set log and session advancement roll back.
- Undo soft-deletes the most recent set, restores the active position and
  actual inputs, and writes delete/upsert outbox operations.
- Recovery reads the latest active session and reconstructs the full domain
  state, including logged sets and an absolute rest deadline.
- Controller state is updated only from the successfully persisted result.
  Rapid taps are locked while a write is in progress, and failures leave the
  visible workout position unchanged while showing an error.

### Future-sync readiness

Each locally changed session or set receives a UUID operation identifier and an
entity revision. Outbox rows retain pending, failed, or synced status, retry
count, next/last attempt timestamps, and the last error. A retry query returns
pending or due failed operations in creation order. This phase deliberately
does not contact a backend or start a background upload worker.

### Sample data boundary

The production/default route never inserts a fake workout. A deterministic
fixture is inserted only when both of these development flags are supplied:

```powershell
flutter run --dart-define=APP_ENV=development --dart-define=ENABLE_FOUNDATION_PREVIEW=true
```

`ENABLE_FOUNDATION_PREVIEW` is ignored in production configuration.

## Automated verification

The verification suite covers:

- clean schema initialization and presence of every required table;
- an actual file-backed schema version 1 to version 2 migration;
- immutable plan and session exercise snapshots;
- create/read/update flows for draft values and completed sets;
- target versus actual values, RPE, set type, timestamps, rest deadline, and
  outbox payload persistence;
- concurrent duplicate set submission prevention;
- full transaction rollback when outbox insertion fails;
- retry metadata without operation loss;
- close/reopen recovery using a real SQLite file;
- controller success, failure, rapid-tap, undo, and rest behavior;
- full workout widget flow and Phase 1 visual/regression coverage;
- deterministic Phase 2 screenshots for fresh, active, persisted, recovered,
  and completed states.

Validation commands:

```powershell
dart format lib test
flutter analyze
flutter test --concurrency=1 --reporter expanded
flutter build apk --debug
```

Final results:

- `dart format lib test`: passed; 70 files checked and one final formatting
  adjustment applied.
- `flutter analyze`: passed with **No issues found**.
- `flutter test --concurrency=1 --reporter expanded`: **33/33 tests passed**.
- `flutter build apk --debug`: passed; the default debug APK is at
  `build/app/outputs/flutter-apk/app-debug.apk` (171,853,258 bytes, SHA-256
  `819AF0658FCFBA28FDCB5277223CD82992E8EF3E5612835E202C3199753BA283`).

Windows reported that Developer Mode is disabled while restoring package
metadata, but dependency resolution completed and the Android build succeeded.
Enabling Developer Mode is still recommended for reliable Flutter plugin
symlink creation on all desktop targets.

## Android device validation

The Phase 2 preview APK built and installed on the configured Pixel 10 API 37.2
AVD. The app reached the Today screen, but the AVD became unreliable before a
complete tap-through could be performed. Android displayed **System UI isn't
responding**; logcat showed the emulator UWB service repeatedly aborting because
`/dev/uwb0` was unavailable, followed by system binder/ANR pressure. Android's
low-memory killer then terminated `com.example.liftflow` to free approximately
445 MB. There was no Flutter exception or LiftFlow application crash preceding
that kill.

Therefore, the Android end-to-end device flow is **blocked and not reported as
passed**. The evidence capture is
[`00_emulator_system_ui_failure.png`](../screenshots/phase_2/00_emulator_system_ui_failure.png).

The remaining images are deterministic Flutter widget-test captures, not
claims of a completed emulator run:

- [`01_today_fresh.png`](../screenshots/phase_2/01_today_fresh.png)
- [`02_active_workout.png`](../screenshots/phase_2/02_active_workout.png)
- [`03_first_set_persisted.png`](../screenshots/phase_2/03_first_set_persisted.png)
- [`04_recovery_after_restart.png`](../screenshots/phase_2/04_recovery_after_restart.png)
- [`05_workout_complete.png`](../screenshots/phase_2/05_workout_complete.png)

## Manual verification on a stable emulator or phone

Use a physical Android device or a stable AVD (an API 35 image is a practical
fallback for the affected API 37.2 AVD).

1. Enable Windows Developer Mode if Flutter requests symlink support.
2. From the repository root, run `flutter pub get`.
3. List targets with `flutter devices` and start the preview using the command
   below, adding `-d <device-id>` if more than one target is connected.

   ```powershell
   flutter run --dart-define=APP_ENV=development --dart-define=ENABLE_FOUNDATION_PREVIEW=true
   ```

4. Confirm the Today screen shows the local development workout and tap **Start
   Workout**.
5. Change weight and reps, tap **Complete Set** once, and verify the next set is
   selected and the rest timer appears.
6. Tap rapidly during another completion attempt and confirm only one set is
   recorded.
7. Stop/force-close the app without uninstalling it or clearing app data.
8. Launch the same command again. Confirm **Resume Workout** appears, then check
   that the set count, last actual values, next active set, and rest state are
   restored.
9. Finish the workout, verify the summary, use **Undo last set**, and confirm the
   workout returns to the correct active set.
10. Complete it again, close/reopen the app, and confirm there is no unfinished
    session offered.

Uninstalling the app or clearing its storage intentionally deletes the local
SQLite database and cannot be used as a restart/recovery test.

## Known limitations

- Cloud upload, conflict resolution with a server, and a background sync worker
  are intentionally deferred; this phase provides the durable outbox contract.
- Authentication and per-user ownership are deferred with the backend phase.
- The deterministic workout exists only behind the development preview flags.
- iOS compilation was not performed because this verification environment is
  Windows; the persistence package is configured for Flutter native platforms.
- The configured Pixel 10 API 37.2 AVD must be repaired or replaced before its
  end-to-end device check can be signed off.
