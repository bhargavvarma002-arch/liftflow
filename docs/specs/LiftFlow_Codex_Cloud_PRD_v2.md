# LiftFlow — Codex Cloud Product Requirements Document (MVP)

**Version:** 2.0 · **Date:** 28 October 2026 · **Status:** Implementation specification

**Product:** LiftFlow — iOS-first and Android-compatible AI strength-training app built with Flutter.
**Design authority:** Designs and screenshots already supplied to Codex, plus the original `02_LiftFlow_UI_UX_References.md` if present. **Do not request another redesign** or make a separate, competing design system.

> **CRITICAL REPOSITORY CHECK:** The owner reports approved Phase 1 and Phase 2 locally (Phase 2 commit `4b66146`: Drift/SQLite, transactional logging, recovery, sync outbox). At the time this document was prepared, the connected GitHub `main` history visible to the assistant showed Phase 1 commit `8b91bb1` but NOT `4b66146`. **Codex must inspect the actual checked-out branch and git history before implementation. If Phase 2 is missing, STOP and ask the owner to push/import it; do not recreate or silently overwrite Phase 2.** This PRD is the product target, not proof that features are already implemented.

## 0. Codex Cloud implementation mandate

1. **Use the existing Flutter repo.** Inspect source, tests, app routes, dependency setup, reports and current Git HEAD before changing code. Never scaffold a replacement Flutter project.
2. **The supplied UI is approved.** Read all available design materials and reproduce the visual language: graphite backgrounds, lime primary actions, large legible numbers, rounded cards, restrained purple, and Today / Progress / You navigation. Implement missing screens consistently. Screenshots are design references, not static images to display as screens.
3. **Do the work in bounded, reviewable increments** on feature branches and PRs. You are authorized to implement the requirements in this PRD, but do not begin a dependent phase until prerequisites and tests are checked; raise blockers with precise owner steps. Do not merge or deploy without approval.
4. **Cloud-first workflow:** no requirement for the owner to install tools on their Windows laptop for cloud development. Use Codex's actual cloud toolchain; run formatting, analysis, tests and available builds. iOS compilation requires macOS/Xcode; Android emulator validation may be unavailable in cloud. State exactly what was and was not tested. Never claim a device test from a web preview.
5. **No invented integrations or prices.** Supabase, AI provider and RevenueCat require real configurations and owner-authorized accounts. Prepare integrations with clear `NEEDS_OWNER_CONFIGURATION` steps where credentials are unavailable. Do not commit secrets or fake purchases/entitlement in production.
6. **Treat PRD as functional truth and provided designs as visual truth.** If a mock design shows fake metrics, fake trainer sync, inaccessible controls or misleading claims, keep its style but correct the behavior.
7. **Protect existing data and code.** Preserve migrations and approved Phase 1/2 functionality. New DB migrations must be non-destructive, versioned and covered by tests.
8. **User experience priority:** Fast one-tap workout logging is the flagship interaction; AI generates the initial plan; verified purchase unlocks exactly that saved plan.

---

## 1. Product thesis and scope

**Positioning:** “Lift smarter. Log faster. Progress consistently.” LiftFlow is a premium, low-friction strength-training companion. The core value is a workout logger that is faster than spreadsheets or feature-heavy apps, supported by a personalized training plan and sensible session-to-session progression advice.

**Non-negotiable MVP pillars:**

1. **AI-generated training plan.** The user signs in, completes fitness onboarding, and receives a plan generated for their goals, schedule, experience, equipment and constraints.
2. **Paywall after plan generation, before plan reveal.** Generate and save the user's *real* plan, show its actual schedule visually blurred, then ask the user to subscribe to unlock the full details. Paying reveals that exact saved plan, not a newly generated one.
3. **Fast workout logging and progressive overload.** Suggested weight/reps are pre-filled, the normal case takes **one tap to log a set**, adjustments are quick, and recommendations adapt to actual performance.

**Secondary MVP elements:** past workouts, simple analytics, editable plans, exercise substitution, rest timer, account/profile, subscription restoration and an optional shareable personal-record card.

**Out of scope in v1:** Apple Watch logging, trainer-client synchronization, social feed, photo-based body-fat estimation, medical advice, community challenges, live AI chat, nutrition tracking, arbitrarily complex periodization, and external wearables. The seven reference screenshots contain some of these; treat them as *visual inspiration or future-state placeholders*, not authorization to ship incomplete features.

