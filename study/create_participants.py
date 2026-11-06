"""Create the study's participant logins (P01, P02, ...).

Run:   python3 study/create_participants.py 10
Makes: study/private/participants.csv  (ID, email, password, uid)

Each account is a normal email + password login on the Sorty Firebase
project, using a made-up email like p01@sorty-study.test, so no real names
or emails are stored in Firebase. Running it again skips accounts that
already exist. Keep the CSV private: it holds the passwords.
"""
import csv
import json
import os
import secrets
import sys
import urllib.error
import urllib.request

API_KEY = "AIzaSyDjqCCcqL4X4ltJTBz-xp-M6Ctl3pKSwvk"  # web key from lib/firebase_options.dart
DOMAIN = "sorty-study.test"
OUT = os.path.join(os.path.dirname(__file__), "private", "participants.csv")
WORDS = ["denim", "linen", "wool", "cotton", "button", "zipper", "pocket", "collar",
         "thread", "needle", "hanger", "closet", "sweater", "jacket", "scarf", "pleat"]


def password():
    # Easy to read out over a call, e.g. "wool-pocket-4821"
    return f"{secrets.choice(WORDS)}-{secrets.choice(WORDS)}-{secrets.randbelow(9000) + 1000}"


def sign_up(email, pw):
    url = f"https://identitytoolkit.googleapis.com/v1/accounts:signUp?key={API_KEY}"
    body = json.dumps({"email": email, "password": pw, "returnSecureToken": False}).encode()
    req = urllib.request.Request(url, body, {"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req) as r:
            return json.load(r)["localId"], None
    except urllib.error.HTTPError as e:
        return None, json.load(e)["error"]["message"]


def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 10
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    existing = {}
    if os.path.exists(OUT):
        with open(OUT) as f:
            existing = {row["id"]: row for row in csv.DictReader(f)}

    rows = []
    for i in range(1, n + 1):
        pid = f"P{i:02d}"
        if pid in existing:
            rows.append(existing[pid])
            continue
        email, pw = f"p{i:02d}@{DOMAIN}", password()
        uid, err = sign_up(email, pw)
        if err:
            print(f"{pid}: could not create {email} ({err})")
            continue
        rows.append({"id": pid, "email": email, "password": pw, "uid": uid})
        print(f"{pid}: created {email}")

    with open(OUT, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["id", "email", "password", "uid"])
        w.writeheader()
        w.writerows(rows)
    print(f"\nSaved {len(rows)} logins to {OUT}")


if __name__ == "__main__":
    main()
