"""Download every participant's Sorty data as spreadsheets (CSV).

Setup (once):
  1. pip3 install firebase-admin
  2. Firebase console -> Project settings -> Service accounts ->
     "Generate new private key". Copy .env.example to .env (in the sorty
     folder) and fill in the three values from the downloaded file.
     .env is git-ignored; never share or commit it.
     (Or keep the downloaded file as study/private/service-account.json.)

Run:   python3 study/export_study_data.py
For a readable timeline of one person's session, see session_log.py.

Makes, in study/private/export/:
  participants.csv  one row per participant: totals for every step
  items.csv         one row per item sorted: what Sorty said, what they did
  goals.csv         every clear-out goal (a week or a season): accepted, changed, stopped, reached
  coupons.csv       every coupon redeemed

Only accounts listed in study/private/participants.csv are exported, and
they are labelled P01, P02... instead of their Firebase IDs.
"""
import csv
import os
import re
from collections import defaultdict
from datetime import timedelta

import firebase_admin
from firebase_admin import credentials, firestore

HERE = os.path.dirname(__file__)
PRIVATE = os.path.join(HERE, "private")
OUT = os.path.join(PRIVATE, "export")

POINTS_CHECK_IN = 50  # same values as lib/services/rewards_service.dart
POINTS_GOAL = 100
POINTS_GOAL_OF_ONE = 25  # a goal of 1 earns less
SEASON_DAYS = 90  # same as ClearOutGoal in lib/models/app_user.dart


def goal_points(target):
    return POINTS_GOAL_OF_ONE if target <= 1 else POINTS_GOAL


def goal_days(period):
    return SEASON_DAYS if period == "season" else 7


def load_env(path):
    """Read KEY=value lines from .env into the environment (no extra library)."""
    if not os.path.exists(path):
        return
    for line in open(path):
        m = re.match(r"\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)\s*$", line)
        if m and not line.lstrip().startswith("#"):
            value = m.group(2).strip()
            if len(value) >= 2 and value[0] == value[-1] and value[0] in "'\"":
                value = value[1:-1]
            os.environ.setdefault(m.group(1), value)


def firebase_credentials():
    """From .env if filled in, otherwise a key file."""
    env = os.environ
    if env.get("FIREBASE_PRIVATE_KEY") and env.get("FIREBASE_CLIENT_EMAIL"):
        return credentials.Certificate({
            "type": "service_account",
            "project_id": env.get("FIREBASE_PROJECT_ID", "sorty-ec203"),
            "client_email": env["FIREBASE_CLIENT_EMAIL"],
            # .env keeps the key on one line with \n for each line break
            "private_key": env["FIREBASE_PRIVATE_KEY"].replace("\\n", "\n"),
            "token_uri": "https://oauth2.googleapis.com/token",
        })
    path = env.get("GOOGLE_APPLICATION_CREDENTIALS") or os.path.join(PRIVATE, "service-account.json")
    if not os.path.exists(path):
        raise SystemExit("No Firebase key found. Fill in .env (see .env.example) or save the key as study/private/service-account.json.")
    return credentials.Certificate(path)


def when(t):
    return t.isoformat(timespec="minutes") if t else ""


def chosen_option(d):
    """What the participant actually picked. Blank if they never picked."""
    return d.get("chosenDecision") or ""


def first_answer(d):
    """The item as first answered. Changing options later (My clothes →
    Change) saves the first answer in firstChoice; otherwise it is the item."""
    first = d.get("firstChoice")
    return {**d, **first} if first else d


def followed_advice(d):
    """'yes' or 'no', or blank when they haven't answered.

    Rejecting counts as not following. An accepted, kept or finished item
    counts only by the choice saved with it; Sorty's own recommendation is
    never filled in as if the participant had picked it. Judged on the first
    answer, so changing options later doesn't rewrite it.
    """
    d = first_answer(d)
    status = d.get("status")
    if d.get("rejected") or status == "rejected":
        return "no"
    chosen = chosen_option(d)
    if status not in ("accepted", "completed", "kept") or not chosen:
        return ""
    return "yes" if chosen == (d.get("recommendedDecision") or d.get("decision")) else "no"


