# Test log

UAT-style checks run before shipping. Each scenario has steps and an expected
result. Anything that fails is logged in the Defects table below, fixed and retested.

**Tester:** Savanna Ware · **Date:** 7 Dec 2026 · **Environment:** fresh clone of the
public repo on macOS

## Scenarios

| # | Scenario | Steps | Expected result | Actual result | Pass? | Issue |
|---|---|---|---|---|---|---|
| 1 | Data generator runs on a fresh clone | Clone the repo to a new folder, run `python3 python/generate_events.py`, then `duckdb engagement.duckdb < sql/01_load.sql` | `data/users.csv` has 5,000 rows; `raw_users` and `raw_events` load with no errors | 5,000 users and 28,742 events generated; both tables loaded with no errors | Pass | |
| 2 | dbt builds cleanly | In the fresh clone, run `dbt build` | All models build and all tests pass (0 errors, 0 warnings) | 8 models and 38 tests: PASS=46, WARN=0, ERROR=0 | Pass | |
| 3 | Reported numbers match the data | Run `SELECT * FROM fct_ab_test_result` and `SELECT * FROM fct_funnel`; compare with `recommendation.md` and `README.md` | Activation 45.1% vs 40.2%, +4.9 points, CI +2.1 to +7.6; cancellations 37.0% vs 38.6%; week-4 retention matches in every document | Activation, CI and z-score match. Week-4 retention did not: `fct_funnel` gives 19.8% (493 users) for no_reminder, but `ab_test.md` and `recommendation.md` said 19.7% (489) | Fail, then Pass after fix | D1 |

## Defects found

| Defect | Found in | Description | Fix | Retest |
|---|---|---|---|---|
| D1 | Scenario 3 | Week-4 retention in `ab_test.md` (559 / 489 users) didn't match `fct_funnel` (558 / 493). The docs figure came from an earlier query that counted full 24-hour periods from the exact sign-up time; the dbt model counts calendar days (`DATE_DIFF('day', ...)`). Both are reasonable, but the reports must match the model | Use the dbt model as the single source of truth: updated `ab_test.md` (558 / 22.2%, 493 / 19.8%, gap 2.4 points) and `recommendation.md` (19.8%) | Re-ran the comparison: all numbers in the docs match `fct_ab_test_result` and `fct_funnel`. Pass |

## Sign-off
All scenarios passed on 7 Dec 2026 (scenario 3 after fixing D1). Ready to ship.