### 1.1 Audience and jobs to be done

- **Primary audience:** beginner-to-intermediate recreational lifters who train 2–6 days/week and value quick logging plus a credible next-session target.
- **Job 1:** “Tell me what to train today without spending time planning.”
- **Job 2:** “Let me log a set in one tap, even if the network is poor.”
- **Job 3:** “Show my previous performance and give a realistic target for the next session.”
- **Job 4:** “Show evidence of progress over time.”

### 1.2 Success measures (instrument, do not fabricate results)

| Metric | Definition | Initial product target (hypothesis, not forecast) |
|---|---|---|
| Onboarding completion | `onboarding_completed` / `onboarding_started` | >= 65% |
| Plan generation success | Valid persisted plan / requests | >= 98% excluding unavailable provider |
| Paywall conversion | First purchase / unique valid paywall views | Measure baseline, no promised rate |
| Time to log unedited set | From rendered active-set view to persisted set | <= 2 seconds median local action |
| Log reliability | Completed set present after kill/relaunch | 100% in durability tests |
| Workout completion | Completed sessions / started sessions | Measure baseline |
| Week-2 retained lifters | Users logging workouts in week 2 / activated users | Measure baseline |

---

## 2. End-to-end customer journey

### First install, new user

```text
Splash / Welcome
  -> Sign up / Sign in (Apple; Google/email if configured)
  -> Fitness onboarding (required questions + skip-able optional questions)
  -> Review answers
  -> Generate actual personalized training plan (loading, retry, no fake progress percentages)
  -> Save validated plan with status LOCKED_PENDING_ENTITLEMENT
  -> Show actual plan as an intentionally blurred preview
  -> Subscription bottom sheet (real price, billing interval, trial terms if any, restore, terms, privacy)
  -> User subscribes -> store confirms purchase -> entitlement verified
  -> Unlock the SAME stored plan -> Plan overview -> Today home screen
```

**Non-purchase behavior:** User may close the paywall. Preserve onboarding and the locked plan. On reopening, show the real blurred plan preview and allow purchase, restore, sign out, view subscription/legal information or delete the account. Do not silently grant full access. If the business later offers a free tier, define it as a separate feature and entitlement; it is not part of this MVP.

**Already entitled:** Existing paid user signs in -> restore/refresh entitlement -> retrieve saved plan or onboarding if none -> open Today. Never charge again to reveal an already unlocked plan.

**Payment canceled/pending/offline:** Remain locked with non-alarming status and Retry / Restore; never treat a client-side success event alone as authoritative entitlement.

### Regular day

```text
Launch -> Today -> Start Today's Workout -> Active Workout
       -> Suggested weight + target reps (editable)
       -> Tap LOG SET -> set saved locally immediately -> rest timer starts
       -> Repeat / skip exercise / substitute / add set
       -> Finish session (explicit confirmation)
       -> Workout summary (real measured metrics)
       -> Calculate & store next-session suggestions -> return Today
```

### Returning to an interrupted session

Launch -> Resume Workout -> restore last exercise, set state, session time, edit fields and rest timer -> continue. No duplicate workout or lost sets.

---

## 3. Fitness onboarding — inputs and rules

**Required questions** (one primary question per screen; progress indicator, Back navigation, saved draft):

| Field | UI and example values | Rule |
|---|---|---|
| Primary goal | Build muscle / Get stronger / General fitness / Improve muscular endurance | Single selection; goal affects exercise selection, rep ranges and rest |
| Experience | Beginner / Intermediate / Advanced | Self-reported; no unsupported skill diagnosis |
| Age | Years | Require adult eligibility at launch per launch market policy; validate sensible range |
| Height | cm or ft/in | Normalize to cm; allow units setting |
| Current weight | kg or lb | Normalize to kg; positive numeric validation |
| Training location/equipment | Full gym / Home dumbbells / Bodyweight / Custom | Build from equipment availability, not brand labels |
| Training days | 2 / 3 / 4 / 5 / 6 days per week | Choose actual weekdays optionally; rest distribution |
| Session duration | 30 / 45 / 60 / 75 / 90 minutes | Fit volume and exercise count to time budget |

