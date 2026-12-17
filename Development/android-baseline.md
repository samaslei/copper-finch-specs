# Android Baseline and Workspace Audit (LT8 Milestone 1)

Planning artifact produced under `Development/development-prompt.md`. It changes no code.
Verified on 2026-12-10 against these heads:

| Repository | Ref | Commit |
| --- | --- | --- |
| copper-finch-specs | `main` | `deab0fa` |
| copper-finch-api | `main` | `0901c17` |
| copper-finch-web | `main` | `aa0f590` |
| copper-finch-android | `feat/b3-home-subjects` (PR #2, stacked on PR #1) | `ac5fae1` |

`Frans-andriod-port` itself still holds only `README.md` and `AGENTS.md`; everything below
about the Android app lives in the two open PRs.

## 1. Requirements and behavior baseline

Sources: `Analysis/business-logic-v1.1.md`, `Design/api/api-reference.md`,
`Design/db-schema/v1.0.0.sql` + `v1.0.1.sql` + `v1.0.2.sql`, `copper-finch-api` code.

| ID | Requirement (business logic v1.1) | Server behavior today | Android today |
| --- | --- | --- | --- |
| R1 | Terms and subjects with units and grading setup | `terms`, `subjects`; setup `PH_STANDARD_1_5` (40/60, pass 3.00, grades 1.00–3.00 + 5.00) | Sample terms/subjects in memory; no create/edit yet |
| R2 | Enter, save, and revise midterm/final grades; subject standing, term and cumulative GWA | `GET /api/terms/<uuid>/summary`, `GET /api/gwa` | `GradingEngine` + Home/Subjects/detail screens; saved midterm/final grades and weights can be edited |
| R3 | Needed final grade or "not reachable" | `GET /api/subjects/<uuid>/target` | Planner on Subject detail (exact needed grade) |
| R4 | Tasks/deadlines complete; exams/quizzes are events | `work_items`, `POST …/complete` (`EVENT_NOT_DUE`) | Placeholder tab |
| R5 | Pomodoro and stopwatch, subject tag, accurate on return | `focus_sessions`, `focus_session_intervals` | Placeholder tab |
| R6 | Dashboard: term, standing, GWA, nearest work, empty states | Summary endpoints | Home (no work items, no empty/no-term state yet) |
| R7 | Guest on-device data; account sync with recovery | Sync pull/push with LWW, orphans, tombstones | In-memory only; lost on process death |
| SR1–2 | Guest data stored on device, works offline | — | Not met: no persistence |
| SR3–4 | Internet needed for account/sync; own records only | Stub bearer tokens; owner checks | No network layer, no `INTERNET` permission |
| SR5 | Delete account and data (in-app + public page) | Web `/data-deletion` page; no delete route | Not started |
| SR6 | Timer accuracy on return | Schema stores `started_at`/`paused_at`/`elapsed_seconds` | Not started |
| SR7 | Accessible UI, labels, form errors | — | Semantics on chips/tiles; no TalkBack or font-scale pass yet |
| SR8 | Privacy info, grading guidance, feedback | Web compliance pages; `POST /api/feedback` | Not started |

## 2. Inventory

### Screens (Android)

| Screen | File | State |
| --- | --- | --- |
| App shell, 5-tab nav | `ui/navigation/AkadiApp.kt`, `Destination.kt` | Done |
| Home | `ui/screens/home/HomeScreen.kt` | Done (sample data) |
| Subjects list + filters | `ui/screens/subjects/SubjectsScreen.kt` | Done |
| Subject detail, planner, grade/weights sheets, drop | `ui/screens/subject/` | Done |
| Add subject, semester switcher/archive | — | Mockup only (B3 canvas) |
| Focus, Tasks, Profile | `ui/screens/PlaceholderScreen.kt` | Placeholder |
| Sign-in, sync status, account deletion, feedback, privacy/licenses | — | Not designed |

### State holders and data functions

| Item | File | Notes |
| --- | --- | --- |
| `AkadiViewModel` (`StateFlow<AkadiState>`) | `data/AkadiViewModel.kt` | `setMidterm`, `setFinal`, `resolveInc`, `setWeights`, `setDropped`; refuses archived terms |
| Models `Subject`, `Term`, `cumulativeGwa` | `data/Models.kt` | `units: Int`, weights per subject, INC per period |
| Sample data | `data/SampleData.kt` | Guest demo data, 3 terms |
| `GradingEngine` | `grading/GradingEngine.kt` | BigDecimal, half-up 2 dp, 40/60 default, INC lapse behind `IncLapse` flag (off) |
| Repository / local DB / API client | — | None yet |

### Endpoints Android will need (all exist in `copper-finch-api`)

`GET /api/health`, `GET /api/session`, `GET|POST /api/sync/<table>`, `GET /api/sync/counts`,
`GET /api/terms/<uuid>/summary`, `GET /api/gwa`, `GET /api/subjects/<uuid>/target`,
`POST /api/subject_grades/<uuid>/resolve-inc`, `POST /api/terms/<uuid>/set-current`,
`POST /api/work_items/<uuid>/complete`, `POST /api/feedback`.
Missing for Android: sign-in/token issue, account deletion (see D2, D3).

### Tests

| Repo | Tests | Notes |
| --- | --- | --- |
| api | 82 pytest cases (database, features, proxy guard, client, sync), DB mocked | 89 passed on 2026-12-03 per LE2 report |
| web | Vitest unit + Nuxt UI (25 passed per LE2 report) | — |
| android | JUnit: `GradingEngineTest`, `GradingVectorsTest` (5 vector files), `AkadiStateTest` (7) | No `androidTest` (UI/instrumented) yet; no CI in any repo |

## 3. Drift, contradictions and risks

Severity: **H** blocks a milestone, **M** wrong behavior or rework, **L** documentation.
Items already listed in `api-reference.md` §5 are referenced as "API gap n".

### Blocking (decide before Milestone 3)

- **D1 (H) Android cannot reach the API.** Every route except `/api/health` requires
  `X-Copper-Finch-Web-Proxy-Key`, a server secret. Shipping it in an APK would expose it
  (APKs are trivially unpacked), and the web proxy allow-list is built for same-origin browser
  calls. Options: (a) API accepts a mobile client path authenticated only by user tokens
  (proxy key stays web-only); (b) Android calls through the web proxy (adds latency and a
  Vercel hop, and the proxy forwards no mobile identity); (c) Play Integrity / app attestation
  header. Recommendation: (a), with (c) later if abuse appears. Needs API + specs owners.
- **D2 (H) No real authentication** (API gap 2). Stub bearer tokens cannot ship in an app.
  Sign-in method (Supabase Auth email/OTP, Google) and token verification in the API must be
  specified first. Until then Android stays guest-only.
- **D3 (H) No account-deletion route.** Business logic SR5 requires in-app deletion; the API
  has none and the web `/data-deletion` page is contact-based.
- **D4 (H) No on-device persistence.** SR1/SR2 and R7 require it. Choice needed: Room (SQLite,
  matches the sync tables) vs DataStore. Recommendation: Room, mirroring server table names,
  `<table>_uuid` keys and `updated_at`/`archived_at` so sync is a straight push/pull.

### Grading semantics (client and server disagree)

- **D5 (M) INC is per period on Android, per subject on the server.** Schema has
  `grade_status = 'inc'` and one `inc_resolved_grade` for the whole subject; the API then
  uses that value *as the subject grade*. Android and the shared vectors treat INC as a
  midterm or final value and recompute the weighted grade after resolution.
  Example (vectors, `subject_grades.json`): midterm 2.00, final INC resolved 2.25, 50/50 →
  Android 2.13; API stores and uses 2.25. Pick one model; recommendation: keep the
  server's subject-level status but define `inc_resolved_grade` as the missing period's grade
  (matches how schools release INC completions), and update `logic/grading.py`.
- **D6 (M) When a subject counts toward GWA.** Android counts a subject once both grades
  exist; the API requires `grade_status = 'completed'` and excludes `in_progress` with both
  grades (API gap 6). Home's "6 of 14 units counted" would differ from `/api/terms/…/summary`.
- **D7 (M) Needed-grade output differs.** API returns `requiredExact` plus `requiredGrade`
  (worst supported grade that meets the target); Android shows the exact value ("2.09").
  Both are valid; the UI should show the supported grade a student can actually receive and
  keep the exact value as the basis.
- **D8 (M) Shared vectors are not shared.** Android `README.md` says the grading vectors are
  "also used by the Python API"; no API test reads them. Vectors also use 50/50 weights and a
  non-supported grade (2.37) from the older Akadi-student-hub repo. Move them into specs
  (e.g. `Testing/grading-vectors/`), update to 40/60 and supported grades, and run them in
  both test suites (business rule 5).
- **D9 (M) INC lapse and archive locking undefined** (API gap 7, rule 6). Android already
  locks archived terms for editing and has a lapse implementation behind a flag; the server
  does neither. Both must follow one written rule.
- **D10 (L) Units type.** Schema `units numeric(4,2)`; Android `Int`. Fractional units (1.5)
  would be lost.
- **D11 (L) Term identity.** Android orders terms by `TermKey(startYear, semester)`; the schema
  has free-text `name`, `starts_on`, `ends_on`, `is_current`. Lapse triggers that depend on
  "a later term" need a server-side ordering rule.
- **D12 (M) Date-only exams complete at 00:00 UTC** (API gap 8), i.e. 08:00 Manila. Android
  must not let a student complete one earlier than the server will accept.

### Toolchain and release

- **D13 (M) Versions differ from the LT8 handout.** Handout: Oracle JDK 25 (fallback 21),
  `compileSdk 36`, `targetSdk 36`, `versionName "1.0.0"`. Project: Microsoft OpenJDK 17,
  AGP 9.5.3, Gradle 9.9.3, Kotlin 2.5.0, Compose BOM 2026.11.01, `compileSdk 37.2`,
  `targetSdk 37`, `minSdk 26`, `versionName "ACN.01.0.001"` (git-guidelines format).
  Compose libraries in the BOM need compileSdk ≥ 37.1, so dropping to 36 means downgrading the
  BOM. Recommendation: keep 37/37.2, move to Oracle JDK 21 or 25 per the handout, document why.
- **D14 (M) Signing ignores.** `.gitignore` covers `*.jks`, `*.keystore`,
  `keystore.properties` but not `*.p12` (the handout's `release-key.p12`). Add before
  Milestone 5.
- **D15 (L) Branching.** Git guidelines use `main → beta → release`; Android work goes to
  `Frans-andriod-port` (by team decision). PR #1 and #2 are unmerged; PR #2 is stacked on #1.
- **D16 (L) No CI anywhere.** Builds and tests run only on the developer machine.
- **D17 (L) Design-system drift.** Android uses the approved B3 palette and fonts
  (Bricolage Grotesque, Figtree); `Design/UI/UX/design-system.md` still describes the original
  Copper Finch tokens, and the web uses those.

### Documentation

- **D18 (L) Paths in the development prompt don't exist** (API gap 1): `planning/business-logic.md`,
  `development/migration/`, `design/` access rules. Real paths: `Analysis/business-logic-v1.1.md`,
  `Design/db-schema/`, `Design/api/api-reference.md` §2. Root `db-schema/v1.0.0.sql` duplicates
  `Design/db-schema/v1.0.0.sql`.
- **D19 (L) Stale skills docs.** `Development/skills/11_TESTING.md` and `15_KNOWN_LIMITATIONS.md`
  (2026-11-12) still say no implementation or tests exist.
- **D20 (L) Empty `AGENTS.md`** in specs, api and android.

### Undocumented environment / configuration

- Android has none yet. When networking lands it needs an API base URL per build type
  (`BuildConfig` from `gradle.properties` / `local.properties`, never a secret).
- Signing: `release-key.p12` path, store/key password, alias via environment variables or
  `keystore.properties` (ignored), per Milestone 5.
- API on Vercel: `AUTH_STUB_TOKENS` not set in production (LE2 finding 3), so signed-in routes
  are untested live.

## 4. Acceptance criteria for later milestones

### Milestone 2 — Project foundation

- `./gradlew assembleDebug testDebugUnitTest lintDebug` passes from a clean clone with only
  `local.properties` added; lint 0 errors.
- `README.md` lists minSdk, targetSdk, compileSdk, JDK, AGP, Gradle, Kotlin, Compose BOM, and
  the reason for any difference from the handout (D13).
- Application ID and namespace stay `com.akadi.studenthub`.
- No secrets in the repo (`git log -p | grep` for key/password patterns returns nothing);
  `.gitignore` covers `*.p12`, `*.jks`, `*.keystore`, `keystore.properties`.
- Milestone record names the journey's screens, state holders, repository functions and
  endpoints.

### Milestone 3 — One complete journey

Proposed journey (guest, no backend dependency until D1–D2 close): **clean launch → create
term → add subject → enter midterm and final → see subject standing and term GWA**.

- Data survives process death and app restart (Room); verified by an instrumented test.
- States shown and tested: loading, empty (no term / no subjects), invalid input (blank name,
  units ≤ 0, unsupported grade, weights not summing to 100), failure and retry (DB write
  failure surfaced, not swallowed), accessibility (TalkBack labels, 200% font scale, 48dp
  targets).
- Grade, GWA and needed-grade results equal the server for every shared vector (D5–D8
  resolved first).
- At least one unit test per new rule or transformation and one Compose UI test that reaches
  "term GWA shown".
- If the journey includes sync: push/pull against a non-production Supabase project only, with
  a test account; orphan, unchanged and forbidden results handled without data loss (rule 8).

### Milestone 4 — Quality control

- Run on API 26 emulator, API 37 emulator, a small (≤ 360dp) and large (tablet) profile, and
  one physical device.
- Cover: no network, rotation/process death, empty data, slow response (timeout ≤ 10 s, retry),
  401/403/404/409/422/503 envelopes, malformed JSON, and upgrade from the previous build
  without data loss (Room migration test).
- Defects fixed at the root with a regression test; before/after evidence recorded.

### Milestone 5 — Release preparation

- `bundleRelease` produces a signed AAB with the team's existing upload key; passwords come
  from environment variables or an ignored `keystore.properties`, never source.
- Record AAB path, SHA-256, version name/code, release notes, known issues. No upload without
  team approval.

## 5. Decisions needed from the team

| # | Decision | Owner | Blocks |
| --- | --- | --- | --- |
| 1 | How Android authenticates to the API without the web proxy key (D1) | API + specs | M3 sync |
| 2 | Sign-in method and token verification (D2) | Specs + API | M3 sync |
| 3 | Account deletion route (D3) | API | Release |
| 4 | INC model and when a subject counts (D5, D6) | Specs, then API + Android | M3 grades |
| 5 | Local storage: Room (recommended) | Android | M3 |
| 6 | JDK and SDK levels vs handout (D13) | Team / instructor | M2 |
| 7 | Merge PR #1 and #2 into `Frans-andriod-port` | Android | M2 |
| 8 | Journey for M3: guest-only first (recommended) or include sync | Team | M3 |
