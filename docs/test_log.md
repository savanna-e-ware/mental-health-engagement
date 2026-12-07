# Test log

UAT-style checks run before shipping. Each scenario has steps and an expected
result. Anything that fails is logged as a GitHub issue, fixed and retested.

**Tester:** Savanna Ware · **Date:** ____ · **Environment:** fresh clone of the
public repo on macOS

## Scenarios

| # | Scenario | Steps | Expected result | Actual result | Pass? | Issue |
|---|---|---|---|---|---|---|
| 1 | Data generator runs on a fresh clone | Clone the repo to a new folder, run `python3 python/generate_events.py`, then `duckdb engagement.duckdb < sql/01_load.sql` | `data/users.csv` has 5,000 rows; `raw_users` and `raw_events` load with no errors | | | |
| 2 | dbt builds cleanly | In the fresh clone, run `dbt build` | All models build and all tests pass (0 errors, 0 warnings) | | | |
| 3 | Reported numbers match the data | Run `SELECT * FROM fct_ab_test_result` and `SELECT * FROM fct_funnel`; compare with `recommendation.md` and `README.md` | Activation 45.1% vs 40.2%, +4.9 points, CI +2.1 to +7.6; cancellations 37.0% vs 38.6%; week-4 retention matches in every document | | | |

## Defects found

| Issue | Found in | Description | Fix | Retest |
|---|---|---|---|---|
| | | | | |

## Sign-off
All scenarios passed on ____. Ready to ship.