**Optional, clearly skippable:** exercise preferences and disliked movements, training history, injured/painful movement areas or mobility constraints (only to avoid movements; **do not diagnose/treat**), desired focus areas, preferred weight units, goal note and approximate currently used weights. Do not require sex, body-fat percentage or medical history for standard plan generation. Avoid collecting unnecessary sensitive health information.

**Validation:** preserve progress when going back; accept metric/imperial; do not lose data when keyboard dismisses. On completion display editable review, explicit consent to applicable terms/privacy and a Generate My Plan CTA.

---

## 4. AI plan generation (server-side)

### 4.1 Behavior

Generate a **4-week initial training block** with a repeatable weekly schedule. This is a practical first version, not a claim of medically optimized training. The output must include:

- Plan ID/version, human-readable plan name, primary goal, 4-week block dates (when activated), days/week, training split and assumptions.
- For each training day: day label, targeted muscles, estimated session duration and ordered exercises.
- For each exercise: catalog ID/name, required equipment, number of working sets, target rep range, default rest seconds, cue(s), substitution IDs and optional starting weight if supported by user's logs/input.
- For each session: warm-up guidance and basic recovery/rest-day guidance.
- **Starting load:** if there is no reliable prior lift history or user-reported load, show “Choose a comfortable starting weight” with empty/selectable input. Never invent precise kg from body weight, height or age.
- The user can edit days/exercises/sets and replace movements after unlock; changes should not silently regenerate the entire plan.

### 4.2 Generation pipeline

1. Save onboarding draft to authenticated user account.
2. API endpoint or Supabase Edge Function accepts validated profile ID and an idempotency key; never trust arbitrary user-supplied premium status.
3. Backend constructs an instruction + approved exercise catalog, sends request to an LLM API; **API key server-side only**.
4. Require structured JSON output with a fixed schema; validate types, exercise IDs, duplicate exercise/day issues, available equipment, reasonable weekly workload, time budget and target ranges.
5. If output fails validation, retry once with explicit errors; then use deterministic template-based fallback that respects onboarding constraints. Clearly record `source = ai` or `source = fallback` internally; do not misrepresent a template as a custom AI insight.
6. Persist `plan`, `plan_days`, `plan_exercises`, locked status and summary in database before serving the teaser.
7. Return **teaser metadata only** to unpaid clients; do not return locked exercise detail in API/GraphQL responses and rely solely on CSS blur. Render a genuine blurred preview from a protected server-generated raster, or use a server-redacted plan view that preserves the actual layout without delivering recoverable exercise text. The unblurred full data is available only when the entitlement is verified.

**Timeout and failure:** 20–30 second request timeout with clear wait/retry state; background retry not assumed. Avoid spinning forever. Prevent duplicate plans by idempotency key. Store only one current plan per user unless a later explicit version is created.

### 4.3 Example schema (illustrative, not a real prescription)

```json
{
  "plan_name": "Four-Day Strength Foundation",
  "goal": "strength",
  "weeks": 4,
  "sessions_per_week": 4,
  "days": [
    {
      "weekday": "monday",
      "name": "Upper A",
      "duration_minutes": 60,
      "exercises": [
        {
          "exercise_id": "barbell_bench_press",
          "working_sets": 3,
          "rep_min": 6,
          "rep_max": 8,
          "rest_seconds": 120,
          "target_weight_kg": null,
          "substitution_ids": ["dumbbell_bench_press"]
        }
      ]
    }
  ]
}
```

---

## 5. Paywall, billing and entitlements — mandatory

**Trigger:** Immediately after plan persistence, before returning any unlocked plan details.

**On-screen structure:** Actual generated plan screenshot behind a soft Gaussian/frosted blur + dark overlay; visible plan name, goal and days/week; **bottom-sheet subscription offer** in front. Plan structure should be recognizable, but detailed exercise text must not be accessible or readable before purchase.

**CTA:** `Unlock My Plan` (or `Start Free Trial` only if an actual configured trial exists). Do **not** fabricate price, discounts, urgency, user testimonials or trial availability. Prices/terms are read from the storefront configuration. Show monthly/yearly options only when actually configured.

