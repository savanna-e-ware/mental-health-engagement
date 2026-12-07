# A/B Test Plan: First-Session Reminder

*This is a fictional business scenario. The data is synthetic.*

## Hypothesis
New users who get a reminder after signing up are more likely to have a first
session within 7 days than users who don't.

## Who is in the test
All new users who sign up during the test period.

## Groups
- **Reminder (treatment):** gets one reminder 24 hours after sign-up, unless they
  have already had a first session.
- **No reminder (control):** gets no reminder.

## How users are split
Each user is randomly assigned at sign-up, 50/50, and stays in that group. Every
user is counted in the group they were assigned to, even if the reminder wasn't
sent because they had already had a first session.

## What counts as success
- **Primary metric:** activation rate, meaning the share of users with a first
  session within 7 days of sign-up.
- **Secondary metric:** week-4 retention.
- **Guardrail metric:** cancellation rate, to check the reminder doesn't push
  users away.

## Decision rule
Ship the reminder if activation is higher in the reminder group, the result is
statistically significant at the 95% confidence level, and cancellations are not
worse. The minimum difference worth acting on is an assumption of 2 percentage
points.

## Sanity checks
- The groups are about 50/50.
- Every user is in exactly one group.
- Every user has a full 7 days after sign-up to be counted.

## Results

Users signed up between 3 Aug and 27 Sep 2026; events run to 1 Nov 2026. Models:
`fct_ab_test_groups` (one row per user) and `fct_ab_test_result` (the test).

### Sanity checks
| Check | Result | Pass? |
|---|---|---|
| Split close to 50/50 | 2,514 reminder (50.3%) vs 2,486 no reminder | Yes |
| Every user in exactly one group | dbt tests `unique` and `accepted_values` pass | Yes |
| Full 7 days after sign-up | All 5,000 users have a complete window (last sign-up 27 Sep, data ends 1 Nov); none excluded | Yes |

### Primary metric: 7-day activation
| Group | Users | Activated in 7 days | Rate |
|---|---|---|---|
| Reminder | 2,514 | 1,133 | 45.1% |
| No reminder | 2,486 | 999 | 40.2% |

- **Difference:** +4.9 percentage points (a 12% relative increase)
- **z-score:** 3.49 (above 1.96, so significant at the 95% level; p < 0.001)
- **95% confidence interval for the difference:** +2.1 to +7.6 points

The whole interval is above zero, so the reminder raised activation. The lower end
(+2.1 points) is also just above the 2-point minimum worth acting on.

### Secondary metric: week-4 retention
| Group | Active in week 4 | Rate |
|---|---|---|
| Reminder | 558 | 22.2% |
| No reminder | 493 | 19.8% |

Week-4 retention is 2.4 points higher in the reminder group. This was not tested
for significance; it suggests the extra activations were not just one-off sessions.

### Guardrail: cancellations
| Group | Users who cancelled | Rate |
|---|---|---|
| Reminder | 931 | 37.0% |
| No reminder | 959 | 38.6% |

Cancellations are not worse with the reminder (slightly lower), so the guardrail holds.

### Was the sample big enough? (C5)
Inputs (Evan Miller's sample-size calculator): baseline rate 40.2%, minimum
detectable effect 2 points absolute, power 80%, significance 5%.

- **Needed to detect a 2-point lift:** about 9,455 users per group
- **Actual:** about 2,500 per group
- **What this sample can reliably detect:** a lift of about 3.9 points or more

So the test was too small to reliably detect the 2-point minimum set in the plan.
It still found a significant result because the real effect (about 5 points) was
bigger than that. Next time, size the test before launch: either run it about
4 times longer, or agree that only lifts of about 4 points or more matter.

### Decision
All three parts of the decision rule are met: activation is higher, the result is
significant at 95%, and cancellations are not worse. **Recommendation: ship the
reminder.**

### Limitations
- The data is synthetic, generated with a built-in reminder effect, so the result
  shows the method works rather than a real-world finding.
- Only one reminder version (timing, wording, channel) was tested.
- Week-4 retention and cancellations were compared but not tested for significance.
- The test was underpowered for the 2-point minimum (see above).
