"""
generate_events.py
------------------
Builds a SYNTHETIC event log for a fictional mental-health therapy app.
Nothing in it is real user data.

What it makes (in the project's data/ folder, which Git ignores):
  data/users.csv   one row per user:
                   user_id, signup_at, test_group, platform
  data/events.csv  one row per event:
                   event_id, user_id, event_type, event_timestamp,
                   test_group, channel

Event types follow docs/tracking_plan.md:
  sign_up, first_session, session, message, cancel

How to run (in Terminal, from the project folder):
  python3 python/generate_events.py

The same SEED gives the same data every time, so your numbers are
reproducible. Only the Python standard library is used (nothing to install).
"""

import csv
import random
from datetime import datetime, timedelta
from pathlib import Path


# ---------------------------------------------------------------
# 1. SETTINGS: the "story" of the data. Change a number, re-run.
# ---------------------------------------------------------------
SEED = 42                                  # fixed seed = same data every run
N_USERS = 5000                             # total sign-ups
SIGNUP_START = datetime(2026, 8, 3)        # first sign-up day (a Monday)
SIGNUP_WEEKS = 8                           # sign-ups spread over 8 weekly cohorts
DATA_END = datetime(2026, 11, 1, 23, 59, 59)  # nothing is recorded after this

# Share of users on each platform (saved as "channel" on their events)
PLATFORMS = {"ios": 0.50, "android": 0.35, "web": 0.15}

# Activation = a first session within 7 days of sign-up (docs/ab_test.md)
BASE_ACTIVATION = 0.40   # chance a user activates on their own, in BOTH groups
REMINDER_LIFT = 0.05     # extra activation in the reminder group (+5 points)
LATE_ACTIVATION = 0.10   # of the rest, chance of a first session on day 7-20
                         # (they start, but too late to count as activated)

# Retention after the first session, checked once a week
CHURN_WEEK_1 = 0.30      # chance of dropping out in the first week after starting
CHURN_LATER = 0.10       # chance of dropping out in any later week
WEEKLY_SESSION = 0.85    # chance an active user has a session in a given week
MESSAGES_PER_WEEK = [0, 0, 1, 1, 2, 3]   # one value picked at random each week

# Cancellations
CANCEL_IF_CHURN = 0.60          # an active user who drops out formally cancels
CANCEL_IF_NEVER_STARTED = 0.35  # a user who never had a session cancels (day 3-30)

# A realistic tracking bug: about 0.2% of session and message events are
# logged twice (same user, type and time, new event_id). Finding and removing
# these is a job for the staging model later.
DUPLICATE_RATE = 0.002

OUTPUT_DIR = Path(__file__).resolve().parent.parent / "data"


# ---------------------------------------------------------------
# 2. SMALL HELPERS
# ---------------------------------------------------------------
def hours_after(start, min_hours, max_hours):
    """A random moment between min_hours and max_hours after `start`."""
    return start + timedelta(hours=random.uniform(min_hours, max_hours))


def new_event(user, event_type, timestamp, with_channel=True):
    """One row of the event log, following the tracking plan."""
    return {
        "user_id": user["user_id"],
        "event_type": event_type,
        "event_timestamp": timestamp,
        "test_group": user["test_group"],
        # sign_up and cancel have no channel in the tracking plan
        "channel": user["platform"] if with_channel else "",
    }


# ---------------------------------------------------------------
# 3. USERS: who signs up, when, and which test group they are in
# ---------------------------------------------------------------
def make_user(number):
    signup_day = SIGNUP_START + timedelta(days=random.randrange(SIGNUP_WEEKS * 7))
    return {
        "user_id": f"u{number:05d}",                    # u00001, u00002, ...
        "signup_at": hours_after(signup_day, 0, 24),    # random time that day
        "test_group": random.choice(["reminder", "no_reminder"]),  # 50/50 split
        "platform": random.choices(list(PLATFORMS),
                                   weights=list(PLATFORMS.values()))[0],
    }


