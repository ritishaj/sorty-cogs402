"""Tests for the study export. Firebase is faked: nothing is read or written
online, and the CSV files go to a temporary folder.

Run:   python3 -m unittest discover -s study -p "test_*.py"
"""
import csv
import io
import os
import sys
import tempfile
import types
import unittest
from contextlib import redirect_stdout
from unittest import mock

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# Stand-ins, so the tests run without firebase-admin installed.
_fake = types.ModuleType("firebase_admin")
_fake.credentials = types.SimpleNamespace(Certificate=lambda *_: None)
_fake.firestore = types.SimpleNamespace(client=lambda: None)
_fake.initialize_app = lambda *_: None
sys.modules["firebase_admin"] = _fake

import export_study_data as export  # noqa: E402


def item(status=None, chosen=None, recommended="Donate", **extra):
    d = {"userId": "u1", "recommendedDecision": recommended, **extra}
    if status:
        d["status"] = status
    if chosen:
        d["chosenDecision"] = chosen
    return d


# (name, record, they_chose, followed_advice)
CASES = [
    ("accepted the advice", item("accepted", "Donate"), "Donate", "yes"),
    ("accepted something else", item("accepted", "Resell"), "Resell", "no"),
    ("finished the advice", item("completed", "Donate"), "Donate", "yes"),
    ("kept instead", item("kept", "Keep"), "Keep", "no"),
    ("rejected", item("rejected", rejectReasons=["Other"], rejectInstead="Resell"), "", "no"),
    ("never answered", item("suggested"), "", ""),
    ("said no, then relabelled", item("accepted", "Donate", rejected=True), "Donate", "no"),
    ("looked at drop-offs only", item("suggested", wishlistChoice="dropoff"), "", ""),
    ("old record with no choice saved", item("completed"), "", ""),
    ("old record with no status", item(), "", ""),
    # Changed later in My clothes: judged on the first answer.
    ("followed, then changed to Resell", item("accepted", "Resell", firstChoice={"status": "accepted", "chosenDecision": "Donate", "rejected": False},
                                               optionChanges=[{"at": None}]), "Resell", "yes"),
    ("picked Keep, then switched to the advice", item("accepted", "Donate", firstChoice={"status": "kept", "chosenDecision": "Keep", "rejected": False},
                                                       optionChanges=[{"at": None}, {"at": None}]), "Donate", "no"),
]


class Rules(unittest.TestCase):
    def test_each_case(self):
        for name, record, chose, followed in CASES:
            with self.subTest(name):
                self.assertEqual(export.chosen_option(record), chose)
                self.assertEqual(export.followed_advice(record), followed)


class Goals(unittest.TestCase):
    def test_season_goals_and_goal_of_one(self):
        from datetime import datetime
        start = datetime(2026, 12, 1)
        goals = export.goals_from_history([
            {"target": 1, "status": "accepted", "period": "season", "at": start},
            {"target": 3, "status": "accepted", "at": start},  # saved before seasons existed
        ])
        self.assertEqual([g["period"] for g in goals], ["season", "week"])
        self.assertEqual(export.goal_days("season"), 90)
        self.assertEqual(export.goal_days("week"), 7)
        self.assertEqual(export.goal_points(1), 25)
        self.assertEqual(export.goal_points(3), 100)


class _Doc:
    def __init__(self, id, data):
        self.id, self._data = id, data

    def to_dict(self):
        return self._data


class _Db:
    def __init__(self, sorts):
        self.sorts = sorts

    def collection(self, name):
        db = self

        class _Collection:
            def stream(self):
                return [_Doc(f"item{i}", d) for i, d in enumerate(db.sorts)]

            def document(self, _):
                return types.SimpleNamespace(get=lambda: _Doc("u1", {}))

        return _Collection()


class WholeExport(unittest.TestCase):
    def test_csv_files(self):
        sorts = [c[1] for c in CASES]
        sorts[0] = {**sorts[0], "recommendationHistory": [{}, {}]}
        with tempfile.TemporaryDirectory() as out, \
                mock.patch.object(export, "OUT", out), \
                mock.patch.object(export, "load_env", lambda *_: None), \
                mock.patch.object(export, "firebase_credentials", lambda: None), \
                mock.patch.object(export, "load_participants", lambda: {"u1": "P01"}), \
                mock.patch.object(export.firestore, "client", lambda: _Db(sorts)), \
                redirect_stdout(io.StringIO()):
            export.main()
            def rows(name):
                with open(os.path.join(out, name)) as f:
                    return list(csv.DictReader(f))

            items = rows("items.csv")
            person = rows("participants.csv")[0]
        self.assertEqual([r["followed_advice"] for r in items], [c[3] for c in CASES])
        self.assertEqual([r["they_chose"] for r in items], [c[2] for c in CASES])
        self.assertEqual(items[0]["times_scanned"], "2")
        self.assertEqual(items[1]["times_scanned"], "")
        self.assertEqual((person["followed_advice"], person["did_not_follow"], person["no_answer"]), ("3", "5", "4"))
        self.assertEqual([r["first_chose"] for r in items[-2:]], ["Donate", "Keep"])
        self.assertEqual([r["times_changed"] for r in items[-3:]], ["", "1", "2"])
        self.assertEqual(person["changed_option_later"], "2")


if __name__ == "__main__":
    unittest.main()
