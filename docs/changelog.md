# Sorty changelog: 30 November 2026

This covers every change to the app made on 30 November 2026, checked against the [to-do list](todo-list%20-%20corrected.md) (#1–#23, D1–D3) and the [five-theme analysis](thematic-analysis-2026-11-25%20-%205%20themes%20-%20corrected.md) (T1–T5). "R" and "A" numbers refer to the [review and change plan](sorty-review-and-change-plan.md).

**Baseline:** `2cc013b` (branch `PI_COGS402_OLD`), the last build before today.

**Branch:** `PICOGS402_NEW`. Today's work is in two parts:

| Part | State | What it is |
|---|---|---|
| A | Committed as `35134eb` | Wording, honesty, saving and navigation fixes, with tests |
| B | Uncommitted | Accessibility and visual polish |
| C | Uncommitted | Design borrowed from `develop` (Firebase kept), plus one crash fix |

## Contents

1. [Summary](#1-summary)
2. [To-do status](#2-to-do-status)
3. [Changes by theme](#3-changes-by-theme)
4. [Changes not on the to-do list](#4-changes-not-on-the-to-do-list)
5. [Open decisions D1–D3](#5-open-decisions-d1d3)
6. [Changes in detail](#6-changes-in-detail)
7. [Before release or testing](#7-before-release-or-testing)

---

## 1. Summary

- **To-dos:** 8 of 23 done, 2 partly done, 13 not started. Most of the progress is in Batch 1 (Result and Sort screens, T3).
- **Batch 2:** points and tab labels are done; impact explanations are partly done; real location, opening hours and the nearest stop haven't started.
- **Batch 3:** only the Community tab explanations (#19) are done. Claims, filters, goals, "Decide later" and "after drop-off" haven't started.
- **Beyond the to-dos:**
  - Fixes for honesty problems found in the review: unanswered damage, made-up distances, an unsourced figure.
  - Saving reliability.
  - Accessibility.
  - Community Tips and Events.
  - Four needs from plan section 10 that had no to-do: show-password control, DreamStill branding, events in Community and care tips.
- **Tests:** the app tests grew from 49 to 160, and all pass. Study export tests were added. The analyzer reports no errors.
- **Not checked:** I haven't run the app on a phone or deployed anything. These changes haven't been tested with participants, so the interview findings describe the baseline build, not this one.

## 2. To-do status

**Done** = built as the to-do describes. **Partly** = some of it is built. **Not started** = no change.

### Batch 1: Result and Sort screens (T3)

| # | To-do | Status | What changed | Part |
|---|---|---|---|---|
| 1 | Change the option later, without rescanning | Not started | | |
| 2 | One main button; other hand-overs grouped | Not started | Result still shows several hand-over buttons | |
| 3 | "Yes, donate it" / "Not quite right" | Not started | Still "ACCEPT: DONATE" / "REJECT" | |
| 4 | Clear next step after choosing | **Done** | "Sort another item" and "Back to Home" after accepting | A |
| 5 | "Why" under the recommendation, larger | **Done** | Larger text in A. In C it's a "Why this decision" card straight under the recommendation, one bullet point per reason | A, C |
| 6 | "3 out of 4" on the stars | **Done** | "3 out of 4 · Good" beside the stars | A |
| 7 | Clearer photo instructions; matching icons | **Done** | "Lay the item flat or hang it, show all of it, and use good light." All photo slots share one icon | A, C |
| 8 | Split the tear question into how many and how big | Not started | Tear still has one set of combined choices | |
| 9 | Keep what was typed when going back | Partly | Typed details were already kept. Scanning again now updates the same item instead of creating a duplicate | A |
| 10 | Pick materials from a list | **Done** | Material picker with "Don't know" and "Other"; typing still works | A |

### Batch 2: Routes, impact and points (T2, T4)

| # | To-do | Status | What changed | Part |
|---|---|---|---|---|
| 11 | Nearest matching stop under the recommendation | Not started | The map link is now a card ("Cotton spots on the map") but doesn't name a stop | |
| 12 | Opening hours on each stop | Not started | | |
| 13 | Map uses real location | Not started | Road routes on the trip map were begun and then stopped at your request. No code was written | |
| 14 | "How we calculated this", with source and comparison | Partly | "How we calculate this" box on Your impact, with formula, example and assumptions. Each estimate says "if the item is used again" and names its sources. No everyday comparison yet | A |
| 15 | Explain points | **Done** | "Points come only from QR check-ins and weekly goals…" on Home and in the clear-out bag | A |
| 16 | Text labels under the tab icons | **Done** | Labels on all five tabs, a highlight behind the selected tab and a person icon for Profile | A, B |

### Batch 3: Community and uncertainty (T5, T1)

| # | To-do | Status | What changed | Part |
|---|---|---|---|---|
| 17 | Pick-up code in My claims | Not started | | |
| 18 | Claims expire after 7 days | Not started | | |
| 19 | One-line explanations under the Community tabs | **Done** | One line under each tab. "Wanted nearby" became "Wanted" and wishlists are labelled as samples | A |
| 20 | Up for grabs filters; size on Sort | Not started | | |
| 21 | Goal of 1; "this season" | Not started | | |
| 22 | "Decide later" and "Keep: it means something to me" | Not started | | |
| 23 | "What happens after drop-off" | Not started | Still needs sourced facts | |

**Totals:** 8 done (#4, #5, #6, #7, #10, #15, #16, #19), 2 partly done (#9, #14), 13 not started.

## 3. Changes by theme

| Theme | To-dos it covers | Done today | Still open in this theme |
|---|---|---|---|
| **T1** Uncertainty about clothing's future makes people keep it | 22, 23 | Indirect only: honest condition rating, required damage answer | "Decide later", keepsakes, after drop-off, resale value |
| **T2** Known people and nearby routes make giving away easier | 11, 12, 13 | Made-up wishlist distances and "nearby" removed (A4); map link card on the result | Nearest stop, opening hours, real location, road routes |
| **T3** Clear guidance helps people choose and finish | 1–10, 16 | #4, #5, #6, #7, #10, #16; part of #9; "No damage" required (R1); details cards say what changes the advice | #1, #2, #3, #8; the Reject dead end |
| **T4** Visible results and practical rewards bring people back | 14, 15 | #15; part of #14; unsourced 10% claim removed (A6); impact on Home as three figures; Recent items on Home | Everyday comparisons, reward value, proof of what happened |
| **T5** People join exchanges when it feels safe, useful and optional | 17–20 | #19; finished items leave Up for grabs; Community Tips and Events, with posts reviewed before others see them | Claim handover (#17, #18), filters (#20), owner side of claims |

## 4. Changes not on the to-do list

### 4.1 Problems found in the review

| Problem | Fix | Part |
|---|---|---|
| **A1:** no damage answer was treated as "No damage", rated 4 of 4 | Damage answer required; new "No damage" option | A |
| **A2:** said details "help the decision" though only brand and damage do | Each details card says whether it changes the advice; result says photos aren't assessed | A, C |
| **A4:** fixed wishlist distances shown as real | Distances and "nearby" removed | A |
| **A5:** matching implied requirements were checked | "Matched by item type only. Material, condition and size aren't checked." | A |
| **A6:** fashion "10% of global emissions" with no source | Removed | A |
| Wishlist sheet promised notifications the app doesn't send | Now says the wishlist isn't used for matching yet | A |
| Hub pick-up said the owner drops it off, but the owner isn't told | Now says the demo doesn't notify the owner yet | A |
| Finished items stayed on Up for grabs (part of R13) | They leave the board; claims on them stay in My claims | A |

### 4.2 Needs from plan section 10 (no to-do)

| Need | Change | Part |
|---|---|---|
| Show-password control (P4) | Show/hide button on sign-in and sign-up | A |
| DreamStill branding (P6) | "Sorty by DreamStill" on the first screen; "Sorty" title on Home | A |
| Events in Community (P1, P4, P5) | Community **Events** tab: sample DreamStill swap, user-submitted events, "Add to calendar" | C |
| Care tips (P1, P8) | "Quick tip" banner on Home; Community **Tips** tab where users share tips | C |

### 4.3 Reliability

- A banner appears with **Retry** if the item, its photos or the choice didn't save. Reject only says "saved" once it has.
- Saves time out after 15 seconds and uploads after 60, instead of waiting forever.
- **Photo upload bug:** front and back photos could overwrite each other. Each upload now gets its own temporary file name.
- **Sign-in errors** are now plain messages, such as "Incorrect login credentials" or "Couldn't connect".
- **Home crash on web fixed:** "Stream has already been listened to". The points stream now allows more than one listener.
- **Community sheets crash fixed:** the share-tip and submit-event sheets crashed when closed. Found by the new tests; fixed before it shipped.

### 4.4 Study data

- The export no longer records the recommendation as the participant's choice when they never picked one. "Followed advice" is now yes, no or blank.
- A new `times_scanned` column, backed by a saved history of every scan of an item.
- Export tests run without Firebase.

### 4.5 Accessibility (Part B)

- Darker purple, grey, orange, green and decision colours, so text meets WCAG contrast (4.5:1).
- Tap targets at least 48 px, including the profile picture.
- Screen-reader labels on tabs, photo slots, shortcuts and the condition rating.
- Filled secondary buttons instead of outline-only ones.
- Tests check contrast, tap size, labels and layout on a 320 px phone.

### 4.6 Visual design from `develop` (Part C)

This copies the look of the `develop` branch while keeping Firebase, the app's colours and fonts, and its flow. The full comparison is in [ui-flow-comparison.md](ui-flow-comparison.md).

| Screen | Change |
|---|---|
| Sort | Three square photo slots (Front and Back required, Brand tag optional); details in separate cards |
| Result | Large recommendation card in the decision's colour, with photo, stars that pop in and the resale range; "Why this decision" card with "What you told us" labels; map link card |
| Home | Shortcuts (Map, My clothes, My bag, Rewards) in place of the map card; "Quick tip" banner; "Recent items" |
| Community | Items, Tips and Events tabs. Items holds the existing three tabs |
| Throughout | White cards with a soft shadow and outline; small tinted icon badges |

**Left out on purpose:** the "AI scanning" animation (the app doesn't read photos); confetti (it suggests the item is finished); results on the same page as the form; the raised Sort button; the chat tab; guest mode; dark mode; `main`'s typed-in community figures.

## 5. Open decisions D1–D3

| ID | Decision | Today |
|---|---|---|
| D1 | "It's always donate" | Part of option (a): the result says the advice comes from the brand and damage entered, and photos aren't assessed. The rules are unchanged, and the result doesn't yet say why Resell wasn't picked |
| D2 | Reminders on or off by default | Unchanged |
| D3 | Points without a QR code | Unchanged at 0. The points explanation now says only QR check-ins earn points |

## 6. Changes in detail

### Part A: committed (`35134eb`)

| Area | Files |
|---|---|
| Sort | `sort_clothes.dart`: "No damage" required, material picker, instructions, camera error messages, one record per item |
| Result | `sort_result.dart`, `sort_gateway.dart`, `sort_service.dart`: "Your result" heading, "3 out of 4", larger reason, retry banner, Back to Home, repair terms explained |
| Impact | `impact_service.dart`, `stats_screen.dart`, `my_sorts.dart`: "How we calculate this", estimate notes, 10% claim removed |
| Home and tabs | `home.dart`, `main_navigation.dart`: "Sorty" title, bag card near the top, tab labels, person icon |
| Community | `community.dart`, `demo_wishlists.dart`, `sort_record.dart`: tab explanations, sample labels, distances removed, finished items leave the board |
| Bag and points | `clear_out_bag.dart`, `rewards_service.dart`: points explanation |
| Sign-in | `sign_in.dart`, `sign_up.dart`, `auth_service.dart`, `start.dart`: show password, plain errors, branding |
| Photos | `storage_service.dart`: unique temporary file names |
| Study | `study/export_study_data.py` and its tests |
| Tests | `test/` and `tool/test_all.sh` |
| Repo | `.gitignore` now excludes `docs/` (participant data stays local) |

### Part B: uncommitted (accessibility and polish)

| Area | Files |
|---|---|
| Theme | `figma.dart`, `app_theme.dart`: darker colours, shared radius and shadow, filled secondary button, floating messages |
| Cards | New `widgets/tap_card.dart`: tappable cards with a shadow and arrow; section headings |
| Screens | Section headings and spacing on Home and Profile; secondary buttons on the bag, result and Home; screen-reader fixes |
| Tests | New `test/accessibility_test.dart` and `test/contrast_test.dart` |

### Part C: uncommitted (design from `develop`)

| Area | Files |
|---|---|
| Shared pieces | New `widgets/soft_ui.dart`: cards, icon badges, link cards, labels, entrance motion (off with reduced motion), section tabs |
| Sort, Result, Home | `sort_clothes.dart`, `sort_result.dart`, `home.dart` |
| Community | `community.dart`, new `screens/community_feed.dart`, new `services/community_posts.dart` |
| Rules | `firestore.rules`: `tips` and `events`. New posts are pending and visible only to their author until approved. Length limits; authors can delete their own posts |
| Crash fix | `rewards_service.dart` |
| Tests | 24 new tests: photo slots, result card, reason points, shortcuts, tip banner, Tips and Events, link checks, contrast, layout and accessibility for the new screens |

## 7. Before release or testing

1. **Deploy the Firestore rules:** `firebase deploy --only firestore:rules`. Until then, sharing tips and events fails with an error message.
2. **Choose someone to review posts.** Approve a post by setting its `status` to `approved` in the Firebase console.
3. **Check on a real phone.** Nothing today was run on a device. The screen previews used a stand-in font.
4. **Commit Parts B and C** when you're happy with them; they're mixed into the same files.
5. **For road routes (#13),** turn on the Routes API for the Maps key's Google Cloud project, and allow it on the key. A test request returned "access denied".
6. **For the write-up,** record which build each participant used. Report today's changes as design responses, not as tested features.
7. **This file isn't committed.** `docs/` is excluded by `.gitignore`.

---

## 8. 2 December 2026: small changes (uncommitted)

The sections above describe 30 November only. 1 December changes are listed in [audit-2026-12-02.md](audit-2026-12-02.md).

- **Consent:** "Leave it at a hub" lists the item publicly only if "Also show in Up for grabs" is switched on (off by default).
- **Damage rules:** severe damage mixed with another kind is no longer donated. Severe shrinkage is now recycled. This changes advice compared with the build participants used.
- **Sort:** photo instructions at the top, Scan now after the questions, one camera icon on all photo slots.
- **Result:** "Yes, … it" and "Not quite right"; map card removed; Home, Sort another item and See all items always shown.
- **Clear-out bag:** items first, then the plan; embedded map removed; "Add to your calendar".
- **Rewards:** clearer points explanation.
- **Community:** address and Get directions on Wanted listings.
- **Key:** scraping-service key removed from the code. It stays in git history, so it still needs revoking.

The full record for the whole branch, with reasons, including the 2 December medium changes, is in [branch-changelog.md](branch-changelog.md).
