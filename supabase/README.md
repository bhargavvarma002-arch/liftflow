# Phase 3 Supabase setup

This directory prepares authentication and resumable fitness onboarding only.
It does not configure AI, purchases, entitlements, workout cloud sync, or a
production backend automatically. The existing Drift workout tables remain the
local source of truth and are not uploaded or assigned to an account here.

## Owner configuration

1. Open [Supabase Dashboard](https://supabase.com/dashboard), create an
   organization you control, then create a **`liftflow-dev`** project. Choose a
   region based on the launch audience and privacy commitments. Store the
   database password in your password manager; never paste it into chat.
2. In **Connect** or **Project Settings → API Keys**, obtain the project URL and
   **publishable key**. These are public client configuration. Do not use a
   secret/service-role key in Flutter. Set `SUPABASE_URL` and
   `SUPABASE_PUBLISHABLE_KEY` in the app's local development configuration.
3. In **Authentication → Sign In / Providers**, enable the email/password method
   used by the app. Retain email confirmation for real users. For development,
   create permitted test users/recipients and verify actual email delivery.
   Before public email authentication, configure a verified sender and custom
   SMTP under the Auth email settings; test confirmation and password recovery.
4. Configure **Authentication → URL Configuration** with the app's implemented
   callback URI, exactly matching its native intent filter/URL scheme and the
   public app configuration. Do not use wildcard production redirect allowlists
   or a localhost-only recovery URL for production. See the auth implementation
   and root development instructions for the actual callback configuration.
   Native Flutter automatic deep linking is disabled for these callbacks;
   Supabase's `app_links` handler processes PKCE/recovery before app routing.
5. Review `migrations/202610290001_phase3_auth_onboarding.sql`. Apply it to an
   empty development project using your authorized Supabase migration workflow
   (for example `supabase db push` after explicitly linking the correct dev
   project), or run the reviewed SQL in the development dashboard SQL Editor.
   Never run the standalone test bootstrap in a real Supabase project. Record
   migration history consistently; do not repeatedly execute this initial SQL
   as an ad-hoc "repair" of an existing deployment.
6. Test sign-up, confirmation, sign-in, password recovery, app restart and
   logout. Complete onboarding with two separate test accounts and verify that
   neither can read the other's profile or draft. Only a finalized server
   profile constitutes cloud completion.

Keep development and production as separate Supabase projects/configuration.
Create the production project only when needed and review actual plan quotas,
backups, pricing, email limits, region and recovery procedures before launch.
Apple or Google sign-in needs provider-specific owner setup and native testing;
only expose a provider when its application integration is implemented and
configured. Email sign-in does not prove Apple sign-in readiness.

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