**Payment rails:** For iOS digital fitness-app subscriptions, implement Apple's In-App Purchase via StoreKit (RevenueCat Flutter SDK is an optional abstraction for products, purchases, restores and entitlement checks); Android uses Google Play Billing if shipping Android. Follow current store rules for purchase presentation and account management. Use sandbox purchase testing until production subscriptions are configured.

**Entitlement model:**

- App owns a durable `premium` entitlement state sourced from verified store/RevenueCat state and server-side webhook or provider verification; **never** unlock solely from a local boolean.
- Backend returns full plan details only to entitled authenticated requests. RLS and endpoint authorization must enforce ownership + entitlement.
- `purchase -> verify -> unlocked`, `cancel -> no immediate loss until entitlement expiration`, `restore -> verify -> unlocked`, `refund/expire -> lock premium features consistent with product policy`, `pending -> locked until confirmation`.
- Include `Restore Purchases`, `Terms of Use`, `Privacy Policy`, auto-renewal/trial disclosures, subscription management path and account deletion.
- Purchases must survive app reinstall and device switch for the same account when entitlement is valid.

**Important design/security nuance:** Do not send the full plan JSON to an unpaid device and merely put a `BackdropFilter` blur on top; an attacker could inspect cached data or responses. Preview must be genuinely redacted or server-rendered.

---

## 6. Workout logging — priority #1 post-paywall

### 6.1 Today/home

- Above-the-fold Today card shows workout name, week/day, exercise count, planned working-set count, expected duration, short exercise preview and a prominent **Start Workout** button.
- Start workout begins the current session immediately. If there's an unfinished session, the CTA becomes **Resume Workout**.
- Plan details and an alternate **Start Empty Workout** flow available via secondary action (not competing with primary CTA).
- Bottom tabs: **Today**, **Progress**, **You**. History can be reached prominently from Today and/or Progress; never hide it in nested settings.

### 6.2 Active workout (critical interaction)

**Above the fold:** current exercise, set `n / total`, last comparable performance, suggested target and why, editable large weight field, editable large reps field, prominent **Log Set** CTA. Make weight/reps tappable inline; no multi-screen modal for common edits.

| Scenario | Target gesture budget | Outcome |
|---|---|---|
| Suggested weight and reps accepted | **1 tap** Log Set | Persist completed set; mark done; start rest timer |
| Edit weight only | **2 taps when practical**: tap field, choose quick value; then Log Set (3 if keyboard confirmation required) | Save exact actual load |
| Edit weight and reps | **About 3 taps in quick-adjust flow** | Save actual load/reps; no duplicate save |
| RPE not entered | 0 extra mandatory taps | RPE optional and can be added later |

**Controls:** quick +/- plates/weight increments (equipment-aware) with accessible numeric entry; reps +/- 1; default from last confirmed actual or next target. Show previous-session comparison inline. “Log Set” remains anchored above safe area and reachable by thumb. Prevent accidental double logging. After log, preserve ability to undo/edit recent set. Rest timer auto-starts but is skippable/adjustable. Support warm-up sets (excluded from working-set-based progression), skip exercise, substitute, add/remove working sets, partial completed session, and pause/resume.

**Durability:** Each `Log Set` commits to device storage before UI confirms. Queued, idempotent background sync uploads to backend after connection recovers; unique stable client IDs prevent duplicates. Workout completion can happen offline if the user previously loaded an unlocked plan and entitlement policy permits; never rely on network for each set. Last saved workout resumes correctly after app restart.

### 6.3 Session summary

Show truthful session duration, total working sets, exercises, training volume (`sum(weight × reps)` **for external-load exercises only**, label definition), and PRs based on explicit comparison rules. Display meaningful next-session suggestions with rationale. Avoid invalid “top 5%”, “neural drive”, “efficiency index”, “strain 98.4” or body-impact estimates without a rigorously defined instrumented model. `Share PR` exports a branded 9:16 or 1:1 card **only if a genuine PR exists**; otherwise hide or show a basic session share card.

---

## 7. Progressive overload engine — deterministic v1

**Principle:** Use double progression, gradual changes, and effort/recovery signals. For example, an exercise programmed for 3 × 8–12 reps keeps the same load while the user increases reps; when all working sets reach the top of the range with acceptable technique and effort, a small available increment may be suggested next time.

### Rules (configuration values, not immutable medical recommendations)

