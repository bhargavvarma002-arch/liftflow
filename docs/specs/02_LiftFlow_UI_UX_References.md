# LIFTFLOW — UI/UX DESIGN SYSTEM & SCREEN REFERENCES

**Version:** 1.0 | **Date:** 21 October 2026  
**Companion:** `01_LiftFlow_MVP_PRD.md` — the authoritative source for features, data and behavior  
**Original reference images:** `assets/01_welcome.png` … `assets/07_profile.png` (provided Google Stitch designs)  
**Usage:** Put this file **beside** the `assets/` folder in Antigravity's workspace. Markdown preview will display the screenshots; the coding agent must inspect the PNGs directly.

> **Antigravity instruction:** Reproduce the visual *identity* of these references, not broken gestures or decorative mock data. Implement the additional screens specified below in the **same design language**. If this UI guide conflicts with the PRD about features, billing, security or analytics accuracy, the PRD wins. Stay on Flutter.

---

## 1. Visual north star

**Brand:** LIFTFLOW  
**One-line promise:** `LIFT SMARTER. LOG FASTER. PROGRESS CONSISTENTLY.`  
**Mood:** premium, intense, confident, modern, data-driven; high-end strength coach without visual clutter.  
**Personality:** serious gym utility, not a social-media fitness feed or a playful gamified kids' product.  
**Inspiration:** user-provided Stitch screenshots, dark athletic dashboards, strong typography, electric-lime performance cues.

### Do

- Preserve near-black/graphite surfaces and sharp electric-lime calls to action.
- Use bold headlines with consistent type hierarchy; reserve uppercase micro-labels for metrics, tags and section eyebrows.
- Keep cards rounded and substantial; generous padding, visible separation and enough breathing room.
- Use purple sparingly for achievements/optional accents and soft colored indicator dots sparingly.
- Put the primary action within thumb reach, above the iOS home indicator / Android gesture area.
- Show real past data or credible, clearly labeled empty states.
- Differentiate **target** from **actual completed performance**.

### Avoid

- White/light themes or pastel-heavy backgrounds.
- Neon glows on every element, cramped chips, tiny gray body text, artificial performance jargon, or dense text inside a logging flow.
- More than one electric-lime primary CTA per screen; gradient overload; fake badges like `PRIVATE ACCESS`, `V8.2 ENGINE`, `VERIFIED PR` unless the badge genuinely means something.
- Representing raw active-workout calculations as clinical accuracy.

### Suggested foundational tokens

These are **design starting values**, not measured color samples from Stitch. Extract exact colors from the included images when implementing if a close match is preferable.

```yaml
brand:
  background: "#0D0E11"
  canvas: "#121317"
  surface: "#1B1C21"
  surfaceRaised: "#25262C"
  neonLime: "#C8FF00"
  neonLimePressed: "#A9DA00"
  textPrimary: "#F5F6F7"
  textSecondary: "#AAADB5"
  textMuted: "#747780"
  divider: "#303139"
  accentPurple: "#B97DFF"
  positive: "#A6DC37"
  warning: "#FFB35C"
  danger: "#FF6B70"
spacing: [4, 8, 12, 16, 20, 24, 32]
radius:
  chip: 999
  input: 14
  card: 22
  heroCard: 28
  bottomSheet: 28
typography:
  family: "Inter or similarly legible licensed/system sans"
  hero: "28–34 sp / 700–800"
  screenTitle: "22–28 sp / 700–800"
  sectionTitle: "16–18 sp / 650–750"
  body: "14–16 sp / 400–600"
  metric: "26–34 sp / 700–800, tabular numerals"
  microLabel: "11–12 sp / 600–700"
controls:
  minimumTapSize: "44 x 44 logical px"
  primaryButtonHeight: "54–58 logical px"
  bottomTabHeight: "safe-area aware"
  animation: "subtle 160–260ms; respect reduced motion"
```

**Accessibility:** maintain readable contrast; never place small dark text on dark gradient; real font scaling; icon buttons need labels; do not convey recommendation exclusively by color.

---

## 2. Original Google Stitch reference gallery — seven supplied screenshots

