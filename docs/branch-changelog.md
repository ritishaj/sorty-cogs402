# Changelog: everything on `PICOGS402_NEW`, and why

Covers all changes since the branch left `main` (`4241c4e`), up to 2 December 2026.

**Where reasons come from:** commit messages, [research-feature-plan.md](research-feature-plan.md), [sorty-review-and-change-plan.md](sorty-review-and-change-plan.md) and the 2 December "Proposed Changes" document. Where none records a reason, it says **not recorded** or gives the likely purpose, marked *(inferred)*.

**Codes:** T1–T5 are themes in the five-theme analysis; # is the to-do list; R/A are the review plan; PC is Proposed Changes.

## Contents

1. [Study build, 29 October to 9 November](#1-study-build-29-october-to-9-november)
2. [30 November to 2 December, committed](#2-30-november-to-2-december-committed)
3. [2 December, uncommitted: small changes](#3-2-december-uncommitted-small-changes)
4. [2 December, uncommitted: medium changes](#4-2-december-uncommitted-medium-changes)
5. [Other uncommitted changes](#5-other-uncommitted-changes)
6. [Effects on the study record](#6-effects-on-the-study-record)
7. [Limits and what is not done](#7-limits-and-what-is-not-done)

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

Item-level detail for 30 November is in [changelog.md](changelog.md).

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

## 3. 2 December, uncommitted: small changes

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

## 4. 2 December, uncommitted: medium changes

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

### 3 December, uncommitted: brand suggestions

| Change | Why | Main files |
|---|---|---|
| Brand list grew from about 30 to about 120 names (luxury, outdoor, sportswear, mid-range, fast fashion, Canadian chains), with common spellings such as "levis" or "tnf" | Your request; more items get a brand-based price instead of the default | `decision_service.dart` |
| The brand field suggests matching brands as you type; anything else typed is kept as entered | Your request; faster entry and consistent spelling | `sort_clothes.dart` |
| Tests for matching, suggestions and unknown brands | Cover the new behaviour | `test/` |
| "Why this decision" no longer splits a point after a full stop inside a brand name ("Dr. Martens", "RW&Co.") or a common abbreviation | "Dr." and "Martens" showed as separate points | `sort_result.dart` |

Prices for the new brands are rough estimates I chose, not checked figures. A brand priced above $20 is recommended for resale when undamaged, so these values change advice. An unknown brand is still treated like no brand.

### 3 December, uncommitted: equal box sizes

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

## 5. Other uncommitted changes

Five files under `ios/` move Google Maps from CocoaPods to Swift Package Manager. They were already modified before this work; **reason not recorded** (likely Flutter tooling, *inferred*). Not built or tested.

## 6. Effects on the study record

Report these when comparing data or builds.

- Participants did not use any of sections 3 and 4.
- Damage rules changed, so the same answers can now give different advice.
- Reject reasons are a new list, one per rejection, so they don't compare directly with earlier ones.
- A rejection can now carry a new label: `they_chose` may be filled and `status` may not be "rejected". Use `said_not_quite_right`. "Followed advice" is still "no".
- "Throw it out" is no longer an answer.

## 7. Limits and what is not done

- **Not checked on a phone or in a browser.** Location permission, the keyboard behaviour, the back gesture with the new tab navigation and the pop-up most need a real device.
- Distances are straight lines to approximate coordinates. There are **no opening hours**.
- Accepting already puts an item in the bag, so "Save to my bag for later" just closes the pop-up.
- Older items have no size or colour, so those filters hide them.
- Editing an item's type changes its impact estimate, not the advice.
- Sign-in screens have no tab bar.
- Still to do: change an option after accepting, claim handover and points, public profiles, chat, repair tutorials, AI descriptions, opening hours.
- **Warning:** `7b94586` pushed interview transcripts and coding files to the private repo. Check consent and ethics terms.
- The scraping key is still in git history; revoke it.