1. Use most recent comparable completed working sets for the same exercise, equipment variation and rep range. Do not compare warm-up sets to working sets.
2. If all prescribed working sets reach the rep ceiling and most recent RPE is `<= 8` (or optional difficulty = easy/moderate), suggest the **smallest practical available weight increase**; if RPE is missing, require an additional confirming session or use a conservative hold/reps target instead of automatically increasing.
3. If reps are below ceiling, retain current load and propose +1 rep where realistic until range is completed.
4. If repeated missed minimum reps or reported very hard effort/RPE `>= 9`, hold or suggest a small reduction and offer rep-first progression.
5. If the jump is too large (e.g., 5 kg to 7.5 kg dumbbell = 50%), **do not force it**. Suggest 5 kg for more controlled reps, smaller available dumbbell increments, or an alternate variation; user can override.
6. Never increase weights mechanically on every calendar day. Suggestions apply to the **next comparable occurrence** of that exercise.
7. After user overrides target or weight, the recorded actual value is authoritative for future logic; preserve suggestion versus actual for analytics.
8. Show understandable rationale: “Last time: 3 × 12 at 5 kg. Keep 5 kg and add a controlled rep, or move up only if the next available increment feels manageable.”
9. For bodyweight moves and machines with unstandardized load stacks, use their own progression strategies; no cross-equipment kilogram math.
10. No punishment copy; include `This felt too hard` and `Keep same target` feedback actions.

**Computation:** Deterministic Dart domain service with unit-tested inputs; store versioned `progression_recommendations` after session completion and show them on Today / next active exercise. Optional LLM later may rewrite explanation text but must not override numerical safety bounds or invent performance data.

**RPE:** Optional per working set, typically 1–10 (8 = roughly two reps in reserve); include “Skip” option. Do not force RPE when targeting one-tap logging. Session-level perceived difficulty is an acceptable fallback.

---

## 8. History, analytics, plan editing and profile

### History

- Chronological sessions: date, plan/day name, duration, number of completed working sets, key exercises. Tap for per-exercise set/rep/load detail.
- Filter by exercise or date when practical; editing a historical set recalculates relevant metrics and recommendations.
- Empty state includes Start Workout CTA.

### Progress

- Exercise selector; plot weight/reps over time and show personal-best working-set load or estimated 1RM **only if explicitly labeled and supported by comparable valid reps**. No invented values.
- Actual weekly workouts versus planned; simple total volume trend; streak optional with clear definition.
- Personal goals can be user-entered targets, not mandatory precision promises. Units and dates correct.

### Plan management

- View plan days and exercises. Change weekday, reorder exercises, swap catalog-backed exercise, edit sets, target reps/rest and regenerate a single day (server-side with user confirmation) if desired.
- Preserve completed sessions as historical snapshots when plan changes. Version the plan instead of rewriting past performance.

### You / Settings

- Show profile information from onboarding, current plan, preferences (kg/lb, notifications, rest timer), billing state, restore purchases, manage subscription, privacy/terms, export account data (optional in v1), help and **delete account**.
- No “trainer sync” toggle or connected coach status unless that feature actually exists.

---

## 9. Screen inventory and routing

| ID | Screen | User interaction / acceptance |
|---|---|---|
| S01 | Welcome | Get started, sign in |
| S02 | Authentication | Secure Apple sign-in; fallback provider per implementation |
| S03–S10 | Onboarding steps | Collect/validate required data; back, resume |
| S11 | Review profile | Edit prior answers; generate CTA |
| S12 | Generating plan | Honest pending/retry state; no fake progress |
| S13 | Blurred real plan + paywall | Locked preview; store prices, restore, terms |
| S14 | Payment result | Verified entitlement -> exact plan unlocked; pending/error states |
| S15 | Plan overview | Full days/exercises, start first workout, edit |
| S16 | Today | Start/resume, upcoming workout, history entry |
| S17 | Active workout | Actual working tracker, set logging, rest timer |
| S18 | Exercise picker / substitution | Search/filter equipment, replace exercise |
| S19 | Finish/summary | Accurate stats, suggestions, optional PR share |
| S20 | History | List / detail completed sessions |
| S21 | Progress analytics | Real trends, exercise selector, goal metrics |
| S22 | Share card | Export genuine PR artwork 9:16 / 1:1 |
| S23 | You/Profile | Edit profile, plan, timer and units |
| S24 | Billing & legal | Restore, subscription management, delete account |

