# Getting New Users to Their First Session: Mental-Health App Engagement

*Fictional business scenario. All data is synthetic (see below).*

**Question:** Does a reminder get more new users of a mental-health therapy app to
their first session, and should the product team ship it?

**Answer:** Yes, ship it. The reminder raised 7-day activation from 40.2% to 45.1%
(+4.9 percentage points, significant at 95%) without raising cancellations.
Full write-up: [docs/recommendation.md](docs/recommendation.md).

**Tools:** SQL, dbt (dbt-duckdb), DuckDB, Python (data generator), Tableau / Excel charts

## The data (synthetic)
`python/generate_events.py`, written with Claude, creates 5,000 users who signed up
between 3 Aug and 27 Sep 2026, assigns them 50/50 to a reminder test, and simulates
sessions, messages and cancellations up to 1 Nov 2026, with a reminder effect built
in. A fixed seed gives the same data on every run. Events follow
[docs/tracking_plan.md](docs/tracking_plan.md).

## Approach
Raw CSVs are loaded into DuckDB, then modelled in dbt in three layers:

- **Staging:** `stg_users`, `stg_events` (clean names and types, one row per user or event)
- **Intermediate:** `int_user_first_session`, `int_user_weekly_activity`
- **Marts:** `fct_funnel`, `fct_cohort_retention`, `fct_ab_test_groups`, `fct_ab_test_result`

Every model has data tests (`unique`, `not_null`, `accepted_values`, `relationships`)
plus a custom test that every user is in exactly one test group. The A/B test
(rates, difference, z-score, 95% confidence interval, sample-ratio check) is
calculated entirely in SQL.

![dbt lineage graph](images/lineage.png)

## Findings
1. **The biggest drop is right at the start.** Only 48.3% of sign-ups ever have a
   first session; 29.0% are active in week 1 and 21.0% in week 4.

   ![Funnel](images/funnel.png)

2. **Retention settles after the first month.** Across the eight weekly sign-up
   cohorts, about 18–23% are still active in week 4 and 10–16% in week 8.

   ![Cohort retention](images/cohort_retention.png)

3. **The reminder works.** 45.1% of the reminder group had a first session within
   7 days, vs 40.2% without (+4.9 points; 95% CI +2.1 to +7.6). Cancellations
   were 37.0% vs 38.6%, so the guardrail held. Details:
   [docs/ab_test.md](docs/ab_test.md).

   ![A/B test result](images/ab_test.png)

## Documents
- [Business brief](docs/brief.md)
- [Tracking plan](docs/tracking_plan.md)
- [A/B test plan and results](docs/ab_test.md)
- [Recommendation for the product manager](docs/recommendation.md)
- [Test log](docs/test_log.md)
- [How I used AI](docs/how_i_used_ai.md)

## How to run
Needs Python 3, the DuckDB CLI and dbt-duckdb. From the project folder in Terminal:

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install dbt-duckdb
python3 python/generate_events.py          # writes data/users.csv and data/events.csv
duckdb engagement.duckdb < sql/01_load.sql # loads raw_users and raw_events
dbt build                                  # runs every model and test
```

The A/B test result is in `fct_ab_test_result`
(`duckdb engagement.duckdb -c "SELECT * FROM fct_ab_test_result"`).

## Limitations
The data is synthetic with a reminder effect built in, so this shows the method,
not a real-world result. Only one reminder version was tested, and the test was
sized to reliably detect lifts of about 4 points or more.
