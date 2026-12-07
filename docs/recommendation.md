# Recommendation: ship the first-session reminder

*Fictional business scenario. The data is synthetic.*

**Decision: ship the reminder to all new users.** It raised the share of users who
start using the app in their first week and it didn't push more people to cancel.

## Why
- **More users get started:** 45.1% of users with the reminder had a first session
  within 7 days, vs 40.2% without. That's about 5 more users out of every 100
  (+4.9 percentage points).
- **The result is reliable:** a gap this size is very unlikely to be random chance
  (significant at the 95% level). The true lift is probably between 2 and 8 points.
- **No harm to cancellations:** 37.0% of the reminder group cancelled vs 38.6%
  without, so the reminder doesn't drive people away.
- **Early sign it lasts:** 22.2% of the reminder group were still active in week 4,
  vs 19.7% without. This wasn't formally tested, so treat it as a promising sign
  rather than proof.

## Risks and limits
- **Synthetic data:** the data was generated with a reminder effect built in, so
  this shows the analysis method works, not how real users would respond.
- **Only one reminder was tested:** one message, sent once, 24 hours after sign-up.
  A different time, wording or channel could do better or worse.
- **Test size:** with about 2,500 users per group, the test could only reliably
  catch lifts of about 4 points or more. This lift was big enough to see; smaller
  effects in future tests could be missed.

## What to measure next
- **After rollout:** track 7-day activation and cancellations every week for the
  first month, to confirm the lift holds for all new users.
- **Next test:** try a different reminder time or wording, and plan the number of
  users needed before launch so a 2-point lift wouldn't be missed.
- **Longer term:** check whether the extra users are still active at week 8.
