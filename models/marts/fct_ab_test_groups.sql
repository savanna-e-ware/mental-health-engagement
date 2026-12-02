-- One row per user in the A/B test: test group, sign-up and first session times,
-- and the outcome (1 = first session within 7 days of sign-up, 0 = not)
-- Only users whose full 7-day window falls inside the data are kept

WITH users AS (
    SELECT user_id, test_group, signup_at, first_session_at, activated_7d
    FROM {{ ref('int_user_first_session') }}   -- already LEFT JOINed, so users with no session are kept with 0
),

data_end AS (
    SELECT MAX(event_at) AS max_event_at
    FROM {{ ref('stg_events') }}
)

SELECT
    u.user_id,
    u.test_group,
    u.signup_at,
    u.first_session_at,
    u.activated_7d
FROM users AS u
CROSS JOIN data_end AS d
WHERE u.signup_at + INTERVAL 7 DAY <= d.max_event_at   -- complete 7-day windows only
