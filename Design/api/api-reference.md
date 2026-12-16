# Copper Finch API Reference

Back-end: `copper-finch-api` (Flask on Vercel, Supabase Postgres). Verified against the API code
and its pytest suite on 2026-12-03. The code wins over this document; update both in one change.

- Production base URL: `https://copper-finch-api.vercel.app`
- Browsers never call it directly. The web app proxies same-origin `/api/*` calls through
  `copper-finch-web/server/api/[...path].ts`, which forwards only the routes listed here.

## 1. Conventions

### Envelope

Every response, success or failure, has the same shape:

```json
{ "data": { ... } | null, "feedback": { "opCode": "SUCCESS", "message": "Records retrieved." } }
```

Messages are safe to show to a student and never contain exception details.

### Operation codes (`copper-finch-api/logic/codes.py`)

| opCode | HTTP | Meaning |
| --- | --- | --- |
| `SUCCESS` | 200 | The request succeeded. |
| `PARTIAL_SUCCESS` | 200 | A sync push saved some rows and skipped others; see `data.results`. |
| `VALIDATION_ERROR` | 400 / 422 | Bad input (400), or Postgres rejected a row through a check, unique, or type rule (422). |
| `UNAUTHORIZED` | 401 | A valid bearer token is required, or the Supabase access token has expired (refresh and retry). |
| `FORBIDDEN` | 403 | Missing web proxy key without a valid Supabase access token, admin-only route, or a table that cannot be written. Not a sign-in failure. |
| `NOT_FOUND` | 404 | Unknown route or table, or a record the account cannot see. |
| `METHOD_NOT_ALLOWED` | 405 | Route exists, method does not. |
| `PAYLOAD_TOO_LARGE` | 413 | Body over 1 MB. |
| `CONFLICT` | 409 | The record changed between read and write; reload and retry. |
| `EVENT_NOT_DUE` | 409 | An exam or quiz cannot be marked done before its scheduled time. |
| `INVALID_STATE` | 409 | The action does not fit the record's state (e.g. resolving a non-INC grade). |
| `INC_ALREADY_RESOLVED` | 409 | The INC grade was already resolved to a different grade. |
| `REQUEST_ERROR` | 4xx | Any other request error. |
| `SERVICE_UNAVAILABLE` | 503 | Supabase is not configured or cannot be reached. |
| `INTERNAL_ERROR` | 500 | Unexpected server error (details are logged, not returned). |

### Headers

| Header | Direction | Purpose |
| --- | --- | --- |
| `Authorization: Bearer <token>` | client → API | Identifies the student: a Supabase Auth access token (email one-time code), verified against the project JWKS (ES256/RS256, issuer `SUPABASE_URL/auth/v1`, audience `authenticated`); `sub` is the student UUID. Development stub tokens (`AUTH_STUB_TOKENS`) work only through the web proxy. |
| `X-Copper-Finch-Web-Proxy-Key` | web proxy → API | Required on every route except `/api/health`, unless the request carries a valid Supabase access token (the Android app). Added by the web proxy only. |
| `X-Copper-Finch-Api-Proxy-Key` | API → web proxy | On every response to a request that carried the correct web key (errors included); never on responses to direct callers or on 403 refusals. The proxy checks it and strips it before the browser. |

### Identity and attribution

- Rows are identified by their `<table>_uuid` (client-minted UUID) only. The surrogate `id` is
  never accepted and never returned.
- `student_uuid` (owner) and `created_by` are stamped from the session; client values are ignored.
- Timestamps are ISO-8601 with a time zone; the API returns UTC.
- Deletes are soft deletes: set `archived_at` (and bump `updated_at`) and push the row.

## 2. Access rules (table registry)

Source of truth: `copper-finch-api/logic/registry.py`. Every generated route applies these rules.

| Table | Key | Read | Write | Parents (must exist first) |
| --- | --- | --- | --- | --- |
| `grading_setups` | `setup_uuid` | public | none | — |
| `grading_setup_grades` | `grade_uuid` | public | none | `setup_uuid` → grading_setups |
| `student_profiles` | `student_uuid` | owner | owner | — (key is always the signed-in account) |
| `terms` | `term_uuid` | owner | owner | `setup_uuid` → grading_setups |
| `subjects` | `subject_uuid` | owner | owner | `term_uuid` → terms |
| `subject_grades` | `grade_uuid` | owner | owner | `subject_uuid` → subjects |
| `target_grade_plans` | `plan_uuid` | owner | owner | `subject_uuid` → subjects |
| `work_items` | `work_uuid` | owner | owner | `subject_uuid` → subjects (optional) |
| `class_times` | `class_uuid` | owner | owner | `subject_uuid` → subjects |
| `focus_sessions` | `session_uuid` | owner | owner | `subject_uuid` → subjects (optional) |
| `focus_session_intervals` | `interval_uuid` | owner | owner | `session_uuid` → focus_sessions |
| `feedback_reports` | `report_uuid` | none (admin sync only) | insert via `POST /api/feedback` | — |

