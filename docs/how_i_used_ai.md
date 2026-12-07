# How I used AI

I used Claude (Anthropic) as a tutor and assistant throughout this project. I ran
every query and model myself and checked the numbers against the outputs.

| Part of the project | What Claude did | How I checked it |
|---|---|---|
| Data generator (`python/generate_events.py`) | Wrote the script with me; walked me through each part until I could explain it | Ran it, then profiled the data in DuckDB (rows, users, date range, events per user) |
| dbt setup | Walked me through installing dbt-duckdb, `dbt init`, sources and the profile | `dbt build` runs and all tests pass |
| dbt models and tests | Explained each layer and gave query skeletons and hints | Wrote check queries in `analyses/` and compared row counts between models |
| A/B test statistics | Explained the z-score, confidence interval and sample size | Compared the SQL result with an online calculator |
| Write-ups | Drafted the recommendation, README, model descriptions and test log from my results | Checked every number against the dbt outputs (see `docs/test_log.md`) |

What I learned: building a layered dbt project with tests, designing and analysing
an A/B test in SQL, and turning results into a decision for a product manager.
