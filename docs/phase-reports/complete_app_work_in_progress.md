# Complete app work in progress

The owner approved `docs/specs/LiftFlow_Complete_App_PRD_Google_Login.txt` as the replacement product specification. This branch is an incomplete implementation checkpoint, not a release candidate. Do not merge or deploy it without the owner's approval.

## Changes prepared

- Google-first account screen and Supabase OAuth adapter, retaining older account data and omitting password forms from the initial UI. Apple browser OAuth is optional on iOS. Live provider setup, callbacks, cancellation and device behavior have not been verified against a real Supabase project.
- Onboarding additions for a fat-loss-supportive goal, barbell/rack equipment, preferred days and exercise preferences. A completed profile keeps its prior completion timestamp when edited offline, and the free workout route remains accessible.
- Additive SQLite schema version 5 with account identifiers, additional workout data and account-scoped document records. Migration tests preserve the original Phase 2 workout values. The workout store has been partially extended for editing and ownership; a focused isolation test checks that another account cannot load a session or claim a plan.
- A free quick-workout flow lets a signed-in user who completed onboarding select exercises, start a local workout and log sets. A widget test selects two exercises, saves a set and recovers the active session. The session management screen now supports pause/resume, notes, rest changes, exercise reordering/addition/skipping, set-count changes, saved-set editing, early finish and abandonment. Tests preserve saved sets and verify persistence. Live account sign-in and end-to-end device acceptance remain outstanding.
- Progress and history show actual completed-session totals, volume and records, with a period filter and a session detail/delete flow. A widget test verifies the displayed volume and recalculation after deletion. Volume and per-exercise charts now use actual recorded values, with accessible point lists. Saved sets can be edited from history and projections recompute. Workout and PR cards offer square/Story PNG export with deliberate metric selection; native gallery/share behavior still needs device testing.
- An initial catalog of 46 exercises with stable identifiers and metadata. The library supports search, equipment filtering and account-scoped custom exercises. These can be selected for quick workouts and included in the new account-scoped sync client. Instructions, substitution coverage and the requested approximately 120 curated entries need further work.
- The profile shows onboarding answers, offers editing and warns before signing out with unsynchronized changes, including blocked/conflicted operations and changes waiting for retry. Local JSON and CSV exports can be passed to the device share sheet; the CSV encoder is tested, but the native share flow has not been exercised on a device. Membership displays store products when configured; live store and device acceptance are not yet verified. Account-scoped rest/haptics/time preferences and optional weekly reminders are implemented; local permission-denial and schedule tests pass, while native delivery remains unverified. Account deletion now uses an authenticated server endpoint and verified local cleanup; it requires hosted/device acceptance.
- New local tests verify that a quick workout queues its plan with matching persisted identifiers, and that delayed acknowledgements cannot move document revisions backwards. The sync client now persists CAS bases before sending, retries exact operations after lost responses, imports native projections with a transactional cursor, and requires explicit conflict decisions. Two-database tests verify restores/edits/deletions and active-workout protection; hosted two-device behavior remains unverified.
- A rules-based planner can construct four-week drafts for two to six training days without inventing starting loads. Focused tests cover equipment, exclusions, schedule constraints, deterministic output and daylight-saving transitions. The profile exposes a preview; saving all days is atomic and requires a verified entitlement. Tests cover allowed and denied access and rollback. Free manual routine creation/editing/duplication is wired and tested; edits create immutable versions and preserve historical sessions. Full adaptive progression, polished regeneration and concurrent numeric-version conflicts still need work.
- RevenueCat SDK adapter and membership screen use server-confirmed entitlement; a store callback alone never grants access. Account-switch, cancel, restore and expiry are covered by test doubles. A cached value alone cannot grant access on restart; an in-memory server verification can remain valid up to the earlier of expiry and 24 hours. The AI endpoint independently checks server entitlement. No live purchase, hosted billing, provider callback or device flow has been verified.
- Supabase functions for entitlement verification, a secret-checked RevenueCat webhook, and AI guidance with catalog validation, a daily limit and explicitly labelled rules-based fallback. They have local mocked tests and pass Deno type-checking, but are undeployed and need security/provider/device acceptance. AI does not yet use workout history or custom exercises. **Do not apply the new backend migrations yet:** further security and concurrency review is required.
- Open workout/history/profile child routes hide prior-account data after a switch; late workout and AI responses are ignored, and unsaved onboarding fields reset for the new account. Focused regression tests cover these cases.
- Optional body-weight history saves canonical kilograms, converts kg/lb, updates an existing calendar date and tombstones deletion. Tests verify conversion, persistence and account isolation. These values are excluded from AI requests and achievement cards.

