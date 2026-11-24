-- Sanity checks for int_user_weekly_activity
-- Run these in the DuckDB UI after `dbt build` (dbt does not run files in analyses/)
-- Expected: 10,467 user-weeks | 2,417 active users | 21,852 activity events
--           weeks 0 to 12 | week-4 active users: reminder 558, no_reminder 493

-- 1. How many user-weeks? (one row per user per active week)
SELECT COUNT(*) AS total_rows
FROM int_user_weekly_activity;

-- 2. How many users were ever active? (same 2,417 as in int_user_first_session)
SELECT COUNT(DISTINCT user_id) AS active_users
FROM int_user_weekly_activity;

-- 3. Do all events add up? (2,417 first sessions + 8,169 sessions + 11,266 messages)
SELECT SUM(activity_events) AS total_activity_events
FROM int_user_weekly_activity;

-- 4. Which weeks after sign-up does the data cover?
SELECT
    MIN(week_number) AS first_week,
    MAX(week_number) AS last_week
FROM int_user_weekly_activity;

-- 5. Week-4 retention: users still active in week 4, by test group
--    reminder 558 / 2,514 = 22.2% | no_reminder 493 / 2,486 = 19.8%
SELECT
    test_group,
    COUNT(user_id) AS week_4_active_users
FROM int_user_weekly_activity
WHERE week_number = 4
GROUP BY test_group
ORDER BY week_4_active_users DESC;