All screenshots below come from the user-provided Stitch output and are included without replacing them with generated substitutes. Use them as examples for the actual Flutter implementation.

### Reference 01 — Welcome / brand entry

![Reference 01 — Stitch welcome screen](../references/01_welcome.png)

**Keep:** compact black-on-black composition, lime headline accent, logo presentation, full-width lime CTA, minimal sign-in route.  
**Improve:** remove nonfunctional `V8.2 ENGINE` and `PRIVATE ACCESS`; replace marketing cards claiming trainer sync with truthful features included in MVP.  
**Required CTA:** `Get Started`; secondary `Sign In`.  
**Behavior:** authentication → onboarding; returning entitled user skips onboarding if completed.

### Reference 02 — Today dashboard / start workout

![Reference 02 — Stitch Today dashboard](../references/02_today_home.png)

**Keep:** large workout hero card, `Start Workout` as dominant action, compact metrics and subtle accent dots; Today/Progress/You tab shell.  
**Improve:** use actual user's weekday and name (or neutral greeting), not fake `5 Wk Streak`; dynamic exercise count, sets and duration.  
**Required:** `Start Today's Workout`, `Resume Workout` state, `Start Empty Workout` secondary action, next-exercise preview, short link to History.  
**Behavior:** tapping main CTA launches session without a confirmation detour.

### Reference 03 — Active workout logger (highest-priority redesign)

![Reference 03 — Stitch active workout](../references/03_active_workout.png)

**Keep:** substantial exercise title, previous performance callout, confident large weight/rep numbers, set status, dark surfaces and lime highlights.  
**Improve critically:** screenshot has dense chips, extra controls and the main Log Set action below the fold. Redesign to place a persistent CTA on-screen, supporting actual 1-tap logging. RPE is optional and secondary. Weight/reps should be adjustable inline.  
**Required:** suggested weight + reps pre-filled, previous actual set shown, target rationale, log action, undo/edit, rest timer, skip/substitute, warm-up handling.  
**Behavior:** network not needed to save a set.

### Reference 04 — Session completion summary

![Reference 04 — Stitch workout summary](../references/04_workout_summary.png)

**Keep:** celebratory title, segmented statistic cards, achievement accents, scannable chart treatment.  
**Improve:** remove unsourced `Efficiency Index`, unsupported neural/strain calculations and false top-percentile claims. Replace with duration, working sets completed, number of exercises, eligible lifting volume and evidence-based PRs.  
**Required:** Finish confirmation, View History, Done, optional Share PR if verified.

### Reference 05 — Progress analytics

![Reference 05 — Stitch Progress & Metrics](../references/05_progress_analytics.png)

**Keep:** large trend chart, time-range segmented control, goal progress card and secondary metric cards.  
**Improve:** all numbers must be computed from actual logs. Always show exercise name and units; only show estimated 1RM with a stated formula/eligibility rule; graceful no-data state.  
**Required:** exercise selector, trend with correct dates, total workload/consistency, link to History, 1M/3M/6M/1Y/All filters where supported.

### Reference 06 — Shareable personal-record artwork

![Reference 06 — Stitch PR sharing screen](../references/06_pr_share_card.png)

**Keep:** dark athletic story composition, lime achievement, one focused lift result, selectable 9:16 story or 1:1 square, simple export action.  
**Improve:** only use `New PR` when an actual record has been verified; avoid `VERIFIED PR` unless there is an actual verification mechanism. User-added image optional; supply attractive default artwork with permissions respected.  
**Required:** Export/share to device/share sheet; no social login needed.

### Reference 07 — Profile & preferences

![Reference 07 — Stitch profile](../references/07_profile.png)

**Keep:** identity header, active plan summary, clean settings cards, consistent bottom tabs.  
**Improve:** remove nonfunctional trainer connection/export. Show working plan editor, unit switch, timer defaults, account settings, subscription management, restore purchases and delete account.  
**Required:** genuine data, edit profile, `Manage Plan`, `Subscription`, `Privacy`, `Help`, `Sign Out`.

---

## 3. Missing screens to design in the SAME visual system

The seven Stitch references represent only part of the product. Antigravity **must build all of the following**, with coherent navigation and not as disconnected mockups.

