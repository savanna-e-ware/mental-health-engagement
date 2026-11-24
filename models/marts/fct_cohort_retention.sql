-- C3: What is weekly retention for each sign-up cohort?
-- One row per sign-up week x week after sign-up: cohort size, active users, retention %
-- Later cohorts have fewer weeks: the data ends on Nov 1, so their later weeks don't exist yet

WITH cohorts AS (
    -- how many users signed up in each week (the denominator)
    SELECT
        DATE_TRUNC('week', signup_at) AS signup_week,
        COUNT(*) AS cohort_size
    FROM {{ ref('stg_users') }}
    GROUP BY signup_week
),

activity AS (
    -- how many users from each cohort were active in each week (the numerator)
    SELECT
        signup_week,
        week_number,
        COUNT(*) AS active_users
    FROM {{ ref('int_user_weekly_activity') }}
    GROUP BY signup_week, week_number
)

SELECT
    c.signup_week,
    c.cohort_size,
    a.week_number,
    a.active_users,
    ROUND(100.0 * a.active_users / c.cohort_size, 1) AS retention_pct
FROM activity AS a
JOIN cohorts AS c
    ON c.signup_week = a.signup_week
