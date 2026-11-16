SELECT
    event_id,
    CAST(event_timestamp AS TIMESTAMP) AS event_at,
    CAST(event_timestamp AS DATE) AS event_date,
    user_id, 
    event_type, 
    test_group, 
    channel
FROM {{ source('raw', 'raw_events') }}