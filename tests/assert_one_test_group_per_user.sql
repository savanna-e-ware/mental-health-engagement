-- Fails if any user's events carry more than one test group,
-- or a different test group from their sign-up record
SELECT
    e.user_id,
    COUNT(DISTINCT e.test_group) AS groups_in_events,
    MAX(e.test_group)            AS event_group,
    MAX(u.test_group)            AS signup_group
FROM {{ ref('stg_events') }} AS e
JOIN {{ ref('stg_users') }} AS u
  ON e.user_id = u.user_id
GROUP BY e.user_id
HAVING COUNT(DISTINCT e.test_group) > 1
    OR MAX(e.test_group) <> MAX(u.test_group)
