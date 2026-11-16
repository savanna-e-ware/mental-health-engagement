SELECT
    user_id,
    CAST(signup_at AS TIMESTAMP) AS signup_at,
    CAST(signup_at AS DATE) AS signup_date,
    test_group,
    platform
FROM {{ source('raw', 'raw_users') }}