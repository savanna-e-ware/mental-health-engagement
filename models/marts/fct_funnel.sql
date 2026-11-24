-- C1: What share of sign-ups reach a first session, and what share are still active in week 4?
-- C2: Where is the biggest drop in the funnel?
-- One row per test group: how many users reach each step of the funnel

WITH users AS (
    SELECT user_id, test_group
    FROM {{ ref('stg_users') }}
),

first_sessions AS (
    SELECT user_id, first_session_at          -- NULL if the user never had a session
    FROM {{ ref('int_user_first_session') }}
),

weekly_flags AS (
    -- one row per active user: 1 if active in that week, 0 if not
    SELECT
        user_id,
        MAX(CASE WHEN week_number = 1 THEN 1 ELSE 0 END) AS active_week_1,
        MAX(CASE WHEN week_number = 4 THEN 1 ELSE 0 END) AS active_week_4
    FROM {{ ref('int_user_weekly_activity') }}
    GROUP BY user_id
)

SELECT
    u.test_group,
    COUNT(*)                 AS signups,
    COUNT(f.first_session_at) AS first_session_users,
    SUM(w.active_week_1)     AS week_1_active,
    SUM(w.active_week_4)     AS week_4_active,
    ROUND(100.0 * COUNT(f.first_session_at) / COUNT(*), 1) AS first_session_pct,
    ROUND(100.0 * SUM(w.active_week_1) / COUNT(*), 1)      AS week_1_active_pct,
    ROUND(100.0 * SUM(w.active_week_4) / COUNT(*), 1)      AS week_4_active_pct
FROM users AS u
LEFT JOIN first_sessions AS f
    ON u.user_id = f.user_id
LEFT JOIN weekly_flags AS w     
    ON u.user_id = w.user_id
GROUP BY u.test_group
