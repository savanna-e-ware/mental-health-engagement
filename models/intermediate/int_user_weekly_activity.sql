WITH users AS (
    SELECT
        user_id,
        test_group,
        signup_at,
        DATE_TRUNC('week', signup_at) AS signup_week     -- the user's sign-up cohort (Monday of that week)
    FROM {{ ref('stg_users') }}
),

activity_events AS (
    SELECT user_id, event_type, event_at
    FROM {{ ref('stg_events') }}
    WHERE event_type IN ('first_session', 'session', 'message')
)

SELECT
    u.user_id,
    u.test_group,
    u.signup_week,
    DATE_DIFF('day', u.signup_at, a.event_at) // 7 AS week_number,
    COUNT(*) AS activity_events,
    SUM(CASE WHEN a.event_type IN ('first_session', 'session') THEN 1 ELSE 0 END) AS sessions,
    SUM(CASE WHEN a.event_type = 'message' THEN 1 ELSE 0 END) AS messages
FROM activity_events AS a
JOIN users AS u                 
    ON u.user_id = a.user_id
GROUP BY u.user_id, u.test_group, u.signup_week, week_number
