"""A readable timeline of what one participant did in the app.

Run right after their session:
  python3 study/session_log.py P03
Makes: study/private/logs/P03.md  (also printed here)

Uses the same Firebase key as export_study_data.py (.env or
study/private/service-account.json). Items a participant deleted before
finishing them are gone from Firebase, so they don't show up here.
"""
import os
import sys

import firebase_admin
from firebase_admin import firestore

from export_study_data import HERE, PRIVATE, firebase_credentials, load_env, load_participants


def local(t):
    return t.astimezone() if t else None


def main():
    if len(sys.argv) < 2:
        raise SystemExit("Which participant? e.g.  python3 study/session_log.py P03")
    pid = sys.argv[1].upper()
    people = load_participants()
    uid = next((u for u, p in people.items() if p == pid), None)
    if not uid:
        raise SystemExit(f"{pid} isn't in study/private/participants.csv")

    load_env(os.path.join(HERE, "..", ".env"))
    firebase_admin.initialize_app(firebase_credentials())
    db = firestore.client()

    events = []  # (time, text)

    def add(t, text):
        if t:
            events.append((local(t), text))

    mine = [(d.id, d.to_dict()) for d in db.collection("sorts").where("userId", "==", uid).stream()]
    for n, (_, d) in enumerate(sorted(mine, key=lambda x: str(x[1].get("createdAt") or "")), start=1):
        name = f"Item {n} ({d.get('itemType') or 'item'})"
        said = d.get("recommendedDecision") or d.get("decision")
        chose = d.get("chosenDecision") or said
        price = f", resale ~${d['resaleLow']}–${d['resaleHigh']}" if d.get("resaleHigh") else ""
        add(d.get("createdAt"), f"**Sorted {name}.** Sorty said **{said}**{price}. Why: {d.get('recommendationReason') or '-'}")

        if d.get("rejectedAt") or d.get("status") == "rejected":
            reasons = "; ".join(d.get("rejectReasons", [])) or "no reason ticked"
            extra = f" Would rather: {d['rejectInstead']}." if d.get("rejectInstead") else ""
            note = f" Note: \"{d['rejectionFeedback']}\"" if d.get("rejectionFeedback") else ""
            add(d.get("rejectedAt") or d.get("createdAt"), f"Rejected {name}. Reasons: {reasons}.{extra}{note}")
        if d.get("keptAt"):
            add(d["keptAt"], f"Chose **Keep & wear it** for {name}.")
        if d.get("acceptedAt"):
            switched = f" (switched from {said})" if chose != said else ""
            add(d["acceptedAt"], f"Accepted {name}: **{chose}**{switched}.")
        if d.get("wishlistChoice") == "offer":
            how = "straight to" if d.get("offeredDirect") else "via hub"
            add(d.get("acceptedAt") or d.get("listedAt"), f"Offered {name} {how} {d.get('handoverHub')}.")
        elif d.get("wishlistChoice") == "dropoff":
            add(d.get("acceptedAt") or d.get("createdAt"), f"Chose the usual drop-off for {name}, not the organizations that wanted it.")
        if d.get("listedAt"):
            add(d["listedAt"], f"Listed {name} in Up for grabs.")
        if d.get("plannedAt"):
            day = local(d.get("plannedDropoffAt"))
            add(d["plannedAt"], f"Planned to drop off {name} on {day:%a %d %b, %H:%M}." if day else f"Planned a drop-off for {name}.")
        if d.get("completedAt"):
            via = f"checked in with code at {d.get('checkInLocation')}" if d.get("completedVia") == "qr" else "marked done without a code (no points)"
            add(d["completedAt"], f"Finished {name}: {via}.")
        if d.get("claimedAt") and d.get("claimedBy"):
            add(d["claimedAt"], f"{people.get(d['claimedBy'], 'Someone')} claimed {name}.")
        if d.get("deletedAt"):
            add(d["deletedAt"], f"Deleted {name} (after finishing it).")

    for doc in db.collection("sorts").where("claimedBy", "==", uid).stream():
        d = doc.to_dict()
        owner = people.get(d.get("userId"), "another user")
        add(d.get("claimedAt"), f"Claimed {owner}'s {d.get('itemType') or 'item'} for pick-up at {d.get('claimHub')}.")
    for doc in db.collection("sorts").where("claimCancelledBy", "==", uid).stream():
        d = doc.to_dict()
        owner = people.get(d.get("userId"), "another user")
        add(d.get("claimCancelledAt"), f"Cancelled their claim on {owner}'s {d.get('itemType') or 'item'}.")
    for _, d in mine:
        if d.get("claimCancelledAt"):
            who = people.get(d.get("claimCancelledBy"), "Someone")
            add(d["claimCancelledAt"], f"{who} cancelled their claim on this participant's {d.get('itemType') or 'item'}.")

    user = db.collection("users").document(uid).get().to_dict() or {}
    for h in user.get("clearOutGoalHistory", []):
        s = h.get("status")
        span = "this season (3 months)" if h.get("period") == "season" else "this week"
        text = {
            "accepted": f"Said **yes** to a goal: clear {h.get('target')} things {span}.",
            "dismissed": "Said **not now** to the clear-out goal.",
            "changed": f"Changed the goal from {h.get('from')} to {h.get('target')}.",
            "cancelled": "Stopped the goal.",
        }.get(s, f"Goal: {s}")
        add(h.get("at"), text)
    for c in user.get("redemptions", []):
        add(c.get("at"), f"Redeemed a coupon: {c.get('title')} at {c.get('store')} ({c.get('points')} pts).")

    events.sort(key=lambda e: e[0])
    lines = [f"# Session log: {pid}", ""]
    if user.get("interestedEvents"):
        lines += ["Tapped \"I'm interested\" on the swap event.", ""]
    day = None
    for t, text in events:
        if t.date() != day:
            day = t.date()
            lines += ["", f"## {t:%A %d %B %Y}", ""]
        lines.append(f"- **{t:%H:%M}** {text}")
    if not events:
        lines.append("Nothing recorded yet.")

    out_dir = os.path.join(PRIVATE, "logs")
    os.makedirs(out_dir, exist_ok=True)
    path = os.path.join(out_dir, f"{pid}.md")
    with open(path, "w") as f:
        f.write("\n".join(lines) + "\n")
    print("\n".join(lines))
    print(f"\nSaved to {path}")


if __name__ == "__main__":
    main()