- **public:** anyone who reaches the API (through the web proxy) may read; no token needed.
- **owner:** only rows whose `student_uuid` is the signed-in account. Another account's row
  answers `404` on reads and `forbidden` in a push.
- **Writable columns:** every data column listed in the registry plus `created_at`,
  `updated_at`, `archived_at`. `id`, `student_uuid`, `created_by` and, for feedback, `status`
  are server-owned.

## 3. Routes

| Method | Path | Access | Purpose |
| --- | --- | --- | --- |
| GET | `/api/health` | open (no proxy key) | Service and database health |
| GET | `/api/session` | token | Who is signed in (`studentUuid`, `isAdmin`) |
| GET | `/api/<table>` | per table | List live rows, paged |
| GET | `/api/<table>/<uuid>` | per table | One row |
| GET | `/api/sync/<table>` | per table | Scoped pull of changes since a cursor |
| POST | `/api/sync/<table>` | token, owner tables | Push up to 100 rows |
| GET | `/api/sync/counts` | token | Live and total row counts per table |
| GET | `/api/admin/sync/<table>` | admin token | Full pull across all accounts, any table |
| GET | `/api/terms/<term_uuid>/summary` | token | Subject standing and term GWA |
| POST | `/api/terms/<term_uuid>/set-current` | token | Make this the current term |
| GET | `/api/gwa` | token | Cumulative and per-term GWA |
| GET | `/api/subjects/<subject_uuid>/target?target=` | token | Final-term grade needed to pass / reach a target |
| POST | `/api/subject_grades/<grade_uuid>/resolve-inc` | token | Resolve an INC to its actual grade, once |
| POST | `/api/work_items/<work_uuid>/complete` | token | Complete a task, deadline, exam, or quiz |
| POST | `/api/feedback` | open (guest or token) | Send feedback or a bug report |
| POST | `/api/account/delete` | token (own account) | Delete the account and every record it owns |

### GET `/api/<table>`

Query: `limit` 1–100 (default 50), `offset` 0–10,000, `includeArchived` `true|false` (default
false). Returns `{ items: [row], page: { limit, offset, hasMore } }`. For browsing; clients that
keep a local copy use sync instead.

### GET `/api/sync/<table>` — scoped pull

Query: `limit` 1–100 (default 100), `since` (ISO timestamp, optional), `after` (uuid, requires
`since`).

- Rows are ordered by `updated_at`, then uuid, and include archived rows (tombstones).
- First sync: no cursor. Next page or next sync: pass `page.next` back as `since` and `after`.
- `since` alone returns rows with `updated_at >= since` (repeats are harmless; pushes are idempotent).

```json
{
  "data": {
    "items": [ { "term_uuid": "…", "student_uuid": "…", "name": "1st Sem", "updated_at": "2026-12-01T10:05:00+00:00", "archived_at": null, … } ],
    "page": { "limit": 100, "hasMore": false, "next": { "since": "2026-12-01T10:05:00+00:00", "after": "…" } }
  },
  "feedback": { "opCode": "SUCCESS", "message": "Changes retrieved." }
}
```

### POST `/api/sync/<table>` — push

Body: `{ "rows": [ row, … ] }`, 1–100 rows. Each row needs its uuid key and `updated_at`;
other writable columns are optional (a partial row updates only those columns).

Per-row rules, in order:

1. **invalid** — not an object, unknown column, bad uuid or timestamp, missing `updated_at`, or a
   uuid repeated in the batch.
2. **forbidden** — the uuid already belongs to another account.
3. **orphan** — a parent uuid is not stored yet (or belongs to another account). The row is
   skipped and reported with `missing: [column]`; push it again after its parent.
4. **applied** — new uuid (inserted), or `updated_at` is newer than the stored row. A delete
   (`archived_at` set) also wins a same-timestamp tie with a live row.
5. **unchanged** — the stored row is the same age or newer, including an exact repeat. The
   stored row is returned so the client can adopt it.

```json
{
  "data": {
    "results": [
      { "uuid": "…", "status": "applied", "row": { … } },
      { "uuid": "…", "status": "orphan", "message": "Parent record has not arrived yet.", "missing": ["term_uuid"] }
    ],
    "summary": { "applied": 1, "unchanged": 0, "orphan": 1, "forbidden": 0, "invalid": 0 }
  },
  "feedback": { "opCode": "PARTIAL_SUCCESS", "message": "1 record(s) were skipped; see results." }
}
```