**Navigation rules:** Auth + onboarding + paywall form a gated flow. Post-entitlement root contains Today / Progress / You. Workout screens overlay root with safe exit confirmation. Deep links and back navigation must not reveal premium routes while locked.

---

## 10. Recommended technical architecture (agent-friendly)

**Keep existing Flutter. Do not migrate to React Native.**

| Layer | Recommended choice | Why / implementation rule |
|---|---|---|
| App | Flutter (stable) + Dart | Existing repository; one source for iOS + Android |
| Design | Theme extensions / reusable widgets | Central tokens; no per-screen styling drift |
| State | Riverpod | Single authoritative reactive state |
| Routing | go_router | Auth/entitlement guards |
| Backend | Supabase Auth, Postgres, Edge Functions, Storage | Faster MVP, managed auth, secure server endpoints |
| Local workout store | Drift / SQLite | Offline durable, queued sync; avoid ad-hoc SharedPreferences for sets |
| AI | LLM API called ONLY from server function | JSON schema, catalog validation, secret never in Flutter |
| Store billing | RevenueCat Flutter (or equivalent native StoreKit/Play billing) | Real products, restore, entitlement verification |
| Analytics | Lightweight privacy-respecting event stream | Funnel and UX tracking; no unnecessary health PII |
| Tests | flutter_test, integration_test, database RLS tests | Agent must prove correctness, not just screenshot parity |

**Build caveat:** Third-party services (Supabase, billing, AI API, app store) require the product owner's real project keys/accounts. Codex must implement adapters, env templates and guided setup; it must **not** fabricate credentials, pretend payment is live or embed secret keys in the app. On Windows, test Flutter on Android and use Apple-compatible CI/macOS tooling for actual iOS builds and StoreKit/TestFlight verification.

### 10.1 Suggested repository structure

```text
lib/
  app/                       # router, app shell, theme, DI
  core/                      # failures, units, date helpers, auth guards
  features/
    auth/                    # models, pages, repository
    onboarding/              # wizard, validation, draft storage
    plan_generation/         # remote generation, status, preview, plan repository
    subscription/            # storefront products, purchase/restore, entitlement
    today/                   # dashboard
    workout/                 # session state, logger, rest timer, persistence
    progression/             # pure Dart double-progression rules + tests
    plan_editor/             # catalog, swap, exercise editor
    history/                 # completed sessions
    analytics/               # graphs and PR logic
    profile/                 # settings and account
    sharing/                 # PR card renderer/export
  shared/                    # widgets, design tokens, reusable components
supabase/
  migrations/                # SQL schema + RLS
  functions/
    generate-plan/           # authenticated AI orchestration
    get-plan-preview/        # redacted/blurred teaser
    verify-entitlement/      # provider validation
    billing-webhook/         # idempotent provider event processing
assets/
  screenshots/               # copied refs from this pack for comparison
  icons/
test/                             # domain rules, onboarding and widgets
integration_test/                 # end-to-end critical paths
```

### 10.2 Initial data model (minimum)

| Entity | Fields / invariants |
|---|---|
| `profiles` | user_id FK/auth owner, display_name, age, height_cm, weight_kg, goal, experience, units, available_equipment, session_minutes, training_days, created_at |
| `plans` | id, user_id, name, source, version, weeks, locked_status, generated_at, activated_at, idempotency_key |
| `plan_days` | id, plan_id, weekday/order, title, estimated_duration |
| `plan_exercises` | id, day_id, exercise_catalog_id, order, sets, rep_min/max, rest_seconds, substitution IDs |
| `exercise_catalog` | stable ID, name, muscle group, equipment, variation, instructional notes, available increments if applicable |
| `workout_sessions` | id/UUID, user_id, plan_version_id nullable, start/end, status, timezone, sync metadata |
| `logged_sets` | id/UUID, session_id, exercise_id, order, set_type, weight_kg nullable, reps, rpe nullable, actual_completed_at, client_updated_at |
| `progression_recommendations` | id, user_id, exercise_id, prior_reference, target_weight/reps, rationale_code, rule_version, created_at |
| `entitlements` | user_id, provider, product_id, active_until/status, verified_at, last_webhook_id |
| `onboarding_drafts` | user_id, step, payload, updated_at |

