# Tracking Plan

*All data in this project is synthetic.*

| Event | When it's recorded | Properties | What it measures |
| --- | --- | --- | --- |
| sign_up | User creates an account | user_id, event_timestamp, test_group | Starting point of the funnel |
| first_session | User finishes their first therapy session | user_id, event_timestamp, test_group, channel | Activation: did they get started within 7 days? |
| session | User finishes any session after their first | user_id, event_timestamp, test_group, channel | Retention: is the user still active in later weeks? |
| message | User sends their therapist a message | user_id, event_timestamp, test_group, channel | Retention: counts as activity between sessions |
| cancel | User ends their subscription | user_id, event_timestamp, test_group | Drop-off: when users leave for good |