def load_participants():
    with open(os.path.join(PRIVATE, "participants.csv")) as f:
        return {row["uid"]: row["id"] for row in csv.DictReader(f)}


def goals_from_history(history):
    """One goal per answer, with later changes applied (matches the app).
    Goals saved before seasons existed have no period, so they're a week."""
    goals = [dict(target=h.get("target", 5), started=h.get("at"), status=h.get("status"), changes=0, original=h.get("target", 5),
                  period=h.get("period") or "week")
             for h in history if h.get("status") not in ("changed", "cancelled") and h.get("at")]
    edits = sorted((h for h in history if h.get("status") in ("changed", "cancelled")), key=lambda h: h.get("at"))
    for e in edits:
        for g in goals:
            if g["status"] == "accepted" and e.get("goalStartedAt") and abs((g["started"] - e["goalStartedAt"]).total_seconds()) < 1:
                if e["status"] == "cancelled":
                    g["status"] = "cancelled"
                else:
                    g["target"] = e.get("target", g["target"])
                    g["changes"] += 1
    return goals


def main():
    load_env(os.path.join(HERE, "..", ".env"))
    firebase_admin.initialize_app(firebase_credentials())
    db = firestore.client()
    people = load_participants()
    os.makedirs(OUT, exist_ok=True)

    items, by_person = [], defaultdict(list)
    for doc in db.collection("sorts").stream():
        d = doc.to_dict()
        pid = people.get(d.get("userId"))
        if not pid:
            continue
        recommended = d.get("recommendedDecision") or d.get("decision")
        row = {
            "participant": pid,
            "item_id": doc.id,
            "sorted_at": when(d.get("createdAt")),
            "item_type": d.get("itemType", ""),
            "item_name": d.get("name", ""),
            "size": d.get("size", ""),
            "colour": d.get("colour", ""),
            "condition_score": d.get("conditionScore", ""),
            "resale_low": d.get("resaleLow", ""),
            "resale_high": d.get("resaleHigh", ""),
            "sorty_said": recommended,
            "why": d.get("recommendationReason", ""),
            "they_chose": chosen_option(d),
            "first_chose": chosen_option(first_answer(d)) if d.get("firstChoice") else "",
            "followed_advice": followed_advice(d),
            "times_changed": len(d.get("optionChanges", [])) or "",
            "last_changed_at": when(d["optionChanges"][-1].get("at")) if d.get("optionChanges") else "",
            "times_scanned": len(d.get("recommendationHistory", [])) or "",
            "status": d.get("status", ""),
            "said_not_quite_right": "yes" if d.get("rejected") or d.get("status") == "rejected" else "",
            "whats_off": d.get("rejectWhatsOff", ""),
            "keepsake": "yes" if d.get("keepsake") else "",
            "decide_by": when(d.get("decideBy")),
            "reject_reasons": "; ".join(d.get("rejectReasons", [])),
            "would_rather": d.get("rejectInstead", ""),
            "reject_note": d.get("rejectionFeedback", ""),
            "wishlist_choice": d.get("wishlistChoice", ""),
            "offered_direct": "yes" if d.get("offeredDirect") else "",
            "handover": d.get("handoverHub", ""),
            "listed_up_for_grabs": "yes" if d.get("listed") else "",
            "claimed_by": people.get(d.get("claimedBy"), "someone else" if d.get("claimedBy") else ""),
            "claim_cancelled_at": when(d.get("claimCancelledAt")),
            "planned_dropoff": when(d.get("plannedDropoffAt")),
            "finished_at": when(d.get("completedAt")),
            "finished_via": d.get("completedVia", ""),
            "checked_in_at": d.get("checkInLocation", ""),
            "deleted": "yes" if d.get("deleted") else "",
        }
        items.append(row)
        by_person[pid].append(d)

    goal_rows, coupon_rows, summary = [], [], []
    for uid, pid in sorted(people.items(), key=lambda p: p[1]):
        user = (db.collection("users").document(uid).get().to_dict()) or {}
        sorts = by_person.get(pid, [])
        checkins = [s for s in sorts if s.get("status") == "completed" and s.get("completedVia") == "qr" and s.get("completedAt")]

        goals = goals_from_history(user.get("clearOutGoalHistory", []))
        met = goal_bonus = 0
        for g in goals:
            done = sum(1 for s in checkins if g["started"] <= s["completedAt"] < g["started"] + timedelta(days=goal_days(g["period"])))
            reached = g["status"] == "accepted" and done >= g["target"]
            met += reached
            goal_bonus += goal_points(g["target"]) if reached else 0
            goal_rows.append({
                "participant": pid, "started": when(g["started"]), "period": g["period"], "answer": g["status"],
                "first_target": g["original"], "final_target": g["target"], "times_changed": g["changes"],
                "checked_in_in_period": done, "reached": "yes" if reached else "no",
            })

        coupons = user.get("redemptions", [])
        for c in coupons:
            coupon_rows.append({"participant": pid, "store": c.get("store"), "coupon": c.get("title"), "points": c.get("points"), "at": when(c.get("at"))})

        def count(f):
            return sum(1 for s in sorts if f(s))

        earned = len(checkins) * POINTS_CHECK_IN + goal_bonus
        spent = sum(c.get("points", 0) for c in coupons)
        summary.append({
            "participant": pid,
            "profile_type": user.get("profileType", ""),
            "items_sorted": len(sorts),
            "followed_advice": count(lambda s: followed_advice(s) == "yes"),
            "did_not_follow": count(lambda s: followed_advice(s) == "no"),
            "no_answer": count(lambda s: followed_advice(s) == ""),
            "picked_other_option": count(lambda s: s.get("chosenDecision") not in (None, s.get("recommendedDecision"))),
            "rejected": count(lambda s: s.get("rejected") or s.get("status") == "rejected"),
            "changed_option_later": count(lambda s: s.get("optionChanges")),
            "decide_later": count(lambda s: s.get("status") == "later"),
            "kept": count(lambda s: s.get("status") == "kept"),
            "still_to_do": count(lambda s: s.get("status") == "accepted"),
            "planned_a_day": count(lambda s: s.get("plannedDropoffAt")),
            "finished_qr": len(checkins),
            "finished_no_code": count(lambda s: s.get("status") == "completed" and s.get("completedVia") != "qr"),
            "offered_to_org": count(lambda s: s.get("wishlistChoice") == "offer"),
            "listed_up_for_grabs": count(lambda s: s.get("listed")),
            "deleted": count(lambda s: s.get("deleted")),
            "goals_said_yes": sum(1 for g in goals if g["status"] in ("accepted", "cancelled")),
            "goals_not_now": sum(1 for g in goals if g["status"] == "dismissed"),
            "goals_changed": sum(1 for g in goals if g["changes"]),
            "goals_stopped": sum(1 for g in goals if g["status"] == "cancelled"),
            "goals_reached": met,
            "points_earned": earned,
            "points_spent": spent,
            "coupons": len(coupons),
            "interested_in_event": "yes" if user.get("interestedEvents") else "",
        })

    for name, rows in [("participants", summary), ("items", items), ("goals", goal_rows), ("coupons", coupon_rows)]:
        path = os.path.join(OUT, f"{name}.csv")
        with open(path, "w", newline="") as f:
            if rows:
                w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
                w.writeheader()
                w.writerows(rows)
        print(f"{name}.csv: {len(rows)} rows")
    print(f"\nSaved to {OUT}")


if __name__ == "__main__":
    main()
