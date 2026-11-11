   -- Load the synthetic CSVs made by python/generate_events.py
   CREATE OR REPLACE TABLE raw_users AS
   SELECT * FROM read_csv('data/users.csv');

   CREATE OR REPLACE TABLE raw_events AS
   SELECT * FROM read_csv('data/events.csv');  