A row that breaks a database check (e.g. a completed exam before its time) fails the whole
batch with `422 VALIDATION_ERROR`; see gap 9.

#### Table rules checked before writing

The API checks these rules on the row as it would be stored (a partial row merged with the stored
copy) and reports a row that breaks one as **invalid**, with a message, instead of failing the
batch. The database has the same rules as check constraints (`Design/db-schema/v1.0.3.sql`).

`work_items` (both columns optional, `null` clears them):

| Column | Rule |
| --- | --- |
| `end_date` | ISO date (`"2026-12-18"`). Only for `task` and `deadline`. Must be after the due day: after `due_date`, and for a timed item after the earliest day `due_at` falls on anywhere (UTC−12); see gap 14. |
| `length_minutes` | Integer 1–1440. Only for a `task` with `due_at`. That it stays inside its local day is checked by the app. |

`class_times` (a weekly class meeting; times are local wall-clock minutes since midnight):

| Column | Rule |
| --- | --- |
| `class_uuid` | Key, client-minted UUID. |
| `subject_uuid` | Required parent (orphan rule applies). |
| `days` | Required JSON array of ISO weekdays, 1 = Monday to 7 = Sunday, e.g. `[1, 3]`. At least one, no repeats. |
| `start_minute` | Required integer 0–1439. |
| `length_minutes` | Required integer 15–1440, and `start_minute + length_minutes` ≤ 1440 (a class stays inside its day). |
| `room` | Text up to 80 characters, or `null`. |
| `remind_minutes` | Integer 0–120 minutes before the start, or `null` for no reminder. |

Archiving a subject does not archive its class times on the server; clients hide them, or archive
and push them themselves. Deleting the account removes them with the rest of the student's data.

### GET `/api/sync/counts`

`{ "tables": { "terms": { "live": 3, "total": 4 }, … } }` for every syncable table, scoped to the
account (public tables count every row).

### GET `/api/admin/sync/<table>`

Same query and response as the scoped pull, without the owner filter, for any registry table
including `feedback_reports`. Requires an account listed in `AUTH_ADMIN_UUIDS`; others get
`403 FORBIDDEN`.

### GET `/api/terms/<term_uuid>/summary`

Returns the term, every live subject with its standing, the term GWA, and the calculation basis.

- Subject grade = `midterm × midterm_weight + final_term × final_weight`, weights from the grade
  row when both are set, otherwise from the grading setup (0.40 / 0.60).
- A subject counts once both its midterm and final grades exist, whatever its `grade_status`
  (except `inc` and `drp`).
- A resolved INC fills only the period that was incomplete; the subject grade is then weighted as
  usual. Midterm 2.00 with the final INC resolved to 2.25 gives 2.00 × 0.4 + 2.25 × 0.6 = 2.15.
  When neither period had a grade, the resolved grade fills both.
- `reason` per subject: `completed` and `inc_resolved` are included in GWA; `in_progress`,
  `inc_pending`, `dropped`, `missing_grades`, and `no_grade` are excluded.
- GWA = Σ(rounded subject grade × units) ÷ Σ units over included subjects, rounded half-up to two
  decimals; `null` when nothing is included. `estimate: true` marks every result as a planning
  estimate.

### GET `/api/gwa`

`{ "cumulative": { gwa, unitsIncluded, subjectsIncluded, subjectsExcluded }, "terms": [ { termUuid, name, gwa, … } ] }`
across all live terms (archived-state terms included, deleted terms excluded).

### GET `/api/subjects/<subject_uuid>/target?target=2.00`

For a subject still in progress. `target` (optional) must be a supported passing grade.

- `required_final = (target − midterm × midterm_weight) ÷ final_weight`
- `toPass` and `toTarget`: `{ state: "reachable", requiredExact, requiredGrade, anyPassingGrade }`,
  `{ state: "unreachable", requiredExact, requiredGrade: null }` (needs better than 1.00), or
  `{ state: "insufficient", missing: ["midterm_grade"] }`.
- `requiredGrade` is the worst supported passing grade that still meets the target.
- `409 INVALID_STATE` for completed, INC, or dropped subjects.

### POST `/api/subject_grades/<grade_uuid>/resolve-inc`

Body `{ "grade": "2.00" }` (a supported grade). Only `grade_status = inc`. Resolves once:
repeating the same grade returns success; a different grade returns `409 INC_ALREADY_RESOLVED`.
The write is conditional on `inc_resolved_grade IS NULL`, so concurrent requests resolve it once.

### POST `/api/terms/<term_uuid>/set-current`

Clears the student's current term, then marks this one current (one current term per student).

### POST `/api/work_items/<work_uuid>/complete`