# ---------------------------------------------------------------
# 4. FIRST SESSION: does the user start, and when?
# ---------------------------------------------------------------
def first_session_time(user):
    """Returns when the first session happens, or None if it never does."""
    signup = user["signup_at"]
    roll = random.random()

    # a) Users who would start anyway (same chance in both groups).
    #    Most start in the first few days; day 0 is the most likely.
    if roll < BASE_ACTIVATION:
        day = random.choices(range(7), weights=[30, 25, 15, 10, 8, 7, 5])[0]
        return hours_after(signup, max(day * 24, 0.5), day * 24 + 24)
    # (If one of these is in the reminder group and starts within 24 hours,
    #  the reminder is never sent, but they still count in the reminder group.)

    # b) The reminder effect: extra users in the reminder group start
    #    after the reminder arrives (24 h) and before day 5.
    if user["test_group"] == "reminder" and roll < BASE_ACTIVATION + REMINDER_LIFT:
        return hours_after(signup, 24, 5 * 24)

    # c) Late starters: first session on day 7-20, so NOT activated
    if random.random() < LATE_ACTIVATION:
        return hours_after(signup, 7 * 24, 21 * 24)

    # d) Everyone else never has a session
    return None


# ---------------------------------------------------------------
# 5. WEEKS AFTER THE FIRST SESSION: sessions, messages, drop-off
# ---------------------------------------------------------------
def later_activity(user, first_at):
    events = []
    week = 1
    while True:
        week_start = first_at + timedelta(weeks=week - 1)
        if week_start > DATA_END:
            break

        # Does the user drop out this week?
        churn_chance = CHURN_WEEK_1 if week == 1 else CHURN_LATER
        if random.random() < churn_chance:
            if random.random() < CANCEL_IF_CHURN:
                events.append(new_event(user, "cancel",
                                        hours_after(week_start, 12, 7 * 24),
                                        with_channel=False))
            break  # a user who drops out does nothing more

        # Still active: maybe a session, plus a few messages
        if random.random() < WEEKLY_SESSION:
            events.append(new_event(user, "session",
                                    hours_after(week_start, 12, 7 * 24)))
        for _ in range(random.choice(MESSAGES_PER_WEEK)):
            events.append(new_event(user, "message",
                                    hours_after(week_start, 1, 7 * 24)))
        week += 1
    return events


# ---------------------------------------------------------------
# 6. PUT IT TOGETHER
# ---------------------------------------------------------------
def main():
    random.seed(SEED)
    users = [make_user(n) for n in range(1, N_USERS + 1)]

    events = []
    for user in users:
        events.append(new_event(user, "sign_up", user["signup_at"],
                                with_channel=False))
        first_at = first_session_time(user)
        if first_at is None:
            if random.random() < CANCEL_IF_NEVER_STARTED:
                events.append(new_event(user, "cancel",
                                        hours_after(user["signup_at"], 3 * 24, 30 * 24),
                                        with_channel=False))
        else:
            events.append(new_event(user, "first_session", first_at))
            events.extend(later_activity(user, first_at))

    # Nothing after the end of the data period
    events = [e for e in events if e["event_timestamp"] <= DATA_END]

    # The tracking bug: copy a few session/message events
    duplicates = [dict(e) for e in events
                  if e["event_type"] in ("session", "message")
                  and random.random() < DUPLICATE_RATE]
    events.extend(duplicates)

    # Sort by time and give every row its own id: e000001, e000002, ...
    events.sort(key=lambda e: (e["event_timestamp"], e["user_id"]))
    for i, e in enumerate(events, start=1):
        e["event_id"] = f"e{i:06d}"

    # ---- Save the two CSV files ----
    OUTPUT_DIR.mkdir(exist_ok=True)
    fmt = "%Y-%m-%d %H:%M:%S"

    with open(OUTPUT_DIR / "users.csv", "w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["user_id", "signup_at", "test_group", "platform"])
        for u in users:
            writer.writerow([u["user_id"], u["signup_at"].strftime(fmt),
                             u["test_group"], u["platform"]])

    with open(OUTPUT_DIR / "events.csv", "w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["event_id", "user_id", "event_type",
                         "event_timestamp", "test_group", "channel"])
        for e in events:
            writer.writerow([e["event_id"], e["user_id"], e["event_type"],
                             e["event_timestamp"].strftime(fmt),
                             e["test_group"], e["channel"]])

    # ---- Quick summary so you know it worked ----
    print(f"Saved {len(users):,} users and {len(events):,} events to {OUTPUT_DIR}")
    for event_type in ["sign_up", "first_session", "session", "message", "cancel"]:
        count = sum(1 for e in events if e["event_type"] == event_type)
        print(f"  {event_type:<14}{count:>8,}")


if __name__ == "__main__":
    main()
