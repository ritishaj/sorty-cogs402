# Changelog: everything on `PICOGS402_NEW`, and why

Covers all changes since the branch left `main` (`4241c4e`), up to 3 December 2026.

**Where reasons come from:** commit messages, [research-feature-plan.md](research-feature-plan.md), [sorty-review-and-change-plan.md](sorty-review-and-change-plan.md) and the 2 December "Proposed Changes" document. Where none records a reason, it says **not recorded** or gives the likely purpose, marked *(inferred)*.

**Codes:** T1–T5 are themes in the five-theme analysis; # is the to-do list; R/A are the review plan; PC is Proposed Changes.

**Full mapped record:** [changelog.md](changelog.md) catalogues every change on the branch as `CH-001` to `CH-146`. Each is tied to the app's goals, themes and facets, research questions, barriers and techniques, to-dos, review items, Proposed Changes and participants, with indexes per code. [changelog-edges.csv](changelog-edges.csv) has the same links as rows, for building a relationship map.

## Contents

1. [Study build, 29 October to 9 November](#1-study-build-29-october-to-9-november)
2. [30 November to 2 December, committed](#2-30-november-to-2-december-committed)
3. [2 December: small changes (`ea09a34`)](#3-2-december-small-changes-ea09a34)
4. [2 December: medium changes (`ea09a34`)](#4-2-december-medium-changes-ea09a34)
5. [iOS project files (`ea09a34`)](#5-ios-project-files-ea09a34)
6. [3 December: large changes (`737efcf`)](#6-3-december-large-changes-737efcf)
7. [Effects on the study record](#7-effects-on-the-study-record)
8. [Limits and what is not done](#8-limits-and-what-is-not-done)

## 1. Study build, 29 October to 9 November

Participants used a build from this period. Which exact commit is unconfirmed.

### `dfe6e68` (29 Oct): remade from the Figma designs

| Change | Why |
|---|---|
| Restyled to the Figma frames; five tabs | Match the designs |
| Placeholder analysis replaced by a tested decision tree; Resell reachable again | The old result didn't depend on the item |
| Rules-based resale range | Give a price signal |
| Sort asks item type, brand, materials, damage and severity | Inputs for the rules and for impact |
| All options shown; accept or choose another; reject asks why | Study what people choose and why they disagree |
| Accepted items become to-dos; impact counts only when done | Study the gap between intending and doing |
| Impact figures from EU JRC and WRAP | Sourced estimates |
| My clothes, Community wishlists and Up for grabs, hub handover, map, share, profile types | Walk participants through destinations and exchange; hubs avoid meeting strangers |
| Choices saved per sort | Research data |
| Web support; iOS target 15 | Let participants use it in a browser |
| Removed the unused result screen and template test | Dead code |

### `d309749` (29 Oct, "v2")

Further work across the same screens, models, services, Figma images and iOS project files. **Reason not recorded.**

### `1251b6a`, `33cb33e` (29 Oct): documents

Research plan updated and roadmap added, to record what was built; reward-motivation citations removed (**reason not recorded**).

### `baa69ae` (29 Oct): clear-out journey and rewards

| Change | Why |
|---|---|
| Seasonal nudge and weekly goal | Prompt people to start (clear-outs happen at natural moments) |
| Result price and plain reason; "Keep & wear it" | Explain advice; allow keeping without counting impact |
| Clear-out bag, one-trip map, planned day, calendar, QR check-in | Reduce hassle and help people follow through |
| Points, coupons, badges, goals | Reward follow-through (self-report earned 20 points at this stage) |
| Impact and a swap event on Home | Visibility and motivation *(inferred)* |
| New fields, hosting config, QR codes page, tests | Record the data and run sessions |

### `afbf1ec` (5 Nov): study build

| Change | Why |
|---|---|
| Points from QR check-ins only; balance never negative | Stop points being farmed by tapping |
| Goal can be changed or stopped, and is logged | Flexibility, with a data trail *(inferred)* |
| Delete items; finished ones keep a bare record | Let people remove data without losing points |
| My claims with cancel; offer to one organisation with directions | Complete the community flow *(inferred)* |
| One-word check-in codes | Run sessions without posted QR codes |
| Admin console and QR page removed | Unneeded and open to anyone *(inferred)* |
| Firestore and storage rules | Participants see only their own data plus listed items |
| Study scripts; web photo fallback | Create logins and export data; blocked images |

### `f5c8bf0`, `eb1297d`, `2cc013b` (5–9 Nov)

| Change | Why |
|---|---|
| Front and back photos required | Damage is often on the back |
| Session log, `.env` support | Review sessions; keep keys out of git |
| Rules record who cancelled a claim | Study data |
| "Not now" leaves a "Set a goal" card | Let people change their mind that week |
| No-cache headers | Phones load new versions |
| Old HTML research plan removed | Outdated |

## 2. 30 November to 2 December, committed

Item-level detail, mapped to the research, is in [changelog.md](changelog.md) (CH-048 to CH-094).

| Commit | Change | Why |
|---|---|---|
| `1a86006` | Ignore `docs/` | Keep participant data local |
| `35134eb` | Damage answer required, with "No damage" | An unanswered question was rated "Excellent" (A1, R1) |
| `35134eb` | Material picker; photo instructions; camera errors | Participants didn't know fibres or how to photograph (#10, #7, T3) |
| `35134eb` | "Your result", "3 out of 4", larger reason, Back to Home, save retry | Nothing is done yet; clearer rating and next step (#4–#6); failed saves were silent |
| `35134eb` | One record per item on rescan; upload filename fix | Duplicate records; photos overwrote each other |
| `35134eb` | Fixed distances and the 10% claim removed; samples labelled | Made-up or unsourced information (A4–A6) |
| `35134eb` | Impact method, points explanation, tab labels, show password, plain errors, branding, tests | #14–#16, #19; participant requests |
| `71f108a` | Card design from `develop`; photo slots; result and reason cards | Modern look; make the reason visible (#5) |
| `71f108a` | Home shortcuts, care tips, recent items; Community Tips and Events with review | Care tips and events were requested; review before posts are public |
| `71f108a` | Contrast, tap size, screen-reader labels; two crash fixes | Accessibility and stability |
| `e9b38f4` | Community Hub, tip likes; most screens restyled; Analysis step; raised Sort button | Commit message: UI and layout changes, keeping flows. Specific reasons not recorded |
| `7f40761` | Fonts bundled, loading placeholders, fewer redraws | Faster start without layout jumps |
| `7b94586` | `docs/` committed and no longer ignored | **Reason not recorded.** See the warning in section 7 |

## 3. 2 December: small changes (`ea09a34`)

| Change | Why |
|---|---|
| "Leave it at a hub" lists publicly only if a switch (off) is turned on | It published the item and photo without saying so (R4) |
| Severe damage mixed with another type is no longer donated; severe shrinkage is recycled | Badly damaged items were advised for donation (A3) |
| Scraping-service key removed from code | Committed secret |
| Photo instructions at the top, including "ask a friend" | PC |
| Same camera icon on all photo slots | Consistency (#7) |
| Scan button after the questions, then pinned above the tab bar in all three states; hidden while typing | PC; your request that it stay in reach without covering the last card or a field |
| "Yes, … it" / "Not quite right" | Softer wording (PC, #3) |
| Map card removed from the result | Less is more (PC) |
| Home, Sort another item, See all items always shown, as three small tiles | A clear way out (PC, #4); your request for a modern, smaller look |
| Bag: items first, then plan; embedded map removed; "Add to your calendar" | PC |
| Clearer rewards wording | PC, #15 |
| Address and Get directions on Wanted listings | PC |
| Updated `AGENTS.md`, `changelog.md`, `main-comparison.md`, `sorty-audit.md`; added `audit-2026-12-02.md` | Out-of-date docs; record the audit |

## 4. 2 December: medium changes (`ea09a34`)

| Change | Why | Main files |
|---|---|---|
| Damage is two steps: yes/no, then kind and severity. Tears ask how many and how big separately | PC; participants mixed up count and size (#8) | `sort_clothes.dart` |
| Optional size and colour on Sort | Needed for Up for grabs filters (PC, #20) | `sort_clothes.dart`, `sort_data.dart`, `sort_service.dart` |
| Pop-up after "Yes": small Google map of the spot (and you, if location is on), nearest spot, address, distance, save for later, directions. Map added 3 Dec at your request. Later on 3 Dec: redesigned as a bottom sheet, with "Save to my bag for later" as the main button and "Get directions" as a secondary link, at your request | PC; know where to go at once (#11, T2) | `sort_result.dart` |
| "Not quite right": reason dropdown and "What will you do instead?", which becomes the item's label | PC; tell apart wrong option, wrong assessment and practical barriers; no dead end | `reject_reason_sheet.dart` |
| "Decide later", with a suggested date 30 days out and no reminder | Uncertainty leads to keeping (T1, #22); reminders need consent (D2) | `sort_result.dart` |
| "Keep" splits into wearing it or keepsake | Sentimental items need no prompt to wear (#22, R17) | `sort_result.dart` |
| "Rejected" filter removed; those items sit under All and To do | PC | `my_sorts.dart`, `home.dart` |
| Edit name, type, size and colour | PC: let people give items their own names | `my_sorts.dart`, `sort_record.dart` |
| Real location for map centre, nearest-first order, trip order and distances; works without permission | PC; distances weren't measured from the user (#13) | new `location_service.dart`, `map.dart`, `clear_out_bag.dart`, `community.dart` |
| Tab bar stays on pages opened from a tab; tapping the current tab returns to its start | PC | `main_navigation.dart`, `settings_screen.dart` |
| Search and type, size and colour filters in Up for grabs; colour on sample posts | PC, #20 | `community.dart`, `demo_wishlists.dart` |
| Deleting a finished item also removes its name | A name is personal detail | `sort_service.dart` |
| Export: new columns for name, size, colour, "not quite right", what's off, keepsake, decide-by; counts decide later | Keep research data complete | `export_study_data.py` |
| Tests updated and `test/m_changes_test.dart` added | Cover the new behaviour | `test/` |

### 3 December: brand suggestions (`ea09a34`)

| Change | Why | Main files |
|---|---|---|
| Brand list grew from about 30 to about 120 names (luxury, outdoor, sportswear, mid-range, fast fashion, Canadian chains), with common spellings such as "levis" or "tnf" | Your request; more items get a brand-based price instead of the default | `decision_service.dart` |
| The brand field suggests matching brands as you type; anything else typed is kept as entered | Your request; faster entry and consistent spelling | `sort_clothes.dart` |
| Tests for matching, suggestions and unknown brands | Cover the new behaviour | `test/` |
| "Why this decision" no longer splits a point after a full stop inside a brand name ("Dr. Martens", "RW&Co.") or a common abbreviation | "Dr." and "Martens" showed as separate points | `sort_result.dart` |

Prices for the new brands are rough estimates I chose, not checked figures. A brand priced above $20 is recommended for resale when undamaged, so these values change advice. An unknown brand is still treated like no brand.

### 3 December: equal box sizes (`ea09a34`)

Your request: boxes in the same row or list grew to different sizes when one's text wrapped onto more lines. Paddings, fonts and layout proportions are unchanged.

| Where | Change | Why |
|---|---|---|
| New `LinesText` widget | Text that always takes a set number of lines (2 by default); longer text ends in "…" | One box no longer grows taller than its neighbours |
| Home and Profile impact stats | Labels always take 2 lines; Profile's three stats align at the top | "kept out of landfill" wrapped, "CO₂e saved" didn't |
| Community banner stats | "Events coming up / Tips shared / Items up for grabs" → "Events / Tips / Free items", one line | Labels wrapped to 1 or 2 lines |
| Local initiatives cards | Descriptions shortened to similar lengths and fixed at 2 lines | One description took 3 lines |
| Home shortcuts | "Everything you sorted" → "All your items"; labels kept to one line | Was cut off with "…" while the others weren't |
| Rewards | Header labels one line; badge titles one line and descriptions always 2 lines | Badge content shifted between cards |
| Map list | Every spot has three lines: name, kind and distance, address | Rows with a distance or a long address were taller |
| Your impact rows | "(estimate, if reused)" → ", if reused"; one line each | Two rows wrapped on narrow phones |
| Link cards (Profile, Settings) | Title and subtitle one line; "Kg saved, hangers freed" | Rows had different heights |
| My clothes cards | Decision and status share the row without overflowing | "Undecided" + "Decide later" could overflow on narrow cards |

| Items → Wanted cards | Restacked top to bottom: icon, name and type in a header row; "Looking for" in a white block across the card; address, distance and a "Get directions" pill at the bottom. The button moves under the address on narrow phones | Your request: the icon sat centred in a tall left column, which looked wrong as cards grew with the address and directions |

Text cut off with "…" stays in full for screen readers. At very large text sizes, labels may be cut short instead of growing the box.

## 5. iOS project files (`ea09a34`)

Five files under `ios/` move Google Maps from CocoaPods to Swift Package Manager. They were already modified before this work; **reason not recorded** (likely Flutter tooling, *inferred*). Not built or tested.

## 6. 3 December: large changes (`737efcf`)

The four L items from the audit, built in the order you asked. AI descriptions and the Marketplace button (the fifth) are on hold at your request. New tests are in `test/l_changes_test.dart`.

### 6.1 Change what you'll do with an item

| Change | Why | Main files |
|---|---|---|
| "What you'll do" card on each item, with **Change**: another option, Keep (wearing it or keepsake) or Decide later. An item marked done without a check-in can go back to To do | PC, #1, #9: people change their minds after deciding | `my_sorts.dart`, new `item_change.dart` |
| **Locked** when checked in with a QR code, claimed by someone, or deleted, with the reason shown | Points only come from QR check-ins, so those items can't change and points already spent stay valid. A claimed item has someone waiting for it | `item_change.dart` |
| Sorty's recommendation never changes. The first answer is saved once in `firstChoice`; each change is added to `optionChanges` | Keep the study record of whether advice was followed | `item_change.dart`, `sort_record.dart` |
| Changing the destination clears the planned stop; Keep and Decide later take it off Up for grabs | The plan was for the old destination; kept items aren't on offer | `item_change.dart` |
| Export: `first_chose`, `times_changed`, `last_changed_at`, and `changed_option_later` per person. `followed_advice` uses the first answer | Changing later doesn't rewrite the original answer | `export_study_data.py` |

### 6.2 Up for grabs handover

| Change | Why | Main files |
|---|---|---|
| Claiming gives a 6-character **handover code** (no look-alike letters). The claim **lapses after 7 days** if not collected, and the item can be claimed again | PC, #17–#19: both confirm, a code, a 7-day expiry | new `claim_service.dart`, `community.dart` |
| **Owner notice**: a card at the top of Home and on the item: "Someone claimed your X. Leave it at {hub} by {date}", with the code. **"I've dropped it off"** and **"End claim"** | The owner wasn't told about claims before | `home.dart`, `my_sorts.dart` |
| **My claims** shows each claim's stage, code and next step: waiting for drop-off (Cancel claim), ready at the hub (**"I picked it up"**), picked up, or expired | Both people confirm; the claimer always knows what happens next | `community.dart` |
| "I picked it up" finishes the item for the owner (`completedVia: handover`), so it counts in their impact | Hand-overs were never finished before. They earn no points: that is a separate M change | `claim_service.dart` |
| The code is kept in `sorts/{id}/handover/code`, readable only by the owner and the claimer | Listed items can be read by everyone signed in | `claim_service.dart`, `firestore.rules` |
| Rules: someone else can only claim (when free or lapsed, expiry at most 7 days), cancel their own claim, or confirm pick-up after the drop-off | Each step can only be done by the right person | `firestore.rules` |
| Old claim methods removed from `sort_service.dart`; deleting an item also deletes its code | Replaced; no stray codes | `sort_service.dart` |

### 6.3 Public profiles

| Change | Why | Main files |
|---|---|---|
| **Opt-in** public profile on the Profile page, off by default: a display name (first name suggested), photo, profile type and an optional line "about". Never email or location | PC, #20: lister's photo, name and profile. Opt-in for privacy (T5) | new `profile_service.dart`, `public_profile.dart`, `profile_page.dart` |
| Up for grabs posts show the lister, or "A Sorty member" without a profile. Tapping opens their profile: about, "On Sorty since", counts of items up for grabs and handed over, and their items | PC: see everything one person lists | `community.dart`, `public_profile.dart` |
| Stored in `profiles/{uid}`: any signed-in user can read it; only the owner can write or delete it, with set fields and lengths | Separate from the private user document | `firestore.rules` |

### 6.4 Messages, with block and report

| Change | Why | Main files |
|---|---|---|
| **Message** on others' Up for grabs posts and on public profiles; **Message owner** in My claims; **Message them** on a claimed item | PC: chat between lister and claimer, to arrange the handover | `community.dart`, `public_profile.dart`, `my_sorts.dart` |
| **Messages** button with an unread count in the Community header (in place of the decorative group icon) and the Home header, opening an inbox. Added to Home at your request | Find replies from either page | `community.dart`, `home.dart`, new `chat.dart` |
| Account (profile picture) button removed from the Home and Community headers | Your request; the Profile tab in the tab bar does the same | `home.dart`, `community.dart` |
| Each chat has a safety note at the top: hand over at a hub, don't share address or phone, how to report or block | T5: participants valued not sharing addresses | `chat.dart` |
| **Block**: neither person can send; the blocker no longer sees the other's posts; the other isn't told why. Can be undone | Safety | `chat_service.dart`, `chat.dart` |
| **Report**: a required reason (5 options), an optional note, and "Also block them" (on by default). Saved to `reports`, which no participant can read | Reviewers need to hear about problems; reporters stay anonymous to the other person | `chat_service.dart`, `chat.dart` |
| Rules: only the two members read or write a chat; nobody can send while blocked; each person changes only their own read time and block | Privacy and safety | `firestore.rules` |

### 6.5 Accessibility fixes found on the way

| Change | Why | Main files |
|---|---|---|
| 9 buttons gave their screen-reader label no action: Home shortcuts, care tip, Hub share pill, event and initiative cards, Sort photo slots, tip like, profile photo, section tabs. Each now has the same action | A test showed that a label added with `excludeSemantics` drops the button's tap, so TalkBack users likely couldn't press them | `home.dart`, `community_hub.dart`, `sort_clothes.dart`, `community_feed.dart`, `profile_setup.dart`, `soft_ui.dart` |
| "Share a tip" pill (40 px) and the tip Like button (44 px) raised to 48 px | They were too small, which the tap-size check had missed because they had no action | `community_hub.dart`, `community_feed.dart` |
| New check in `accessibility_test.dart`: every button must be pressable with a screen reader. Chat, inbox, public profile, handover and change screens added to the accessibility and 320 px layout tests | Stop it happening again | `test/` |
| The item page's "Up for grabs" switch now shows its tap ripple | It sat on a coloured box with no Material behind it | `my_sorts.dart` |

### 6.6 Goal of 1, season goals, and an honest "working out" step

| Change | Why | Main files |
|---|---|---|
| The Home goal offers 1, 3, 5 or 10 things, and "This week" or "This season". A season goal lasts 90 days and the card shows when it ends. Rewards lists goals as "week from…" or "season from…" | To-do #21 (P2: "an option of just one thing"; seasonal clear-outs, EC-E4). 90 days is a design choice | `app_user.dart` (`ClearOutGoal.period`, `days`, `endsAt`), `home.dart`, `rewards_screen.dart`, `user_service.dart` |
| The goal card keeps the same height whichever period or number is picked: the question stays on one line (shrinking slightly on narrow phones rather than wrapping), and "A week is 7 days. A season is 3 months." is always shown | Your request: picking "This season" made the card taller by adding a line about 3 months | `home.dart` |
| A goal of 1 earns a 25-point bonus; other goals still earn 100 | Otherwise one check-in would earn 150 points (50 + 100), three times its usual value, every week (T4d proportionate rewards) | `rewards_service.dart` (`goalPoints`) |
| A dismissed nudge still hides for one week, whichever period was picked | "Not now" means not this week | `app_user.dart` |
| The step after Scan now is "Working out your result", says "From the damage and brand you entered. Photos aren’t assessed.", has no percentage and takes 0.9 s instead of 1.6 s | The "Analysis" heading and percentage implied the photos were examined (review A2; UI-flow S7). Kept rather than removed because you chose to add it on 1 December | `sort_clothes.dart` |
| My clothes: the clear-out bag card moved from the top to just above the tab bar, and stays there while the items scroll behind it, with a shadow. The grid leaves room under its last row | Your request; the bag stays in reach however far you scroll (T3d follow-through) | `my_sorts.dart`; `MySortsScreen` now takes a `records` stream so tests can show it |
| Export: goals are read with their period; the bonus follows the app; `goals.csv` gains `period` and renames `checked_in_that_week` to `checked_in_in_period`. Session log says "this season (3 months)" | Keep study data matching the app | `study/export_study_data.py`, `study/session_log.py` |
| Tests: season windows, goal targets and bonus, saved period, nudge hiding, the new step's wording, export goal helpers | Cover the new behaviour. The Home goal card itself isn't tested, because Home needs a signed-in user | `test/rewards_service_test.dart`, `test/sort_flow_test.dart`, `study/test_export_study_data.py` |

### 6.7 3 December, uncommitted: equal option tiles on the result

| Change | Why | Main files |
|---|---|---|
| The five option tiles on Your result are the same height. Each description is about two lines and always takes two; the impact line takes one. Repair's text went from about five lines to "Mend it with a tailor, or at a repair café where volunteers help." | Your request: the Repair tile was bloated, with uneven sizes and empty space. The fabric-shaver tip still shows under "Why this decision" when pilling is entered | `sort_result.dart` |
| The selected tile's padding is 1 px smaller to offset its thicker border | Selecting a tile no longer makes it 2 px taller | `sort_result.dart` |
| Test: all five tiles have the same height at 320 px | Stop it drifting | `test/layout_test.dart` |

## 7. Effects on the study record

Report these when comparing data or builds.

- Participants did not use any of sections 3, 4 and 6.
- Damage rules changed, so the same answers can now give different advice.
- Reject reasons are a new list, one per rejection, so they don't compare directly with earlier ones.
- A rejection can now carry a new label: `they_chose` may be filled and `status` may not be "rejected". Use `said_not_quite_right`. "Followed advice" is still "no".
- "Throw it out" is no longer an answer.
- Items can change after deciding (section 6.1). `status` and `chosenDecision` show the latest choice; `firstChoice` and `optionChanges` keep the first answer and each change. Use `followed_advice` (first answer) and `times_changed`.
- Items can now be finished by a handover (`finished_via` is "handover"), and claims can lapse.
- Goals can now be 1, and can last a season (90 days). Goals saved earlier have no `period` and are read as a week. A goal of 1 earns 25 points, not 100. In `goals.csv`, `checked_in_that_week` is now `checked_in_in_period`.
- The step after Scan now is shorter and worded differently from the build participants used (which had no such step at all).
- Chats, reports and public profiles are new data. The export doesn't include them. Check consent and ethics terms before collecting or analysing messages.

## 8. Limits and what is not done

- **Not checked on a phone or in a browser.** Location permission, the keyboard behaviour, the back gesture with the new tab navigation and the pop-up most need a real device.
- Distances are straight lines to approximate coordinates. There are **no opening hours**.
- Accepting already puts an item in the bag, so "Save to my bag for later" just closes the pop-up.
- Older items have no size or colour, so those filters hide them.
- Editing an item's type changes its impact estimate, not the advice.
- Sign-in screens have no tab bar.
- **The new Firestore rules (handover, profiles, chats, reports) are untested.** There is no Java on this machine, so the Firebase emulator couldn't run. Test them with the emulator, then deploy them, before anyone uses these features.
- No push notifications: owners see claims, and people see messages, only when they open the app.
- The handover rests on honesty: there is no server code, so the app can't prove a drop-off or pick-up. Handovers earn no points.
- Reports need a named reviewer who checks the `reports` collection in the Firebase console.
- A public profile copies the name, photo and type when saved; it doesn't update by itself when the main profile changes.
- Blocking works per chat; someone you blocked can still see your posts.
- Still to do: points for confirmed handovers (M), repair tutorials, opening hours. On hold: AI descriptions and the Marketplace button.
- **Warning:** `7b94586` pushed interview transcripts and coding files to the private repo. Check consent and ethics terms.
- The scraping key is still in git history; revoke it.
