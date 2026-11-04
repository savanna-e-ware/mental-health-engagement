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
To be completed in Week 8.