**Database controls:** Supabase Row-Level Security on every user table; subscriptions must be verified server-side; `plans` must not expose locked detail through unrestricted joins or Storage URLs. `logged_sets` use stable IDs and write idempotency; sync merges cannot overwrite newer user edits blindly. Delete-account workflow removes or anonymizes personal records according to published retention policy.

### 10.3 Essential API contracts

```text
POST /generate-plan          { profile_id, idempotency_key } -> { plan_id, summary, status: "locked" }
GET  /plan-preview/:id       -> { preview_image_or_redacted_layout, summary }
GET  /plans/:id              -> full plan only if authenticated + entitled
POST /billing/verify         -> verified entitlement state (no trusting client boolean)
POST /workouts/sync          -> idempotent batch of sessions and sets
GET  /history                -> user's sessions only
POST /plan/:id/changes       -> validated, versioned modifications (entitlement required)
```

Actual Supabase Edge Function transport may differ, but authorization and responses must preserve these semantics.

---

## 11. Functional / nonfunctional acceptance criteria

### Required functional tests

- New user finishes required onboarding -> valid actual plan stored -> **preview is based on that plan** and remains locked.
- Attempts to call full-plan API while unsubscribed return unauthorized/forbidden or correctly redacted output; no locked exercises accessible through app cache, backup or unauthenticated file URL.
- Sandbox purchase verifies entitlement -> same plan ID unlocks, with exercises, schedules, sets, reps.
- Cancelled/pending purchase does not unlock; restore works on a second device/account match.
- User starts workout and logs a prefilled set with one tap; repeated quick taps yield only one set.
- Override weight/reps -> actual values saved -> future target reflects actual history, not default.
- Force-close/offline/reopen -> session and logged sets remain intact; later sync has no duplicates.
- 5 kg × 12 dumbbell example does **not** automatically impose a 7.5 kg jump without appropriate evidence.
- Summary and chart values recomputed from real sets; no placeholder “98.4 efficiency” or fake verified records in production.
- Changing the plan never changes previously completed workout history.
- Delete account, restore purchases, unit changes, sign out/in and error recovery are functional.

### Quality criteria

- Standard content accessible at 320–430 logical px widths, Safe Area respected, keyboard does not cover primary CTA; tap targets >= 44×44 logical px where possible.
- Dynamic text scaling and VoiceOver/TalkBack labels on critical controls; animations respect reduced-motion preference.
- Loading/empty/error/offline states for all network actions. No repeated AI generation on every screen rebuild.
- Secure secret handling, RLS tests, crash-free resume; no development credentials in source.
- Avoid medical claims, absolute progression promises or invented achievement metrics. User can always reduce weight, skip a set or end session.

### Analytics events (names only; no private free text)

`signup_completed`, `onboarding_started`, `onboarding_completed`, `plan_generation_started`, `plan_generation_succeeded`, `plan_generation_failed`, `paywall_viewed`, `purchase_started`, `purchase_verified`, `purchase_failed`, `purchase_restored`, `plan_unlocked`, `workout_started`, `set_logged`, `weight_overridden`, `session_completed`, `suggestion_accepted`, `suggestion_overridden`, `history_viewed`, `retention_day_7`.

---

## 12. Execution roadmap aligned with approved LiftFlow phases

**Do not renumber the user's already completed phases.** Treat the following as the execution sequence, adapting only when repository evidence requires it.