### M01 — Account access

- Dark full-screen background, logo, title `YOUR STRONGER STARTS HERE`.
- Primary sign-in option appropriate for iOS; only display auth providers actually configured.
- Minimal email/login alternative when wired; loading, error, retry, privacy links.
- Transition to onboarding or gated home based on persisted server state.

### M02–M09 — Premium onboarding wizard

Use a repeated screen shell: `Back` at top, thin lime progress bar (e.g., `2 of 8`), short conversational headline, big selectable tiles, sticky lime bottom CTA `Continue`.

| Step | Headline example | Widget pattern | Required? |
|---|---|---|---|
| 1 Goal | `WHAT ARE YOU TRAINING FOR?` | 4 large icon/label selection cards | Yes |
| 2 Experience | `HOW LONG HAVE YOU BEEN LIFTING?` | Beginner / Intermediate / Advanced tiles | Yes |
| 3 Age | `LET'S MAKE THIS YOURS.` | Age wheel/number input + inline validation | Yes |
| 4 Height & weight | `YOUR STARTING POINT.` | Large segmented kg/lb and cm/ft input | Yes |
| 5 Equipment | `WHERE DO YOU TRAIN?` | Gym / Dumbbells / Bodyweight / Custom | Yes |
| 6 Days per week | `HOW OFTEN CAN YOU TRAIN?` | Big 2–6 segmented cards + weekday pick | Yes |
| 7 Session length | `HOW MUCH TIME DO YOU HAVE?` | 30/45/60/75/90 minute tiles | Yes |
| 8 Constraints | `ANYTHING WE SHOULD WORK AROUND?` | Optional preferences, avoid movements, Skip button | No |

Avoid height/weight screens feeling like weight-loss pressure. Keep supportive, practical strength-training copy. For an optional goal weight, do not falsely equate bodyweight loss with strength improvement.

### M10 — Onboarding review / Generate plan

**Visual:** premium card summarizing `Your goal`, `4 training days`, `Gym access`, `60 min/session`. Each field has an `Edit` shortcut. Large lime button `GENERATE MY WORKOUT PLAN` at bottom. Small notice that suggestions are general fitness information, not medical advice. Do not reveal paid plan yet. On CTA tap, validate and persist answers.

### M11 — AI generation loading / recovery

**Visual:** center circular lime progress animation with cycling meaningful phrases:

- `Building your weekly training split`
- `Choosing exercises for your equipment`
- `Balancing session length and recovery`
- `Preparing your personal plan`