Tasks and deadlines complete anytime. Exams and quizzes only once `due_at` (or, date-only,
`due_date` in UTC) has passed; otherwise `409 EVENT_NOT_DUE`. Completing twice returns success;
cancelled items return `409 INVALID_STATE`.

### POST `/api/account/delete`

Body `{ "confirm": true }`; anything else is `400 VALIDATION_ERROR`. Deletes the student's Supabase
Auth user. The schema's `on_auth_user_deleted` trigger and the `student_profiles` cascade remove
every row the student owns (terms, subjects, grades, plans, work items, focus sessions, feedback) in
the same transaction. `404 NOT_FOUND` when the account is not a real Supabase user (development
stub tokens); `503` when Supabase cannot be reached, with nothing deleted. Clients must also clear
their local copy and sign out. Business logic system requirement 5.

### POST `/api/feedback`

Body: `report_uuid` (client uuid), `category` (`feedback` | `bug`), `title` (≤ 200),
`message` (≤ 2,000), `contact_email` (optional, ≤ 254). Guests allowed; a token attributes the
report. Repeating a `report_uuid` is accepted once. Reports are never readable through student
routes.

## 4. Limits

- Every request stays bounded for Vercel Hobby's 10-second limit: one page (≤ 100 rows), one
  batch (≤ 100 rows), or at most 1,000 rows read for a calculation.
- Supabase calls run over HTTP/1.1 behind a shared gate of 6; a dropped read is retried once,
  writes never.

## 5. Gaps and contradictions found in the specs

Recorded instead of guessed. Each needs a decision in `Analysis/business-logic-*.md` or the schema.

1. **Lab paths do not match this repository.** LE2 refers to `planning/business-logic.md`,
   `development/migration/`, and `design/` (access rules, API, database). The repository uses
   `Analysis/business-logic-v1.1.md` and `Design/db-schema/`, and duplicates the schema in a root
   `db-schema/` folder. There is no access-rules document; section 2 here fills that role.
2. **Resolved:** students sign in with Supabase Auth email one-time codes, and the API verifies the
   access token (copper-finch-api#13). Admins are still an `AUTH_ADMIN_UUIDS` list because the
   business logic names an admin role but no mechanism.
3. **`student_profiles.student_uuid` references `auth.users`.** Profiles for stub accounts that
   are not real Supabase users cannot be inserted (foreign key), unlike every other table.
4. **Grade rounding and GWA rules are not written down.** Business rule 5 asks for documented
   rounding and shared acceptance examples. The API rounds half-up to two decimals and averages
   rounded subject grades; whether a computed grade should snap to the nearest supported grade
   (e.g. 1.70 → 1.75) is undefined.
5. **"Grade-to-point rules" are undefined.** Rule 3 mentions them; on the 1.00–5.00 scale the API
   treats the grade itself as the point value.
6. **Resolved:** a subject counts once both grades exist, and a resolved INC fills only the
   missing period (Android baseline D5, D6; copper-finch-api#10).
7. **INC lapse and term-archive locking are undefined** (business rule 6). The API does not lapse
   INC to 5.00 and does not lock archived terms.
8. **Date-only exams compare in UTC** because the schema's check constraint does. Rule 7 says
   timed entries use the student's time zone; for Asia/Manila (UTC+8) a date-only exam becomes
   completable at 08:00 local time.
9. **Database check violations fail a whole push batch.** Orphans are isolated per row, but a
   row breaking a check constraint (exam completed early, bad enum) rejects the batch with 422,
   because PostgREST writes a batch atomically.
10. **Last-write-wins is checked in the API, not in SQL.** The design doc's conditional
    `ON CONFLICT … WHERE note.updated_at < EXCLUDED.updated_at` needs a Postgres function; via
    PostgREST the API reads then writes, so two simultaneous pushes of the same row can race.
11. **`target_grade_plans` stores computed results** (`current_grade`, `required_grade`,
    `result_state`) written by clients, while `/api/subjects/<uuid>/target` computes them on the
    server. Which one is authoritative is unspecified.
12. **Feedback abuse limits are unspecified.** There is no rate limit or spam control on
    `POST /api/feedback` in the business logic.
13. **Data API grants.** New Supabase projects do not grant table privileges automatically;
    `v1.0.1.sql` grants only `service_role`. If clients are ever meant to read Supabase directly
    (the RLS policies suggest so), `anon`/`authenticated` grants must be decided.
14. **A timed to-do's day depends on the device's time zone.** `work_items.end_date` must be after
    the due day, but the server can't know the zone a timed item was planned in, so it only
    rejects an `end_date` on or before the earliest day `due_at` falls on anywhere (UTC−12). The
    app checks the exact local day, and that a `length_minutes` to-do stays inside it.
