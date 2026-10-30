# Complete app work in progress

The owner approved `docs/specs/LiftFlow_Complete_App_PRD_Google_Login.txt` as the replacement product specification. This branch is an incomplete implementation checkpoint, not a release candidate. Do not merge or deploy it without the owner's approval.

## Changes prepared

- Google-first account screen and Supabase OAuth adapter, retaining older account data and omitting password forms from the initial UI. Apple browser OAuth is optional on iOS. Live provider setup, callbacks, cancellation and device behavior have not been verified against a real Supabase project.
- Onboarding additions for a fat-loss-supportive goal, barbell/rack equipment, preferred days and exercise preferences. A completed profile keeps its prior completion timestamp when edited offline, but access routing still needs to be updated for the new free tier.
- Additive SQLite schema version 4 with account identifiers, additional workout data and account-scoped document records. Migration tests preserve the original Phase 2 workout values. The workout store has been partially extended for editing and ownership; a focused isolation test checks that another account cannot load a session or claim a plan.
- An initial catalog of 46 exercises with stable identifiers and metadata. Exercise instructions, substitution coverage, library UI and the requested approximately 120 curated entries need further work.
- Initial RevenueCat gateway, training analytics models and a draft Supabase sync/entitlement migration. These are incomplete integrations. **Do not apply the new backend migration yet:** it requires further security and concurrency review.

## Latest checks

On this Linux cloud instance, `flutter analyze --no-pub` passed. `flutter test --no-pub --concurrency=1 --reporter expanded` ran 112 tests: 109 passed and 3 visual golden cases failed. The same three cases failed on the earlier Linux baseline; the prior Phase 3 branch passed all goldens on Windows. The current changes have not yet been verified on Windows CI. `flutter build apk --debug --no-pub` passed after enabling the notification plugin's required desugaring; the APK has not been run on a device.

The new standalone PostgreSQL test passed on a disposable local PostgreSQL 17 container with test-only authentication stubs. It checks account isolation, denied direct writes, replay, revision conflicts, forbidden entitlement fields and the new onboarding options. It does not establish hosted Supabase behavior or complete security review.

## Unfinished work

Free-workout routing and editing, exercise library/custom exercises, the deterministic program engine, history/progress and PR screens, sharing, settings/export/deletion, notifications, two-device sync client and conflict resolution, billing UI and verified entitlements, server AI integration and fallback, full backend/security tests, iOS/device checks and store preparation remain incomplete. The new dependencies and native setup still need Android/iOS build validation. Hosted Supabase credentials, provider configuration, legal URLs and real device testing are outstanding. No hosted service was configured, no application was deployed and no pull request was merged.
