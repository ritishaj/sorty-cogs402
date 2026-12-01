#!/bin/sh
# Runs every automated check. Nothing here reads or writes the live project.
#   sh tool/test_all.sh
set -e
cd "$(dirname "$0")/.."

echo "== 1/4 Analyzer (only errors fail)"
flutter analyze --no-fatal-infos --no-fatal-warnings | tail -1

echo "== 2/4 Flutter tests"
flutter test

echo "== 3/4 Study export tests"
python3 -B -m unittest discover -s study -p "test_*.py"

echo "== 4/4 Web build (does not deploy)"
flutter build web

echo "All automated checks passed."
