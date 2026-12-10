# Proposal: INC lapse and finished-term locking

Status: **draft for team decision**. Nothing here is built yet. Once the team approves, rule 6 of
`business-logic-v1.1.md` is replaced by the approved text below, and the schema, API, web and Android
work listed at the end follows.

## Why this is needed

Business rule 6 says an INC stays pending until resolved, and that any lapse-to-5.00 or archive
locking must define **its trigger, the student notice, and the correction path** before release. The
product principle also says "the app does not silently convert an INC or alter historical results."

Today the three clients disagree (Android baseline D9):

| | INC lapse | Finished (archived) term |
| --- | --- | --- |
| Android | Built behind a switch, **off**: an INC becomes 5.00 as soon as any later term exists | Grades read-only; INC can still be resolved |
| API | None | Not locked |
| Web | None | Not locked |

The Android rule came from the older Akadi project. It has three problems:

1. **It's silent.** Creating next semester changes an old grade with no notice.
2. **It's too early.** Schools commonly allow a completion period, often up to one academic year,
   and they differ. Adding the next term doesn't mean the INC has expired.
3. **It needs term ordering the server doesn't have.** The server has free-text term names and
   optional dates, not a school year and semester (D11).

## Options

| | Trigger | Notice | Conversion | Fits rule 6? |
| --- | --- | --- | --- | --- |
| **A. Later term exists** (current Android) | A later, non-deleted term exists | None | Automatic | No: silent, too early, needs term ordering |
| **B. Deadline, automatic** | A completion deadline passes | Shown after it happened | Automatic | Partly: still converts without the student |
| **C. Deadline, student confirms** (recommended) | A completion deadline passes | A prompt on that subject and on Home | Only when the student chooses | Yes |
| **D. No lapse** | — | — | Never | Yes, but GWA stays optimistic forever |

## Recommendation: C, deadline with student confirmation

### Trigger

- Each INC has a **completion deadline** (a date).
- When the student marks a period INC, the app proposes a default deadline: **one year after the
  term's end date** (`terms.ends_on`), or one year after the day the INC was entered if the term has
  no end date. The student can change it any time, because schools differ (rule 2).
- The deadline passing changes nothing by itself. It only starts the notice.

### Notice

From the day after the deadline, the subject shows:

> **Your INC deadline passed on 12 Aug 2027.** If your school has recorded a 5.00, mark it here. If you
> completed the requirements, enter your grade.

The prompt offers three actions:

- **Enter my grade**: resolves the INC as today (the grade fills the incomplete period).
- **Mark as 5.00**: the subject counts as **5.00** in GWA and shows "INC lapsed to 5.00".
- **Move the deadline**: for an extension. The prompt returns when the new date passes.

Home lists subjects with a passed deadline under the standing card, so the prompt isn't missed.
Until the student chooses, the INC stays pending and **excluded** from GWA, exactly as now.

### Correction path

- A lapsed INC can still be **resolved** with the grade the school later releases, which replaces
  the 5.00. Schools do allow late completion.
- **Mark as 5.00** can be **undone** while no grade has been entered. The subject goes back to
  pending INC with its deadline.

### What 5.00 applies to

A lapsed INC makes the **subject grade** 5.00, not only the incomplete period. That's how a lapsed
INC appears on a school record. It differs on purpose from a resolution, where the grade fills only
the incomplete period (copper-finch-api#10).

## Finished-term locking

The behaviour Android already has, written down so the API and web can follow it:

- **Finish semester** sets `terms.state = 'archived'`. It's a separate thing from a soft delete
  (`archived_at`).
- In a finished term, subjects, units, weights and grades are **read-only**.
- **Still allowed** in a finished term: resolving an INC, the three lapse actions above, and
  changing an INC deadline.
- **Correction path:** **Reopen semester** sets `state` back to `active`. A finished term isn't
  permanent; it protects history from accidental edits. Android doesn't have Reopen yet.

## Data (schema v1.0.3)

Two columns on `subject_grades`, both nullable and only meaningful when `grade_status = 'inc'`:

| Column | Type | Meaning |
| --- | --- | --- |
| `inc_deadline` | `date` | Completion deadline. Null means no deadline set. |
| `inc_lapsed_at` | `timestamptz` | When the student chose **Mark as 5.00**. Null means not lapsed. |

These checks keep the rules in the database:

- `inc_lapsed_at` is only set when `grade_status = 'inc'`.
- A resolution clears the lapse. Once `inc_resolved_grade` is set, the resolution wins.

GWA reasons gain `inc_lapsed` (included, grade 5.00) beside `inc_pending` and `inc_resolved`.

## Acceptance cases

These go into `Testing/grading-vectors/` once approved, replacing the current `"lapse": true` cases:

| Case | Expected |
| --- | --- |
| INC, deadline not passed | Pending, excluded, no prompt |
| INC, deadline passed, no choice yet | Pending, excluded, prompt shown |
| INC, marked 5.00 | Subject 5.00, included, reason `inc_lapsed` |
| INC marked 5.00, then resolved to 2.25 (midterm 2.00, 40/60) | 2.15, reason `inc_resolved` |
| INC marked 5.00, then undone | Pending, excluded |
| A later term exists, deadline not passed | Pending (a later term alone never lapses) |

## Work after approval

| Repository | Change |
| --- | --- |
| specs | Replace rule 6 in `business-logic-v1.1.md`; add `v1.0.3.sql`; update the API reference and grading vectors |
| api | Registry columns; `inc_lapsed` in `logic/grading.py`; reopen allowed; archived-term write checks |
| android | Deadline field and prompt; Mark as 5.00 / Undo; Reopen semester; remove the later-term lapse switch; sync the two columns |
| web | Same rules as Android |

## Decisions needed

1. Option **C** (recommended), or A, B or D.
2. Default deadline: **one year after the term ends**, or a different default.
3. A lapse makes the **whole subject** 5.00 (recommended), or only the incomplete period.
4. Allow **Reopen semester** (recommended), or keep finished terms permanently locked.