## Latest checks

On this Linux cloud instance, `flutter analyze --no-pub` and all **185 non-golden tests passed** on this revision. PNG-rendering tests validate actual 1080×1080 square and 1080×1920 Story output. The last full Linux suite before the latest screen additions had 160 passing tests and the same three visual golden failures seen on the earlier Linux baseline. Do not rebaseline or disable those assertions to hide the platform difference. GitHub CI passed checkpoint `5468498` in all four jobs, including Windows goldens, Linux, PostgreSQL authorization and unsigned iOS compilation. The last sign-out conflict-warning adjustment passed the full local functional suite; exact-head CI is linked from PR #2. The latest Android debug APK and web compilation both passed after the environment restart. The APK has not been run on a device.

Sixteen mocked edge-function tests, Deno type-checks, and the standalone PostgreSQL test passed on a disposable local PostgreSQL 17 container with test-only authentication stubs. It checks account isolation, denied direct writes, replay, revision conflicts, forbidden entitlement fields and the new onboarding options. It does not establish hosted Supabase behavior or complete security review.

## Unfinished work

The full exercise catalog and instruction/substitution coverage, timed/distance logging, full progression and regeneration rules, concurrent same-routine numeric-version conflicts, advanced analytics/calendar views, complete help/support and consent analytics, native export/reminder acceptance, hosted two-device sync, live auth/deletion/billing/AI acceptance, full security review, accessibility/device checks and store preparation remain incomplete. See `../FEATURE_STATUS.md` for precise feature status. Hosted Supabase configuration, provider setup, legal URLs and real device testing are outstanding. No hosted service was configured, no application was deployed and no pull request was merged.

## Screenshots and artifacts

`docs/screenshots/complete_app/` contains 19 current Flutter-widget captures. They use explicit test fixtures for populated workouts/profile/history and honest unconfigured states for sign-in, billing and AI. They are not evidence of real user accounts, live purchases, hosted AI or device execution. Run `flutter test --no-pub tool/capture_complete_app_test.dart` to reproduce them. The local Android debug build is `build/app/outputs/flutter-apk/app-debug.apk`.

- `01_google_setup_required.png`: unconfigured Google-first sign-in.
- `02`–`05`: empty workout, exercise selection/library and rules-based plan preview.
- `06`–`12`: progress, history, profile, membership, unavailable AI, active workout and summary.
- `13_workout_tools_fixture.png`, `14_settings_fixture.png`, `15_body_weight_empty_fixture.png`, `16_share_card_fixture.png`: the latest session management, settings, body-history empty state and card preview.

- `17_sync_unconfigured_fixture.png`, `18_delete_account_fixture.png`, `19_routine_editor_fixture.png`: cloud setup state, deletion explanation/confirmation and free routine editor.

## Architecture additions

SQLite v5 stores an upload's compare-and-swap base before sending and a separate
per-account pull cursor. A document, its native projection and cursor commit in
one transaction. Conflicts preserve local data and require confirmation against
the reviewed server revision. New accounts never claim ownerless Phase 2 rows.
A successfully deleted account gets a durable local marker before cleanup, so
late onboarding/document responses cannot resurrect its data. Server deletion
requires the authenticated account to have signed in within ten minutes; it
never accepts a caller-supplied target UUID. All hosted behavior is unverified.
