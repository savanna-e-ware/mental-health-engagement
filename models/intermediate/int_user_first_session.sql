-- One row per user: sign-up time, first session time (NULL if never),
-- and whether the first session happened within 7 days of sign-up

WITH users AS (
    SELECT user_id, test_group, signup_at
    FROM {{ ref('stg_users') }}
),

first_sessions AS (
    SELECT
        user_id,
        MIN(event_at) AS first_session_at
    FROM {{ ref('stg_events') }}
    WHERE event_type = 'first_session'
    GROUP BY user_id
)

SELECT
    u.user_id,
    u.test_group,
    u.signup_at,
    f.first_session_at,
    DATE_DIFF('day', u.signup_at, f.first_session_at) AS days_to_first_session,
    CASE
        WHEN f.first_session_at <= u.signup_at + INTERVAL 7 DAY THEN 1
        ELSE 0
    END AS activated_7d
FROM users AS u
LEFT JOIN first_sessions AS f   -- keeps users who never had a session (first_session_at = NULL)
    ON u.user_id = f.user_id
