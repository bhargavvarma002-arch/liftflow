# Current implementation status

This is an in-progress review branch, not a complete MVP or release candidate.
Phase 2 commit `4b66146` remains in its history. The approved replacement PRD is
`docs/specs/LiftFlow_Complete_App_PRD_Google_Login.txt`.

| Feature | Status | Evidence and limits |
| --- | --- | --- |
| Existing foundation and Phase 2 persistence | implemented + verified | Populated schema-2 migration preserves original workouts; prior Windows golden checks pass. |
| Google-first and iOS Apple sign-in | implemented but integration unverified | Real Supabase OAuth adapter, callback guards and secure session storage; live providers/devices not configured. |
| Onboarding/profile | implemented + verified | Durable account drafts, unit conversion, validation, offline edits and conflict tests; live Supabase acceptance outstanding. |
| Free quick workouts | implemented + verified | Real exercise selection, SQLite set logging, undo and restart recovery tests. |
| Session management | implemented + verified | Pause/resume, notes, rest, reorder/add/skip, target set count, saved-set edits, finish and abandon are wired and tested locally. |
| Metric/pound workout input | implemented + verified | Pound increments persist canonical kilograms; active set, editor and summary formatting support pounds. History/progress currently label canonical kg explicitly. |
| Timed/distance exercise logging | not implemented | Storage fields exist; complete tracking-mode-specific controls and validation remain outstanding. |
| Exercise catalog/library | implemented + verified | 46 stable catalog IDs, search/filter, details and custom exercise persistence. Full approximately 120-entry curation, specific instructions and substitutions remain incomplete. |
| Manual routines | implemented + verified | Free creation, targets/rest/weight/order editing and new immutable versions; a widget test preserves completed history. Duplicate action creates a new root. |
| Concurrent edits of the same routine family | not implemented | Concurrent devices can allocate the same numeric version for separate UUIDs. Full branch/conflict handling for that case remains required. Ordinary document conflicts are implemented. |
| Personalized plan drafts | implemented + verified | Four-week rules generator with schedule/equipment/exclusion/DST tests; atomic premium save. Full regeneration UX and adaptive progression remain incomplete. |
| History/progress/basic records | implemented + verified | Actual saved sessions, filters, deletion/recalculation, saved-set edits, volume/per-exercise charts and accessible data lists. |
| Advanced progression/analytics/calendar | not implemented | Safe conservative next-load preview exists; the complete fatigue/deload/history engine, calendar and advanced analytics do not. |
| Workout/PR image cards | implemented + verified | Select metrics, optional branding, square/Story layouts; actual PNG tests verify 1080×1080 and 1080×1920 output. |
| Native image/data sharing and gallery | implemented but integration unverified | Real share_plus/Gal calls, JSON/CSV export and permission declaration; actual OS share/gallery acceptance still required. |
| Body-weight history | implemented + verified | Canonical kg, kg/lb input, daily upsert/edit, trends, tombstones and account-isolation tests. |
| Preferences | implemented + verified | Account-scoped rest/haptics/clock choices; new quick workouts use rest/haptics preferences. |
| Weekly local reminders | implemented but integration unverified | Real native adapter, permission checks, time-zone/DST logic and serialized account schedule changes. Hardware/reboot delivery not tested. Rest-end notifications remain incomplete. |
| Sync algorithm/native restore | implemented + verified | Real client RPC adapter; two-database tests for upload, restore, later edits, lost responses, CAS conflicts, stale choices, tombstones, active-workout protection, cursor rollback and isolation. |
| Hosted two-device synchronization | implemented but integration unverified | Requires reviewed migrations, actual Supabase project configuration and two-device acceptance. No hosted data was synced here. |
| Account deletion | implemented but integration unverified | Server verifies recent account identity and exact confirmation; mocked handler and local cleanup tests pass. Durable marker rejects late writes; other accounts/legacy data remain. Actual GoTrue/provider/device acceptance outstanding. |
| Verified premium access | implemented but integration unverified | RevenueCat adapter + products/restore/manage screen + server verification/webhook; state-machine and handler tests pass. No live purchase/restore/expiration verified. |
| Secure AI guidance/fallback | implemented but integration unverified | Real server endpoint, entitlement/rate limit, typed catalog validation, labelled rules fallback and privacy tests. No live AI provider call; full history-aware coaching not implemented. |
| FAQ and privacy help | implemented + verified | In-app guidance covers workouts, recovery, sync, subscriptions, export and deletion. Configured legal links open externally. |
| Support contact and consent analytics | not implemented | A support contact, consent-based metrics and instrumentation remain incomplete. |
| Store services and legal configuration | blocked externally | Owner must configure Supabase/Google/Apple, store/RevenueCat products, AI provider, final IDs and real legal/support URLs. See SETUP_CLOUD.md. |
| Release readiness | not implemented | Accessibility/device journeys, complete PRD acceptance, full security review, store signing and release preparation remain outstanding. |

Latest functional suite: **185 passing tests** on Linux, plus **16 mocked server
handler tests**. Flutter analysis passes. The preceding commit `5468498` passed
all four CI jobs, including Windows goldens and unsigned iOS compilation; exact-head results are linked from PR #2. Build results and current screenshots are
recorded in `phase-reports/complete_app_work_in_progress.md`.

No hosted deployment, store publication or PR merge has been performed.
