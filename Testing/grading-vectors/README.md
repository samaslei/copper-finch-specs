# Grading vectors

These are the acceptance cases for business rule 5. The API (`tests/grading_vectors/`) and the Android
app (`app/src/test/resources/grading-vectors/`) each keep a copy and must pass every case. This folder is
the source: change a rule here first, then copy the files to both repositories in the same change.

The cases use the default PH_STANDARD_1_5 setup (40/60 weights, passing grade 3.00) and only supported
grades (1.00–3.00 in steps of 0.25, and 5.00), except where a case names custom weights.

| File | Checks |
| --- | --- |
| `subject_grades.json` | Weighted subject grade, half-up rounding, INC pending and resolved. A resolved INC fills only the period that was incomplete (`*_resolved_from_inc`). |
| `needed_grades.json` | Target planner: `expected_required_grade` is the worst supported grade that still meets the target. |
| `gwa_calculations.json` | Unit-weighted GWA of rounded subject grades; DRP and pending INC excluded. |

Cases marked `"lapse": true` describe INC lapse to 5.00, which has no approved rule yet (Android baseline
D9). Android runs them with lapse switched on; the API skips them until the rule is approved.

Known difference not covered here: the exact required grade. The API reports the unrounded requirement
(`requiredExact`, 1.58 for midterm 2.00 and target 1.75), and the app reports the largest two-decimal grade
whose rounded result meets the target (1.59). Both give the same supported grade.
