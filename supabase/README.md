# Phase 3 Supabase setup

This directory prepares authentication and resumable fitness onboarding only.
It does not configure AI, purchases, entitlements, workout cloud sync, or a
production backend automatically. The existing Drift workout tables remain the
local source of truth and are not uploaded or assigned to an account here.

## Owner configuration for the current Google-first PRD

The Phase 3 migration below is preserved. The app now presents Google sign-in
and an optional iOS Apple sign-in; the historical email/password UI is no
longer the initial experience. Do not silently link legacy accounts by email.
No backend migration or function has been deployed by this branch.

1. Use the intended **development** Supabase project. In the dashboard's
   **Connect** or **Project Settings → API Keys**, find its project URL and
   public `sb_publishable_...` key. Copy `config/development.example.json` to
   the ignored `config/development.json` and fill in these values plus actual
   HTTPS terms/privacy URLs. Never put backend secrets in the app.
2. In Google Cloud's Google Auth Platform, configure the consent screen and
   create the web OAuth client used by Supabase. Register the exact Supabase
   callback shown in **Authentication → Providers → Google** as the Google
   authorized redirect. Place the Google client ID and confidential client
   secret in that Supabase provider configuration, not in Flutter or chat.
   Add the necessary test users before publishing the Google consent screen.
3. Enable Google in Supabase Auth. In **Authentication → URL Configuration**,
   allow the app callback `com.liftflow.app://login-callback/`. This app uses
   Supabase browser OAuth/PKCE; the Supabase callback and the mobile app callback
   are different URLs and each must be configured in its respective console.
   Verify the actual Android application ID and iOS bundle ID before release;
   their current `com.example` identifiers need owner-approved final IDs.
4. For iOS, configure the Apple provider and Apple Developer identifiers,
   capabilities and signing, then enable `ENABLE_APPLE_SIGN_IN` in the app
   build configuration. Test Google and Apple on real devices, including private
   relay accounts. Do not combine separate accounts based solely on email.
5. Review all migrations and security tests for the target database. Apply
   them only to the intended development project after explicit authorization.
   Existing nonempty schemas need a non-destructive migration review. Never run
   standalone test bootstrap or fixture users in a hosted project.
6. Configure RevenueCat, real store products and test users. Put only its public
   Android/iOS SDK keys in app build configuration. Set the server-only
   `REVENUECAT_SECRET_KEY`, `REVENUECAT_ENTITLEMENT_ID` and
   `REVENUECAT_WEBHOOK_AUTHORIZATION` as Supabase Edge Function secrets. The
   webhook authorization value must exactly match the one configured in
   RevenueCat. Supabase supplies its project URL, anon key and service-role key
   to its Edge runtime; service-role and RevenueCat secrets never enter Flutter.
7. After code/security review and explicit deployment approval, deploy the
   `entitlement` and `revenuecat-webhook` functions and register the webhook URL
   in RevenueCat. `supabase/config.toml` disables the gateway's user-JWT check
   only for the webhook, whose handler validates its configured authorization
   header and independently queries RevenueCat. Test purchases, restore,
   cancellation, expiry and replay in each store's sandbox. Until then membership
   cannot be presented as live or verified.
8. Verify a new Google account, returning login, callback cancellation,
   profile completion, offline edits and a second-account isolation test on
   supported devices. Run `flutter run --dart-define-from-file=config/development.json`
   in a configured cloud environment; shell variables alone do not populate
   Dart's compile-time values. See `docs/SETUP_CLOUD.md` and the work-in-progress
   report for precise status.

## Data and authorization contract

- `profiles` contains validated, finalized onboarding fields and server-created
  consent/completion timestamps. Authenticated clients may select their own row;
  they cannot insert/update/delete profiles directly.
- `onboarding_drafts` is account-scoped, versioned and readable only by its
  authenticated owner. Direct client writes are disabled, including ownership
  reassignment.
- `save_onboarding_draft(p_payload, p_step, p_expected_revision)` returns the new
  server revision. Use expected revision `0` only for a new draft. Existing
  drafts require the exact current revision. SQLSTATE `40001` with
  `onboarding_conflict` means the client must retrieve/reconcile current answers,
  not silently retry an overwrite.
- `finalize_onboarding(p_payload, p_expected_revision, p_consent_version)` checks
  all required fields on the server, applies the same revision comparison and
  writes the final draft/profile atomically. It returns the new revision. The
  app confirms `profiles.onboarding_revision` matches the current draft revision
  and that the draft remains valid before treating `completed_at` as completion.