Do not pretend precise percentages if the backend doesn't expose them. If generation fails, show `Couldn't finish your plan` and `Try Again`; never fabricate a completed workout.

### M12 — **Actual generated plan blurred behind paywall** (CRITICAL)

This is the specific user-requested layout, not an abstract locked-card screen.

**The WHOLE SCREEN is a real plan screen.** It renders the same plan's authentic weekly schedule below, not generic placeholder rectangles. Example structure: an actual plan header, Mon/Tue/Thu/Fri workout day cards, and each card's real exercise-line positions. The protected *visual preview* is blurred by Gaussian effect and darkened enough to prevent reading workout details. The plan title and high-level facts can appear **unblurred on top** as safe summary metadata.

**Foreground:** partial-height premium purchase bottom sheet with rounded top corners, enough of the blurred plan visibly exposed ABOVE the sheet for users to recognize a personalized plan.

**Visual wireframe** (annotation only — do not use placeholder bars in the finished app):

```text
┌──────────────────────────────────────┐
│ ‹         YOUR TRAINING PLAN         │
│                                      │
│  4-DAY STRENGTH FOUNDATION          │  ← unblurred safe metadata
│  Built for strength • 60 min/day     │
│                                      │
│ ╭────────────────────────────────╮  │
│ │ MON • UPPER BODY A             │  │
│ │ Bench Press  3 x 6–8          │  │  ← ACTUAL PLAN VISUALLY BLURRED
│ │ Dumbbell Row  3 x 8–12        │  │     (secure teaser, not JSON leak)
│ ╰────────────────────────────────╯  │
│ ╭────────────────────────────────╮  │
│ │ TUE • LOWER BODY A             │  │
│ │ Squat • Hinge • Core          │  │  ← ACTUAL PLAN VISUALLY BLURRED
│ ╰────────────────────────────────╯  │
│                                      │
│ ╭────────────────────────────────╮  │
│ │  ✦ YOUR PERSONAL PLAN IS READY │  │  ← paywall bottom sheet starts
│ │                                │  │
│ │  Unlock every workout and      │  │
│ │  track your progress           │  │
│ │                                │  │
│ │  ✓ AI workout plan             │  │
│ │  ✓ One-tap set logging         │  │
│ │  ✓ Smart progression targets   │  │
│ │                                │  │
│ │  MONTHLY       YEARLY          │  │  ← only actual configured offers
│ │  [ UNLOCK MY PLAN          → ] │  │
│ │  Restore • Terms • Privacy     │  │
│ ╰────────────────────────────────╯  │
└──────────────────────────────────────┘
```

**Mockup requirements for M12:**

- Screen background contains the **same actual generated plan layout** the user will unlock, not three fake gray shimmer placeholders.
- Blur should be recognizable but cannot reveal readable exercise details. Produce a server-rendered blurred image/redacted layout so premium data is not sent as plain text to unpaid clients.
- Expose only the plan title, goal, training-day count and optional high-level description in non-premium JSON.
- Dark translucent gradient (`black ~35–55%`) on the preview area with visibly stronger blur on detailed content; lime highlights are allowed through the blur.
- Bottom sheet should occupy approximately 45–55% of viewport on a standard mobile device so the plan remains visible behind it; content scrolls on small screens.
- CTA is lime, full width, tappable. Subscription prices come from actual App Store / Play products, NOT hardcoded examples.
- `Restore purchases`, `Terms`, `Privacy` and auto-renewal/offer terms are visible and usable. User can dismiss sheet and remain on a **locked blurred** plan teaser; never grant free access or remove blur without verified entitlement.
- Payment success -> fade blur away -> animate sheet out -> reveal **exact same plan ID/content** in the same viewport. Then show `Start your first workout`.
- Pending/canceled payment stays blurred and allows retry/restore. Already-paid user goes straight to unblurred plan.

**Copy options:**

- Eyebrow: `✦ CUSTOM PLAN CREATED`
- Headline: `YOUR PLAN IS READY.`
- Supporting: `Built around your goal, equipment, and schedule.`
- CTA: `UNLOCK MY PLAN`
- Microcopy: `Restore purchases • Subscription terms • Privacy`

Do not imply the AI plan itself has medical approval or guaranteed results.

### M13 — Full unblurred plan / schedule

**After successful payment:** unblur the preview rather than replacing it with an unrelated generic screen. Real data shows all four weeks, training days, equipment, ordered exercises, sets/reps and rest. Top hero contains `Your plan is unlocked`. Primary lime button `START TODAY'S WORKOUT`; secondary `Edit Plan`, `Swap Exercise`, `Change Training Days`. Easy vertical scrolling, day accordions, empty/rest days clearly marked.

### M14 — History list and detail

Use dark list cards with date, workout label, duration and completed sets; session detail shows sets in simple rows. Support a blank account and partial workout records. Avoid arbitrary shiny charts here.

### M15 — Exercise selection / swap

Searchable bottom sheet or full screen: exercise catalog card with icon/illustration, muscle group, available equipment, quick substitutions and `Use Exercise` button. Filtering must respect onboarding equipment.

### M16 — Active rest timer

Integrated overlay/sheet, not a permanent fourth tab. Large 90s-style countdown, `+15s`, `-15s`, `Skip Rest` and optional haptic/tone. Continue displaying current exercise context.

### M17 — Subscription / support settings

Subscription status, renewal/expiry display if available, manage subscription link, restore purchase, terms/privacy, support and delete-account entry. Do not bury required legal controls.

---

## 4. Detailed screen composition for highest-value paths

### 4.1 Today — desired hierarchy