| Phase | Deliverable | Acceptance gate |
|---|---|---|
| 0. Baseline audit | Verify branch includes approved Phase 1 and Phase 2, designs and specifications | Correct commit present; tests and missing integrations documented |
| 1. Foundation (previously approved) | Riverpod, go_router, design tokens, Welcome | Preserve and regression-test; no rebuild |
| 2. Offline data (previously approved) | Drift/SQLite, migrations, logging, recovery and outbox | Preserve, test durability and compatibility |
| 3. Authentication & onboarding | Supabase Auth, profile and resumable fitness wizard | Real sign-in and profile persistence tested; safe loading/errors |
| 4. Catalog & validator | Curated exercise IDs, substitution mapping, deterministic fallback | Schema, time budget and equipment tests pass |
| 5. AI plan & protected preview | Server-only AI generation, 4-week plan persisted, real blurred preview | Unpaid client cannot retrieve full plan; repeat requests don't create duplicates |
| 6. Purchases & entitlement | RevenueCat + App Store/Play Billing integration and server verification | Real sandbox purchases, restore and pending/cancelled cases tested before live claim |
| 7. Today & workout tracker | Production UI connected to existing Drift; edit/log/rest/finish/recover | One-tap set logging and crash/restart/offline tests |
| 8. Progression engine | Evidence-based next-session targets with editable values | RPE and equipment increment boundary tests |
| 9. Progress & history | Charts and records computed from saved workouts | All shown figures reconcile with stored sets |
| 10. Plan editing | Exercise swaps, schedule and set edits with immutable history | Old completed sessions unaffected |
| 11. Profile, settings, sharing | Units, billing, deletion, support, genuine PR share cards | Full working settings, no fake trainer/verification claims |
| 12. Launch readiness | Accessibility, privacy, security/RLS, CI and store preparation | Platform-specific real-device/StoreKit/Play tests recorded |

## 13. Design inventory and functional integration

The user has already supplied the visual designs to Codex. Build or maintain these seven core screens: **Welcome, Today, Active Workout, Workout Summary, Progress & Metrics, Personal Record Share, Profile**. They are not the whole application. Also build **sign in/sign up, onboarding wizard and review, AI generation state, generated locked-plan preview with blur, subscription bottom sheet, plan overview/day details, plan editor, history, loading/empty/error states, purchase restore and account management**.

**Paywall fidelity (explicit owner requirement):** render the **real generated plan's day/exercise-row geometry** as a clearly discernible *blurred background*, not an empty page or generic skeleton away from the plan. A dark translucent foreground sheet presents subscription choices and `Unlock My Plan`. Server provides only a redacted representation to unpaid clients, so they cannot remove CSS/Flutter blur to reveal protected details. On backend-verified payment, the same `plan_id` becomes available in full and the blur is removed; never regenerate it just because a purchase completed. Show truthful unlocked summary cues such as goal and training-day count. Handle close/restore/pending/cancelled without deleting the plan.

**Workout interaction (explicit owner requirement):** previous lift shown, next weight/reps prefilled, `Log Set` visible without scrolling; one-tap log when unchanged, rapid adjustments when changing load/reps, always editable downward. Rest timer starts after local commit. Next session recommends manageable increments, or more reps at the old load if dumbbell jumps are too large. Do not force 5 kg -> 7.5 kg because 12 reps were completed once.

## 14. Release and security decisions

- Launch initially for adults, English, with US/UK-ready locale and kg/lb conversion; no medical prescriptions.
- AI generation is server-only and returns strictly validated, catalog-backed structured output. LLM is not the authority for load increments; versioned deterministic progression rules are.
- Full locked plans remain server-only until authorization; never ship private plans or server-role keys in Flutter bundles, screenshots, analytics, or public storage.
- Subscription prices, trial conditions and product IDs come from the real platform billing configuration, never hardcoded mock values in production.
- Default paid scope is plan access and premium workouts. Do not assume a permanent free tier unless the owner explicitly approves it. Retain read-only access to lawful user data and account deletion paths on expiry.
- Offline logging uses Drift as the local transactional source of truth, sync reconciles revisions and stable operation IDs, and nothing silently deletes local workouts on sign-out or network errors.
- Avoid unsupported success language such as efficiency scores, 5-week streaks, neural strain or verified achievements without data/logic.

## 15. Required completion reports and stop conditions

After each implemented increment, provide: current branch and base commit; modified file list; commands and exact pass/fail counts; generated screenshots or screen captures **only when actually produced**; manual test steps; known limitations; configured versus missing external integrations; and link to PR. If the cloud environment cannot compile iOS or run an Android emulator, mark those validations **not run** and provide alternatives (CI build artifacts / real-device testing steps). Stop and ask for required account configuration rather than impersonating real login, AI generation or payment.

**Overall definition of done:** a user signs in, completes onboarding, generates a valid real plan, sees its *actual* schedule blurred with a subscription sheet, pays in supported sandbox/live billing, unlocks the **same plan**, starts a workout, logs sets offline in one tap, receives conservative next-session suggestions, and sees real history, progress and profile management—all implemented in Flutter using the approved designs, with tested security and honest platform validation.