- Both RPCs derive the owner exclusively from `auth.uid()`, never a supplied
  user ID. The narrowly scoped `SECURITY DEFINER` functions have an empty search
  path, fully qualified tables and execution grants only for `authenticated`.
- `consent` must be JSON `true`, and the policy version must be nonempty. Current
  app consent copy/version is `2026-10-29`; changing the copy requires updating
  the corresponding client version and reviewing any re-consent policy.
- Final payload keys: `goal`, `experience`, `age`, `height_cm`, `weight_kg`,
  `equipment`, `custom_equipment`, `training_days`, `session_minutes`,
  `constraints`, `units`, `consent`. Extra local metadata is not authoritative.
- Goal values: `build_muscle`, `strength`, `general_fitness`, `endurance`.
  Experience: `beginner`, `intermediate`, `advanced`. Equipment: `full_gym`,
  `dumbbells`, `bodyweight`, `custom`. Units: `metric`, `imperial`.
- Age must be an integer 18–120, height 80–250 cm, weight 20–400 kg, frequency an
  integer 2–6 days, and session length 30/45/60/75/90 minutes. Optional constraints
  are a string of at most 500 characters. Custom equipment is a nonempty list
  of short strings when `equipment=custom`; no diagnosis/medical inference is
  performed. Height/weight are normalized before upload.

Backend credentials (database password, secret/service-role keys, personal
access tokens) belong only in protected dashboard/deployment/CI secret storage.
Do not include them in dart-defines, `.env` assets, app bundles or logs. Public
publishable keys rely on RLS and the write restrictions above; hiding them is
not an authorization strategy. No AI API key is required for this phase.

## Local migration

Drift schema version **3** adds `local_onboarding_drafts`. The Phase 2 workout,
session, set and sync-outbox tables are unchanged. Local payloads and revisions
are keyed by authenticated user ID; local and server revisions are separate to
avoid confusing offline edits with server compare-and-swap revisions. Existing
unowned workouts remain on disk and are not silently claimed by whichever user
logs in. Account switching must never display another user's onboarding draft.

`test/core/database/onboarding_migration_test.dart` upgrades an independent,
populated SQLite schema-version-2 fixture and checks that session, exercise,
logged-set and pending-outbox values survive unchanged. It also checks new
draft defaults and repeat opening of the migrated file.

## Database security tests

`tests/onboarding_security.test.sql` is a pgTAP suite for a disposable Supabase
development/test database with the migration applied. It creates fixture users
inside a rollback-only transaction. Use the configured Supabase database test
runner, for example `supabase test db`, where the CLI/local stack is available.
Do not run security fixtures against production. This file being present does
not establish it has been executed against a hosted project.

For an empty disposable **PostgreSQL 17** container without Supabase/pgTAP:

1. Apply `tests/standalone/bootstrap.sql` as the test database administrator.
   It creates local-only stand-ins for `auth.users`, `auth.uid()` and request
   roles. It is explicitly incompatible with an existing hosted setup.
2. Apply the migration.
3. Run `tests/standalone/onboarding_security.sql` using `psql` with
   `ON_ERROR_STOP=1`.

The standalone suite tests SQL ownership, direct-write denial, malformed/minor
profiles, consent, constraints, revision conflicts, atomic completion, replay
and account separation. Passing it validates PostgreSQL authorization logic
with test auth claims; it does **not** validate actual Supabase Auth, email
delivery, PostgREST deployment, mobile callbacks or RLS in a configured hosted
project. Report those tests separately and only mark them passed when run.

## AI guidance setup and limits

The draft `ai-coach` function authenticates the user, checks the server-side
premium entitlement, limits requests to 20 per account per UTC day, and sends
only selected catalog IDs and typed goal/schedule fields to an optional
OpenAI-compatible provider. It excludes account email and free-text workout
notes. Configure `AI_PROVIDER_API_KEY`, `AI_MODEL` and an HTTPS `AI_API_URL` in
Supabase's protected function secret store; never in the app or chat. Set a real
provider spending cap separately in the provider account. No provider or model
has been configured, tested live, or deployed by this branch.

Missing, timed-out or invalid model output becomes explicitly labelled
rules-based guidance; it is never represented as AI. The function allows only
the checked-in curated catalog, not custom exercises. Workout-history summaries
return general rules until real validated history is supported. Suggestions do
not automatically change a plan. Safety and clinical boundaries still require
review and real-world acceptance testing.
