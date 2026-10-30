# Complete app work in progress

The owner approved `docs/specs/LiftFlow_Complete_App_PRD_Google_Login.txt` as the replacement product specification. This branch is an incomplete implementation checkpoint, not a release candidate. Do not merge or deploy it without the owner's approval.

## Changes prepared

- Google-first account screen and Supabase OAuth adapter, retaining older account data and omitting password forms from the initial UI. Apple browser OAuth is optional on iOS. Live provider setup, callbacks, cancellation and device behavior have not been verified against a real Supabase project.
- Onboarding additions for a fat-loss-supportive goal, barbell/rack equipment, preferred days and exercise preferences. A completed profile keeps its prior completion timestamp when edited offline, and the free workout route remains accessible.
- Additive SQLite schema version 4 with account identifiers, additional workout data and account-scoped document records. Migration tests preserve the original Phase 2 workout values. The workout store has been partially extended for editing and ownership; a focused isolation test checks that another account cannot load a session or claim a plan.
- A free quick-workout flow lets a signed-in user who completed onboarding select exercises, start a local workout and log sets. A widget test selects two exercises, saves a set and recovers the active session. Live account sign-in is not yet configured; advanced workout editing and end-to-end device acceptance remain outstanding.
- Progress and history show actual completed-session totals, volume and records, with a period filter and a session detail/delete flow. A widget test verifies the displayed volume and recalculation after deletion. Charts, history editing and sharing are not implemented.
- An initial catalog of 46 exercises with stable identifiers and metadata. The library supports search, equipment filtering and account-scoped custom exercises. These can be selected for quick workouts; cloud sync is not yet implemented. Instructions, substitution coverage and the requested approximately 120 curated entries need further work.
- The profile shows onboarding answers, offers editing and warns before signing out with unsynchronized changes. Local JSON and CSV exports can be passed to the device share sheet; the CSV encoder is tested, but the native share flow has not been exercised on a device. Membership, app preferences and account deletion are not implemented.
- New local tests verify that a quick workout queues its plan with matching persisted identifiers, and that delayed acknowledgements cannot move document revisions backwards. These checks prepare for sync but do not implement or verify the sync client.
- A rules-based planner can construct four-week drafts for two to six training days without inventing starting loads. Focused tests cover equipment, exclusions, schedule constraints, deterministic output and daylight-saving transitions. The planner is not wired to plan screens, persistence or verified premium access, and it does not yet cover all progression requirements.
- Initial RevenueCat gateway, training analytics models and a draft Supabase sync/entitlement migration. These are incomplete integrations. **Do not apply the new backend migration yet:** it requires further security and concurrency review.

## Latest checks

On this Linux cloud instance, `flutter analyze --no-pub` passed and all 141 non-golden tests passed. All 24 planner tests also passed in the New York time zone, including a daylight-saving transition. The last full Linux suite before the latest UI additions had 109 passing tests and 3 visual golden failures; the same three cases failed on the earlier Linux baseline. Windows CI passed the earlier checkpoint at `89220d4`, including the complete test suite. The latest changes require a fresh Windows CI run. `flutter build apk --debug --no-pub` passed after enabling the notification plugin's required desugaring; the APK has not been run on a device.

The new standalone PostgreSQL test passed on a disposable local PostgreSQL 17 container with test-only authentication stubs. It checks account isolation, denied direct writes, replay, revision conflicts, forbidden entitlement fields and the new onboarding options. It does not establish hosted Supabase behavior or complete security review.

## Unfinished work

Advanced free-workout editing, the full exercise catalog and substitution coverage, planner integration and full progression rules, progress charts and PR sharing, history editing, settings/account deletion, native export testing, notifications, two-device sync client and conflict resolution, billing UI and verified entitlements, server AI integration and fallback, full backend/security tests, iOS/device checks and store preparation remain incomplete. Hosted Supabase credentials, provider configuration, legal URLs and real device testing are outstanding. No hosted service was configured, no application was deployed and no pull request was merged.
