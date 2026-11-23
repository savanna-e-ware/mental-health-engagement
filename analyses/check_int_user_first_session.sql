-- Sanity checks for int_user_first_session
-- Run these in the DuckDB UI after `dbt build` (dbt does not run files in analyses/)
-- Expected: 5,000 rows | 2,417 users with a first session | 0 impossible rows
--           activation: no_reminder 40.2%, reminder 45.1%

SELECT COUNT(*) AS total_users
FROM int_user_first_session;

SELECT
    COUNT(*)                AS total_users,
    COUNT(first_session_at) AS users_with_first_session
FROM int_user_first_session;

SELECT COUNT(*) AS impossible_rows
FROM int_user_first_session
WHERE days_to_first_session < 0;

SELECT
    test_group,
    COUNT(*)                          AS users,
    SUM(activated_7d)                 AS activated,
    ROUND(AVG(activated_7d) * 100, 1) AS activation_rate_pct
FROM int_user_first_session
GROUP BY test_group
ORDER BY activated DESC;