```text
Safe area
[ LIFTFLOW                               Avatar ]
[ Hi, Alex                                  ]
[ TODAY • WEDNESDAY                          ]

╭────────────────────────────────────────────╮
│ YOUR WORKOUT                               │
│ Upper Body Strength A                      │
│ Week 2 · Day 3                             │
│ 5 exercises  •  ~50 min  •  16 working sets│
│                                            │
│ ● Bench Press    ● Incline Press           │
│ ● Row            +2 more                   │
│                                            │
│ [ ⚡ START WORKOUT                       ] │ ← dominant lime button
╰────────────────────────────────────────────╯

[ Next-session suggestion: Bench → +1 rep ]
[ Recent Activity / View All History      → ]

[ Today ]             [ Progress ]       [ You ]
```

The real implementation derives all values from unlocked plan and last saved workout; if no planned workout today, make `Start Empty Workout` available and explain rest day.

### 4.2 Active workout — **one-tap default path**

```text
[‹] UPPER BODY A                   00:18:42 [⋮]
─────────────────────────────────────────────
EXERCISE 1/5                        Swap ↔
BARBELL BENCH PRESS
Target: 3 sets  ·  6–8 reps  ·  Rest 120s

╭───────────────────────────────────────────╮
│ LAST TIME                                 │
│ 95 kg × 6 reps                            │
│ TODAY'S SUGGESTION: 95 kg × 7             │
│ Reason: add 1 controlled rep first        │
╰───────────────────────────────────────────╯

Set 2 of 3                        [View all sets]

╭───────────────────╮ ╭────────────────────╮
│ WEIGHT            │ │ REPS               │
│ −   95.0 kg   +   │ │ −     7       +    │
╰───────────────────╯ ╰────────────────────╯

[RPE (optional)                          + ]

[        ✓ LOG SET                         ] ← sticky lime; 1 tap
[ 90s rest starts automatically afterward ]
```

**Do not copy sample weights as user data.** The example is explanatory only; fields come from the saved user session. Preserve weight and reps edits in the database. If the keypad appears, CTA remains accessible above it. No required RPE prompt interrupts logging. Haptic confirmation optional.

### 4.3 Summary — truthful metrics, not pseudo-science

```text
 ✓ WORKOUT COMPLETE
 UPPER BODY STRENGTH A

[ 47m 25s ] [ 15 WORKING SETS ]
[ 5 EXERCISES ] [ 6,420 kg LIFTED* ]

 NEXT TIME
 Bench Press: try 95 kg × 7–8
 Based on your actual completed reps

[ VIEW SESSION ]      [ DONE ]
[ Share PR ] (only when valid)

* Sum of external weights × reps for eligible logged lifts
```

### 4.4 Progress — render real history only

- Chart with actual week-by-week entries and tooltip naming exercise, load and reps.
- No `1RM: 112 kg` before enough eligible records exist.
- Goal cards reference explicit user target and actual baseline.
- History shortcut adjacent to charts.

---

## 5. Interactions and component states

| Component | Default | Alternate states |
|---|---|---|
| Primary lime CTA | Enabled and prominent | Loading spinner, disabled, error retry |
| Workout logger | Prefilled suggested numbers | User edit, saved, undo, offline queued, invalid input |
| Exercise card | Upcoming/active | Completed, skipped, substituted, rest day |
| Plan tile | Locked with protected blurred preview | Verified unlocked full content, refreshing entitlement |
| Subscription sheet | Real storefront offer | Pending payment, canceled, failed, restored, expired |
| Chart | Valid measured data | No logs, only one data point, loading, server error |
| Timer | Countdown and visual progress | Pause, skip, reset, app backgrounded |
| Onboarding tile | Unselected | Selected, unavailable, validation error |
| Session CTA | Start Workout | Resume Workout, Rest Day, Loading |

**Microinteractions:** one restrained glow around important active states, short haptic on set confirmation, smooth plan-unblur after verified purchase, subtle checkmark on set completion, never overwhelming animations during workout logging.

### Navigation map

