-- P1: rows and unique users in each table
SELECT COUNT(*) AS n_rows, COUNT(DISTINCT user_id) AS n_users FROM raw_events;
SELECT COUNT(*) AS n_rows, COUNT(DISTINCT user_id) AS n_users FROM raw_users;

--result: users 5,000 rows / 5,000 users; events 28,742 rows / 5,000 users

-- P2: date range of sign-ups and of events
     SELECT MIN(event_timestamp) AS first_event, MAX(event_timestamp) AS last_event FROM raw_events;
     SELECT MIN(signup_at) AS first_signup, MAX(signup_at) AS last_signup FROM raw_users;

--result: message 11,266 · session 8,169 · sign_up 5,000 · first_session 2,417 · cancel 1,890

-- P3: events per type
  SELECT event_type, COUNT(*) AS n
  FROM raw_events
  GROUP BY event_type
  ORDER BY n DESC;

-- result: message 11,266 · session 8,169 · sign_up 5,000 · first_session 2,417 · cancel 1,890


  -- P4: users per test group (should be about 50/50)
  SELECT test_group, COUNT(*) AS n_users
  FROM raw_users
  GROUP BY test_group;

  -- result: reminder 2,514 / no_reminder 2,486 (about 50/50, check passes)
  
   -- P5: events per user (min, average, max)
  WITH per_user AS (
    SELECT user_id, COUNT(*) AS n_events
    FROM raw_events
    GROUP BY user_id
  )
  SELECT MIN(n_events)            AS min_events,
         ROUND(AVG(n_events), 1)  AS avg_events,
         MAX(n_events)            AS max_events
  FROM per_user;
 
   -- result: min 1, avg 5.7, max 36 events per user
   
  -- P5b: users with only 1 event (signed up, then nothing).
    WITH per_user AS (
    SELECT user_id, COUNT(*) AS n_events
    FROM raw_events
    GROUP BY user_id
  )
  SELECT COUNT(user_id) AS users_one_event
  FROM per_user
  WHERE n_events = 1
  ;

   -- result: 1,695 users (34%) never did anything after signing up
  
    -- P6: duplicate events (same user, type and time)
  SELECT user_id, event_type, event_timestamp, COUNT(*) AS copies
  FROM raw_events
  GROUP BY user_id, event_type, event_timestamp
  HAVING copies > 1
  ORDER BY event_timestamp;

 -- result: 41 duplicate session/message events; remove in stg_events (Week 6)



   