# Sorty audit

> **Out of date:** describes `main` at `4241c4e`. See [audit-2026-12-02.md](audit-2026-12-02.md).

Audit date: 2026-11-30. Code at commit `4241c4e` (branch `main`).

## Context for a new conversation

- **Scope so far:** goals were inferred from the app itself (welcome screen, chatbot how-to and score guide, Admin Console, Terms). The other files in `docs/` have **not** been read or compared with this audit. The user said they would provide more documentation to measure against.
- **Verification:** findings come from reading the code, closely for most of it and by skimming or searching some long files. The web build compiles, starts and serves its page, but the UI has not been clicked through. iOS and Android are untested. `flutter analyze` and `flutter test` have not been run.
- **Local setup:** Intel Mac, macOS 14.6.1, Xcode 16.2 (meets the Xcode requirement of Flutter 3.50.1). Flutter 3.50.1 is installed through Homebrew at `/usr/local/homebrew/bin/flutter`. No Android Studio or Android SDK was found.
- **Running on web:** `flutter run -d chrome --web-port=8090`. A copy started during the audit conversation was serving at http://localhost:8090 when this file was written; it may stop when that conversation ends.
- **Backend:** without emulators the app uses the **live** Firebase project `sorty-ec203`. At last check the `firebase` command and Java 21 were not yet available.
- **Working tree:** Flutter edited `analysis_options.yaml` automatically (uncommitted). `docs/` is untracked.

## Summary

**Sorty looks much more finished than it is. It can't currently give a real sorting recommendation.** In the Sort tab, every analyzed photo gets **Donate, condition 3, "Minor wear detected."** The app waits 1.5 seconds without examining the image ([sort_clothes.dart](../../lib/screens/sort_clothes.dart), lines 69-110). Only damage markers could change the result, and the screen can't add them.

**This is a regression.** Version `b4eab6a` had damage marking, a survey and a link to the results screen. The redesign in `4241c4e` removed those connections. The marking and results code is still in the repo; the survey screen is in git history.

## Done and undone

"Built" means connected in the code, not tested.

| Goal | Status | What's there |
|---|---|---|
| Sign-up, sign-in, logout | Built, gaps | No password reset or account deletion |
| Garment photos | Built for phones | Front, back and tag; video is treated as a photo; web support is doubtful |
| Damage marking and severity | Disconnected | [Dialog](../../lib/widgets/damage_marker_dialog.dart) is never opened |
| Survey | Removed from screen | Saves placeholder values; `thrifted` is always false |
| Recommendation | Placeholder | Always Donate |
| AI image assessment | Prototype only | Unreachable [test screen](../../lib/screens/ml_connect.dart) using sample photos |
| Price estimate | Missing | Decision rules always get 0; a separate prototype is unreachable |
| Saving results | Built, unreliable | See bugs 4-6 |
| History and impact stats | Partial | Uses saved records; impact is based on fixed multipliers |
| Drop-off locations | Partial | Hardcoded Vancouver list and map links; no true "nearby" search |
| Resale platforms | Partial | Static links; Sort never reaches them because nothing is rated Resell |
| Bundles | Partial | Groups history; "Add to My Bundles" adds nothing itself |
| Chatbot | Partial | Scripted keyword matching, not an AI model |
| Profile | Partial | Drops pronouns, location and fun facts; editing screen is unreachable |
| Avatar | Mock | Says "saved" but saves nothing |
| Mailing list | Mock | Thanks the user for subscribing, then discards the entry |
| Challenges and rewards | Mock | Tapping advances progress; nothing is saved |
| Community and events | Mock | Static content; "Share" and "See all" do nothing |
| Admin content | Half built | No user screen reads what it writes |
| Training dataset | Partial | Upload and export code exist; export is never called, and there is no training code |

### Misleading content

- **Statistics:** Home and Community show hardcoded user, sorting and event numbers.
- **Events:** the listed 2026 dates have passed, and the two lists disagree on some.
- **Points:** Profile calculates 50 per record; Challenges starts at a hardcoded 1,350.
- **Impact:** rejected records still count as water, CO₂ and weight saved.
- **Unverified:** the reward offers and business addresses haven't been checked.

## Fix before release

### Security

1. **Open data:** under the repo's rules, any signed-in user can read, change or delete all [database records](../../firestore.rules) and [photos](../../storage.rules). Deployed rules haven't been checked.
2. **Open admin screen:** Admin Console has no role check ([settings_screen.dart](../../lib/screens/settings/settings_screen.dart), lines 77-86).
3. **Committed keys:** restrict or remove the Maps key in the Android manifest. Revoke or replace the scraping-service key in [price_estimation.dart](../../lib/screens/price_estimation.dart).

### Bugs evident from the code

4. **Photo mix-ups:** parallel uploads share one temporary filename in [storage_service.dart](../../lib/services/storage_service.dart) (lines 59-64), so photos can overwrite each other.
5. **False save confirmation:** "Decision saved!" appears before uploading finishes, and records can save with images missing.
6. **Lost feedback:** "Not Right" replaces the recommendation with "Rejected" and doesn't ask why.
7. **Chatbot misfires:** it finds "hi" inside "clothing", so two of four starter questions return a greeting.
8. **Faulty decision rules:** even if reconnected, [the rules](../../lib/screens/result_screen.dart) can't recommend Resell. They also use scores up to 5, while other screens use 4.

### Still to test on phones

- **Android links:** external links may do nothing because required URL declarations are missing.
- **iPhone video:** recording will probably crash without microphone permission text.
- **History and Bundles:** they may appear empty on live Firebase if the required database index is missing.
- **Navigation:** Settings may stay visible after logout, and switching tabs will probably lose unsaved sorts or chats.

### Expected web limitations (not yet tested)

The app was written for phones. Photo previews and profile photo uploads will probably fail on web, and a sort may save with no images.

## Engineering readiness

- **Tests:** the only test is an outdated Flutter counter template. No CI configuration was found.
- **Android:** a hardcoded Linux Java path in [gradle.properties](../../android/gradle.properties) will likely break builds on macOS.
- **Store setup:** app IDs still use `com.example.sorty`, and Android releases use the debug signing key.
- **Repo:** build output is committed, `android/app/` is both tracked and ignored, and `pubspec.lock` is ignored. `http` isn't declared directly, and the README is boilerplate.
- **Outdated project notes:** `AGENTS.md` says `android/app/` isn't tracked and web builds fail. Both are outdated; the web build succeeded with Flutter 3.50.1.
- **Policies:** the Terms mention training use, but the Privacy Policy doesn't. Review that, its encryption and cookie claims, and the lack of in-app account deletion.

## Suggested order

1. **Protect data:** secure the rules, admin access and keys.
2. **Get a baseline:** run analysis and test on real devices.
3. **Restore sorting:** reconnect damage marking and the survey, then fix the rules and score scale.
4. **Make data reliable:** fix uploads and save errors, and keep both the recommendation and the user's response.
5. **Settle scope:** decide on AI assessment and pricing, then finish, label or hide mock features.

## Open questions for the requirements

- Are AI assessment and pricing required for launch?
- Which scoring rules and scale are correct?
- Are community, rewards and admin features in scope?