```text
App Launch
 ├─ Unauthenticated ─ Welcome ─ Sign In / Sign Up
 └─ Authenticated
     ├─ No finished onboarding ─ Onboarding Wizard ─ Review
     │                                      └─ Generating Plan
     ├─ No entitlement ─ Actual Blurred Plan ─ Paywall
     │                           ├─ Purchase / Restore
     │                           └─ Cancel / Locked preview
     └─ Entitled ─ Unblurred Plan / Today
                    ├─ Start/Resume Workout ─ Log Sets ─ Summary
                    │                         ├─ Swap Exercise
                    │                         └─ Rest Timer
                    ├─ Progress ─ History ─ Session Detail
                    └─ You ─ Edit Profile / Plan / Billing / Settings
```

---

## 6. Design-to-development handoff expectations

**Important:** These are screenshot **references**, not downloadable source code and not authoritative copy. Recreate reusable Flutter components and adaptive layouts; do not place screenshots as background images to fake implementation.

Implement these reusable widgets:

- `LiftFlowScaffold` + `LiftFlowBottomNav`
- `PrimaryLimeButton` + accessible pressed/loading states
- `WorkoutHeroCard`, `MetricCard`, `SectionEyebrow`, `StatusChip`
- `ExerciseRow`, `ExerciseHistoryCard`, `CurrentSetEditor`, `SetLogButton`
- `RestTimerSheet`, `PlanDayCard`, `EditablePlanExerciseRow`
- `ProgressTrendChart`, `GoalProgressCard`, `PRShareCanvas`
- `OnboardingStepScaffold`, `SelectableOptionTile`, `OnboardingProgressBar`
- `BlurredPlanPreview`, `SubscriptionOfferSheet`, `EntitlementGuard`
- `EmptyState`, `ErrorState`, `OfflineSyncIndicator`

**State discipline:** Onboarding previews, loading animations, plan paywalls and sample screenshots must not hardcode user info or completed sessions. **Separate demo fixture content from production data.** Golden tests for welcome, Today, active logger, blurred plan and payment states are recommended.

**Screen capture quality bar:** Present side-by-side device captures with each original reference, preserve recognizable composition/visual identity, and separately test functionality and accessibility. Need readable fonts at standard iPhone viewport; avoid cut-off CTA seen in the uploaded logger reference.

---

## 7. Copy/paste design prompt for Antigravity

> Read `01_LiftFlow_MVP_PRD.md` and `02_LiftFlow_UI_UX_References.md` completely and inspect every screenshot under `assets/`. We are building LiftFlow, a real Flutter iOS-first premium strength-training app. Do not generate disconnected UI-only screens. First audit the Flutter repository, list what exists and what is missing, then plan implementation in the PRD phase order. Recreate the dark graphite + electric-lime visual system from the supplied Stitch screenshots. Build missing authentication, onboarding, AI generation, actual blurred saved-plan paywall, secure subscription unlock, plan overview, one-tap workout logging, deterministic progressive overload, session summary, history, analytics, profile and billing settings. The blurred paywall must display the **actual generated plan composition** underneath a secure frosted blur, not generic fake bars, and reveal the **same saved plan** only after verified payment. Use real persistent state, offline set logging and guarded backend APIs. Do not hardcode purchase prices, make up historical workout metrics, or expose an API key in Flutter. Implement and test one vertical slice at a time; show file changes, commands/tests and screenshots after each phase. Ask only for missing accounts or credentials when a live integration requires them.

---

## 8. Screenshot asset index

| Asset | File | Used for |
|---|---|---|
| REF-01 | `assets/01_welcome.png` | Brand, launch, sign-in styling |
| REF-02 | `assets/02_today_home.png` | Today card, navigation, primary CTA |
| REF-03 | `assets/03_active_workout.png` | Logger typography/components; needs UX improvements |
| REF-04 | `assets/04_workout_summary.png` | Completion hierarchy, metric cards |
| REF-05 | `assets/05_progress_analytics.png` | Chart and performance metrics |
| REF-06 | `assets/06_pr_share_card.png` | 9:16/1:1 social PR artwork |
| REF-07 | `assets/07_profile.png` | Profile, active plan, settings |

**End state:** A cohesive Flutter app that looks like the references, supports the real onboarding → plan generation → blurred actual plan → verified subscription → plan unlock flow, and delivers a functional, fast workout tracker with smart-but-conservative progression. Visual fidelity matters, but a functioning paid product matters more than static pixel-perfect screens.
