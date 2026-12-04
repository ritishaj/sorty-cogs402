# Sorty: full review, to-do register and change plan

Date: 2026-11-30. Branch `PI_COGS402`, commit `2cc013b`. Planning only: no app code or existing document was changed.

## Contents

1. [Summary](#1-summary)
2. [Scope and limits](#2-scope-and-limits)
3. [App review](#3-app-review)
4. [Document review](#4-document-review)
5. [To-do register](#5-to-do-register)
6. [To-dos compared with the thematic analysis](#6-to-dos-compared-with-the-thematic-analysis)
7. [Research plan assumptions against the interviews](#7-research-plan-assumptions-against-the-interviews)
8. [Recommended changes](#8-recommended-changes)
9. [Order of work](#9-order-of-work)
10. [Needs with no matching to-do](#10-needs-with-no-matching-to-do)
11. [Decisions for you](#11-decisions-for-you)

---

## 1. Summary

The to-do list is a good base. Most of its 23 items point at real problems. It shouldn't be built exactly as written, for five reasons:

1. **It misses serious problems.** The app says "No damage" when the user never answered the damage question. Rejecting a recommendation is a dead end. A claimed item doesn't change the owner's drop-off route. "Leave it at a hub" also posts the item publicly.
2. **Some items wouldn't fix what the participant saw.** The FabCycle distance P6 questioned is typed into the code, so using real location (#13) won't change it. The input loss P6 described (#9) happens after accepting, and is really the editing problem (#1).
3. **Some evidence is overstated or wrong.** Theme 1 isn't the strongest theme by the report's own counts. Two ideas under "Not doing" came up more than once. One central trust finding rests on a misreading: P3 had entered the damage themselves.
4. **Some small items are bigger than they look.** A pick-up code (#17) needs a working handover. A goal of 1 (#21) would make the goal bonus easy to farm.
5. **Order matters.** Honesty and data problems should come before wording and layout.

## 2. Scope and limits

| Source | How it was reviewed |
|---|---|
| To-do list (4 screenshots, 2026-11-29) | Read in full |
| Thematic analysis, 5 themes | Findings and limitations read; appendices not read in full |
| Thematic analysis, 7 themes | Key findings, most of Themes 1–3 and part of the codebook |
| Interview transcripts | All eight walkthroughs and wrap-ups, and most background interviews |
| Focused / axial coding | Overview and group list only |
| Initial coding | Headings only |
| `research-feature-plan.md`, `full-roadmap.md`, `sorty-audit.md` | Read in full. Figma images not opened |
| App code | Study-flow screens, services, data and security rules read closely. Older screens only checked for whether they're reachable |

- **Tests:** all 49 pass.
- **Analyzer:** 12 errors, 6 warnings, 119 notes. All 12 errors come from `share_plus` and `mobile_scanner`, which are listed in `pubspec.yaml` but not downloaded on this machine. I didn't run `flutter pub get`.
- **Not done:** I didn't run the app, check the deployed Firebase rules or website, check store addresses or hours, or check the impact figures against WRAP or EU JRC.
- **Which build participants saw:** the last commit is dated 2026-11-09 and the dated interviews are 11–18 November. P1's date and the deployed build are unconfirmed. P2 had an old version for part of the session. The interviewer twice calls the scan button "Analyze with AI"; the code says "Scan now".
- **`sorty-audit.md` is out of date.** It describes `main` at `4241c4e`. On this branch, the always-Donate scan, open database rules, mock points and open admin screen it reports have been replaced or are no longer reachable. Its notes on keys and release setup weren't re-checked in full.

## 3. App review

### 3.1 What works in this branch

| Area | State |
|---|---|
| Sort | Front and back photos required; item type, brand, materials and damage entry |
| Recommendation | Rules-based on brand and damage, with reason, condition score and resale range for Resell |
| Choice | Resell, Donate, Recycle, Repair or Keep; recommended and chosen options both saved |
| Reject | Reasons, preferred alternative and note saved; original recommendation kept |
| Follow-through | Clear-out bag, trip map, planned day, Google Calendar link, QR or typed-code check-in, self-report |
| Rewards | Points from QR check-ins and goals, sample coupons, badges |
| Impact | Counted only for finished items |
| Community | Sample wishlists, real and sample listings, claims with cancel |
| Security | Users read only their own profile; sorts limited to owner, listed or claimed |

### 3.2 Problems found in the code

**Trust and honesty**

| ID | Problem | Where |
|---|---|---|
| A1 | If no damage chip is tapped, the app treats the item as undamaged: 4 of 4, "Excellent", "No damage". It can't tell "none" from "skipped". P5 saw this on a torn item: "that's wrong, because there is some damage." | [sort_clothes.dart:131](../../lib/screens/sort_clothes.dart#L131), [decision_service.dart:106](../../lib/services/decision_service.dart#L106) |
| A2 | Photos don't affect the result. Neither do item type or materials, although the screen says details are "Optional, but it helps the decision". Only brand and damage are used. Item type does affect wishlist matching and impact. | [decision_service.dart:93](../../lib/services/decision_service.dart#L93), [sort_clothes.dart:233](../../lib/screens/sort_clothes.dart#L233) |
| A3 | With exactly two damage types, one of each kind (cosmetic and structural), the result is forced to Donate whatever the severity. A severe stain plus a small tear gives **Donate** at 1 of 4. More than two tears plus a minor stain does too. Severe shrinkage alone also gives Donate at 1 of 4. | [decision_service.dart:119](../../lib/services/decision_service.dart#L119), [lines 175-186](../../lib/services/decision_service.dart#L175-L186) |
| A4 | Wishlist distances are fixed text ("2.6 km"), not calculated. | [demo_wishlists.dart](../../lib/data/demo_wishlists.dart) |
| A5 | Wishlist matching ignores material, condition and size. A 35% cotton tee matches "100% cotton"; a Repair item matches an organisation asking for "good condition". | [demo_wishlists.dart](../../lib/data/demo_wishlists.dart) (`matchWishlists`) |
| A6 | The impact page says the fashion industry is about 10% of global emissions, with no source. | [stats_screen.dart](../../lib/screens/settings/stats_screen.dart) |

**Flow and data**

| ID | Problem | Where |
|---|---|---|
| B1 | Reject closes the result. Choosing "What would you do instead? Resell" is recorded but doesn't move the item into that route or the bag. | [sort_result.dart:85](../../lib/screens/sort_result.dart#L85) |
| B2 | The chosen option can't be changed after accepting. The item page has no edit control. | [sort_result.dart:374](../../lib/screens/sort_result.dart#L374), [my_sorts.dart](../../lib/screens/my_sorts.dart) |
| B3 | A resale price is worked out only when Resell is recommended. Choosing Resell yourself gives no price. | [decision_service.dart:198](../../lib/services/decision_service.dart#L198) |
| B4 | Each scan saves a new record as soon as the result opens. Going back and rescanning leaves extra "suggested" records, which can inflate item counts in your data. | [sort_clothes.dart:163](../../lib/screens/sort_clothes.dart#L163), [sort_result.dart:50](../../lib/screens/sort_result.dart#L50) |
| B5 | "Leave it at a hub" also sets `listed: true`, putting the item and photo on Up for grabs. The sheet doesn't say so. | [sort_result.dart:128](../../lib/screens/sort_result.dart#L128) |
| B6 | A claim saves a pick-up hub, but the owner's trip uses a different field. The owner isn't prompted, and their route doesn't go to that hub. | [sort_service.dart](../../lib/services/sort_service.dart) (`claimListing`), [trip_service.dart:21](../../lib/services/trip_service.dart#L21) |
| B7 | Marking an item done doesn't remove it from Up for grabs. | [sort_service.dart](../../lib/services/sort_service.dart) (`completeItems`) |
| B8 | Claims on sample posts are held in memory only and are lost on reload. | [community.dart:91](../../lib/screens/community.dart#L91) |
| B9 | The calendar title always says "items", giving "1 items" (P5 noticed). | [clear_out_bag.dart](../../lib/screens/clear_out_bag.dart) (`_addReminder`) |

**Location**

| ID | Problem | Where |
|---|---|---|
| C1 | The map centres on a fixed Vancouver point and the trip is ordered from it. Real location isn't requested. | [map.dart](../../lib/screens/map.dart), [trip_service.dart:21](../../lib/services/trip_service.dart#L21) |
| C2 | Stops have no hours or accepted-item rules. Some addresses are only a street ("Victoria Dr", "Robson St"). P1 reported Value Village as permanently closed; it's still listed. Check this externally. | [demo_locations.dart](../../lib/data/demo_locations.dart) |
| C3 | P4 and P5 saw "This page can't load Google Maps", and P6 saw it load incorrectly. Not re-tested. Check the Maps key, billing and allowed websites. | [web/index.html](../../web/index.html) |

**Engineering, privacy and leftovers**

- **Listed items expose whole records.** Any signed-in user can read every field of a listed sort, including brand and any rejection note on it. Any signed-in user can also read stored sort photos ([firestore.rules](../../firestore.rules), [storage.rules](../../storage.rules)).
- **Points can be forged** by an owner editing their own record, and check-in codes are single guessable words. Acceptable for a supervised demo, not for release.
- **Mobile photo uploads can overwrite each other:** parallel uploads still share one temporary filename ([storage_service.dart](../../lib/services/storage_service.dart)). The web path avoids it.
- **Profile setup** still has a pronouns field that isn't saved, and links to the avatar screen.
- **Older screens** (challenges, chatbot, contact, events, ML test, bundles, resellers, price estimate, old profile, history) appear disconnected from the study flow. [price_estimation.dart](../../lib/screens/price_estimation.dart) still mentions an API key; confirm it was revoked.
- **Participant data:** the transcripts and coding files in `docs/` contain participant names. `docs/` files that are new are untracked but **not git-ignored**, so `git add -A` would commit them. The analysis says P2, P4 and P6 withdrew some passages before coding; I couldn't check that those are also gone from the transcript file.
- **`AGENTS.md`** still describes a stale test and web build failure; the tests pass now.

## 4. Document review

| Document | What it gives | Concern |
|---|---|---|
| Interview transcripts | Primary evidence, 8 participants | Cleaned, not verbatim; sessions differed |
| Initial and focused coding | 2,364 initial codes in 29 topic groups | Initial coding labels two participants "P5"; the first should be P4 |
| Thematic analysis, 7 themes | 274 codes | Separates plans, app usability, rewards and community |
| Thematic analysis, 5 themes | 272 codes | Used by the to-do numbering |
| To-do list | 23 changes, 3 decisions, exclusions | See section 6 |
| Research plan | What was built and why | Written before the interviews |
| Full roadmap | Technical design proposal | Partly superseded |

**Pick one analysis as canonical.** This plan uses the 5-theme version because the to-dos do. The 7-theme version is useful for planning because it keeps "clear app steps" and "small plans" separate.

### 4.1 Corrections to check before write-up

| # | Issue | Why it matters |
|---|---|---|
| E1 | Both analyses use P3's "It makes me trust the app more" to show trust because the app **detected** a real defect. In the transcript, P3 entered the seam damage before scanning. The app detected nothing. | A central Theme 3 claim needs rewording. At most, P3 believed the app had assessed the item. |
| E2 | The 7-theme version says **P2** missed the small "why". The quote is **P6's**; P3 also said the reason was small. | Misattribution. |
| E3 | The to-do list calls Theme 1 "the strongest theme". In the 5-theme table, Theme 3 has 95 codes, Theme 2 has 54, Theme 1 has 44. Four themes cover 8 of 8. Code counts aren't strength, but nothing there ranks Theme 1 first. | Don't prioritise on this basis. |
| E4 | To-do #21 says P6, P7 and P8 clear out seasonally. P6 (about yearly, or quarterly review) and P8 do say so. P7 **asked** what cadence was intended. P4 (twice a year) and P2 (seasonal, but also weekly) are relevant. | Fix the evidence column. |
| E5 | To-do #7 quotes "a little vague" for P3 and P4. The words are P4's. P3 asked for hanger and lighting guidance, and P6 asked about lighting and background. | The need holds. |
| E6 | "Not doing" says these ideas came up once each. In-app chat came from **P3 and P8**. Friend-only feeds came from **P1 and P8**. Doing trips or tasks with friends came from **P2, P5 and P8**. Ride credits (P2) and gift cards (P8) did come up once. | Theme 5 treats optional social features positively. It doesn't say participants reject them. |
| E7 | To-do #18 cites P8 for 7-day expiry. P8 asked for **a** time limit, and also a claim limit. Seven days appears in the roadmap (W5). | Label 7 days as a design choice. |
| E8 | The interviewer sometimes supplied the idea later reported as a response: told P1 the match was demand-based before P1 said they would go; prompted P3 with doubt about Value Village resale before P3 preferred a real user; proposed token exchange before P7 endorsed it. | Mark these as prompted. They're weaker evidence for Themes 2 and 5. |
| E9 | The interviewer told P5 a "70%" figure about where donations go and a 100-wears assumption, and told P7 an organisation had made the impact formulas. Both statements are assumed correct at the user's request (2026-11-30); they weren't independently verified. | P5's later doubt followed the 70% figure, so it's still prompted. P7 asked about calculations before hearing the organisation statement. Cite a source before presenting either claim as fact. |
| E10 | P8 is labelled with the same first name as this repo's git user. | If P8 is you or a project member, disclose it in researcher positionality and consider reporting findings with and without P8. |

Other limits: ratings exist for only P1, P2 and P8; sessions were guided walkthroughs with sample data; and the analysis was AI-assisted, which the report says needs checking against transcripts.

## 5. To-do register

Items are as shown in the screenshots.

### Batch 1: Result and Sort screens (labelled Theme 3)

| # | To-do | Cited evidence |
|---|---|---|
| 1 | Change the option later from the item page, without rescanning | P6 |
| 2 | One main button; hub, direct offer and usual drop-off under "Other ways to hand it over" | P6 |
| 3 | "ACCEPT: DONATE" / "REJECT" become "Yes, donate it" / "Not quite right" | P5 |
| 4 | "Back to Home" and "Sort another item" after choosing | P6, P7 |
| 5 | "Why" directly under the recommendation, larger | P6 |
| 6 | Show "3 out of 4" with the stars | P4 |
| 7 | Clearer photo instructions; matching icons | P3, P4 |
| 8 | Split the tear question into how many and how big | P4 |
| 9 | Keep what was typed if someone goes back | P6 |
| 10 | Pick materials from a list, with free text fallback | P3 |

### Batch 2: Routes, impact and points (labelled Themes 2 and 4)

| # | To-do | Cited evidence |
|---|---|---|
| 11 | Nearest matching drop-off spot under the recommendation, with distance | P4 |
| 12 | Opening hours on each stop | P1 |
| 13 | Map uses real location, asking permission first | P4, P6 |
| 14 | "How we calculated this" under each impact number, with source and everyday comparison | P2, P5, P6, P8 |
| 15 | Explain points: purpose and how to earn | P2, P6, P7 |
| 16 | Text labels under bottom tab icons | P6 |

### Batch 3: Community and uncertainty (labelled Themes 5 and 1)

| # | To-do | Cited evidence |
|---|---|---|
| 17 | Pick-up code in My claims | P2, P5 |
| 18 | Claims expire after 7 days | P8 |
| 19 | One-line explanations for Wanted nearby, Up for grabs, My claims | P7 |
| 20 | Up for grabs filters by type and size; add size to Sort | P3 |
| 21 | Goal of 1; "this season" as well as "this week" | P2, P6, P7, P8 |
| 22 | "Decide later" with 30-day reminder; "Keep: it means something to me" | P3, P5, P6, P7 |
| 23 | "What happens after drop-off" for each destination type. Needs sourced facts; otherwise mark "to confirm with DreamStill" | P4, P6, P7 |

### Open decisions

| ID | Question |
|---|---|
| D1 | "It's always donate": (a) add "Based on what you told us" and keep the rules, or (b) also suggest Resell for unknown brands in good condition? |
| D2 | Reminders: off and asked once, or on by default? |
| D3 | Done without QR: 0 points, or fewer (for example 20 instead of 50)? |

### Not doing

Direct meet-ups or chat, friends' feeds, ride credits, gift cards.

## 6. To-dos compared with the thematic analysis

### 6.1 Verdicts

**Keep:** build about as written. **Expand:** right direction, not enough. **Revise:** change the design. T numbers are 5-theme numbers.

| To-do | Theme | Evidence check | App today | Verdict | See |
|---|---|---|---|---|---|
| 1 Edit option | T3 editable guidance | Supported | Missing | Expand: price, reject path, cleanup | R3 |
| 2 One button | T3 too many actions | Supported | Several competing actions | Expand: public-listing consent | R4 |
| 3 Wording | T3 judgement and control | P5 only | As described | Expand: fix what reject does | R3 |
| 4 Next step | T3 clear next step | Supported | "Sort another item" and bag exist; no Home | Expand: one primary next step | R4 |
| 5 Why | T3 visible reasoning | Supported (also P3) | Already under result; small | Keep, size and emphasis only | R5 |
| 6 Stars | T3, T4 | Supported | No visible "of 4" on result | Expand: never rate unanswered damage | R1 |
| 7 Photos | T3 | Quote attribution (E5) | As described | Expand: camera fallback, layout | R6 |
| 8 Tears | T3 | Supported | Count and size mixed | Expand: rules and repair help | R2 |
| 9 Keep input | T3 | Supported, cause differs | Kept before accept; cleared after | Revise: merge with #1, stop duplicates | R3 |
| 10 Materials | T3 | Supported | Free text | Expand: "Don't know"; use it or say it's unused | R7 |
| 11 Nearest spot | T2 | Supported | Map card lower down | Keep, after #12 and #13 | R8 |
| 12 Hours | T2 | Supported | No hours | Expand: verify the whole stop list | R8 |
| 13 Location | T2 | Supported in part | Fixed start | Expand: fixed distances, map failure, outside Vancouver | R8, R9 |
| 14 Calculation | T4 credibility | Strongly supported | One-line sources and fine print | Expand: state assumptions | R10 |
| 15 Points | T4 clear requirements | Supported | Explained on Rewards page only | Keep, explain where first seen | R11 |
| 16 Tab labels | T3 | Supported | No visible labels | Expand: Profile uses a gear icon | R12 |
| 17 Code | T5 visible handoff | Supported | Handover incomplete | Revise: fix the loop first | R13 |
| 18 Expiry | T5 | Need yes, number no | No expiry | Keep as a design choice, with limit | R13 |
| 19 Explanations | T5, T2 | Supported (also P1, P2, P8) | Partial | Expand to result card | R14 |
| 20 Filters | T5 | P3 | No size on real items | Keep, lower priority | R15 |
| 21 Goals | T3 | E4 | 3, 5, 10; weekly | Revise: bonus and flexibility | R16 |
| 22 Decide later | T1 | Supported; reasons vary | Keep and sentimental reason exist | Expand: separate three needs | R17 |
| 23 After drop-off | T1, T2, T4 | Strongly supported | Missing | Keep, raise priority | R10 |

### 6.2 Coverage by theme

| Theme | Covered by | What the to-dos leave out |
|---|---|---|
| T1 Uncertainty leads to keeping | 22, 23 (also 6, 14) | Resale value (P8, P6, P3); condition certainty (P7, A1); future styling or repair (P1, P7) |
| T2 Known people and nearby routes | 11, 12, 13 | Closed or wrong stops; why a place is recommended (P1); travel time, walking and transit (P8); parking (P2); splitting trips (P4); one drop-off or pick-up (P6); friends (P2, P5, P8) |
| T3 Clear guidance | 1–10, 16 | Repair help (P1, P3); reject dead end; optional detail (P7); onboarding (P7, P5); optional reminders (P3, P6) |
| T4 Results and rewards | 14, 15 | Impact prominence and order (P4, P8); reward value and reachability (P5, P7, P8); proof of what happened (P5, P6) |
| T5 Safe, useful, optional community | 17–20 | Owner side of claims; consent to list; claim limit (P8); events in Community (P1, P4, P5); sort wishlists by distance (P4); relevant notifications (P4) |

Theme headings in the batches are approximate: #16 sits in "Themes 2 and 4" but is a Theme 3 usability need.

### 6.3 The three decisions

**D1: choose (a), with two additions.**
- Why Donate happens: an unknown brand is assigned $20, and Resell needs more than $20. An unknown brand can therefore never be recommended for resale.
- The interviews don't show that unknown-brand items resell, so (b) would add an unsupported rule. P4, P5 and P8 accepted donation for an unbranded or generic item.
- Add "Based on what you told us", but fix A1 first.
- Say why Resell wasn't picked (P6), and show a labelled rough price when someone chooses Resell (P6, P8).
- This doesn't fix A3, which is a rule fault.

**D2: opt-in, asked once when a day is picked.**
- P2 accepts reminders they request. P4 wants control. P3 rejects them. P6 says a calendar entry wouldn't decide whether they go. P7 is torn.
- P5 wants a follow-up if the day is missed. The in-app "Still in the bag" card already does this without a notification.
- Preferred channels differ: calendar (P4, P5), phone notification (P8), email (P2). The web demo offers only Google Calendar. P3 hit a sign-in wall.

**D3: keep 0, and make self-report clearly valid.**
- The question is framed "P3 vs P4", but P3 didn't ask for fewer points. P3 doesn't want points and prefers a button to a QR scan. P4 values points for verified action.
- Self-report already counts toward impact. P3 asked for such a button, apparently without noticing it, and put their zero impact down to not checking in by QR. Offer "I dropped it off" as an equal, visible choice, and state that impact counts either way and only QR earns points.
- Self-report doesn't move a QR-based weekly goal. Say so, or let goals count both and keep only points for QR.

## 7. Research plan assumptions against the interviews

These are patterns from eight people, not tests of effect.

| Assumption in `research-feature-plan.md` | What the interviews show | Status | To-dos |
|---|---|---|---|
| People don't know which option suits an item | P2, P3, P4, P7 describe or value help | Supported | 1, 5, 8 |
| A price motivates some people | P8 and P6 want market value; P2 would doubt donating a valuable item | Supported for some | 1, D1 |
| Seeing all options supports choice | P8 valued it; P6 wanted to switch | Supported, if editable | 1, 2 |
| Seasonal nudge and weekly goal prompt action | Seasons resonate for several; weekly cadence doesn't for P6 or P8; P5 likes weekly | Mixed | 21 |
| Day plus reminder closes the gap | Helps P1, P2, P4, P5, P8; burdens or doesn't sway P3, P6 | Mixed | 22, D2 |
| One trip reduces hassle | P1, P2 favour it; P4 may split; P6 dislikes multiple stops; P8 depends on distance; P7 is torn | Mixed | 11–13 |
| QR verifies follow-through | Most accept it if easy; P3 finds it a chore. Typed codes in sessions don't test real scanning | Partly | D3 |
| Sourced, specific impact is believable | Citations help P2; P5, P6 still question; P8 wants visuals | Not sufficient alone | 14, 23 |
| Verified-action rewards motivate | Positive for several; depends on value and effort; P3 not motivated | Mixed | 15, D3 |
| Organisation wishlists give items a specific home | Strong interest from P1, P3, P4, P8; wording confused several | Supported, partly prompted | 19, 23 |
| Hubs make community exchange safe | P2, P4, P5 respond well; P3 wants identity and chat for meet-ups | Partly | 17, 18 |
| Reject reasons reveal barriers | Collects data, but the user can't continue with their preference | Needs redesign | 1, 3 |
| Count impact only when done | P4 values it; P5 wants impact reviewed afterwards. The result screen still opens with "You did it!" | Supported | 3, 4, 14 |

**Participants' own assumption:** P5 expected the app to see damage, and P7 understood photos as sorting items automatically. It does neither (A2). Changes #5, #6 and #7 shouldn't reinforce that belief.

## 8. Recommended changes

Each change lists its to-dos, the need or assumption behind it, and how to tell it's done. Effort: **S** under a day, **M** 1–3 days, **L** more than 3. These are rough estimates for one developer.

### R1. Make the condition rating honest
- **To-dos:** 6, D1. **Fixes:** A1.
- **Need:** judging condition with confidence (T1; P7); accurate, believable advice (T3; P5).
- **Change:** require a damage answer, with an explicit "No damage". Show "3 out of 4" and the condition word. Add "Based on what you told us. Sorty doesn't assess the photos yet."
- **Done when:** a scan with no damage answer can't produce "No damage" or a rating.
- **Priority P0 · S**

### R2. Fix the damage questions and rules
- **To-dos:** 8, D1.
- **Need:** advice that matches the garment (T3; P3, P4, P7). Assumption that people need help knowing what suits an item.
- **Change:** ask tear count and size separately. Add "Loose thread". Fix the override in A3 so severe damage can't become Donate. Add one-line repair help: what a fabric shaver or repair café is, and when a DIY fix is enough (P1, P3). Location of damage (P4) and tutorials (P3) can wait.
- **Done when:** a written table of count × size × mixed damage is approved and each row has a test.
- **Priority P0 for A3, P1 for the rest · M**

### R3. One editable decision, with no dead end
- **To-dos:** 1, 3, 9, D1. **Fixes:** B1–B4.
- **Need:** change advice without rescanning (T3; P6); friendlier wording (P5); resale value (T1; P8, P6, P3).
- **Change:**
  - "Yes, donate it" and "I'd rather…". Choosing another option continues in that route; reasons are optional and saved.
  - Add "Change option" on the item page.
  - Show a rough price range for a chosen Resell, with its basis. Say why Resell wasn't recommended.
  - On a change, update or clear the planned stop, planned day, hub, offer and listing. Warn if it's claimed. Lock finished items.
  - Edit the same record instead of creating another. Keep `recommendedDecision` unchanged and log each choice change.
  - Replace "You did it!" with a heading that doesn't imply completion.
- **Done when:** a user can go Donate → Resell → Repair on one record, with a correct bag each time. The export still separates "disagreed" from "changed later".
- **Priority P0 · L**

### R4. One clear action and next step
- **To-dos:** 2, 4. **Fixes:** B5.
- **Need:** fewer, clearer actions (T3; P6, P7); control over participation (T5).
- **Change:** one primary button. Put other handovers under "Other ways to hand it over", each with a one-line description. Replace "usual drop-off". After choosing, show "View my drop-off plan" as primary, then "Sort another item" and "Back to Home". Make **public listing a separate, off-by-default choice** that says who will see the photo.
- **Done when:** no hand-over choice lists an item publicly without the user saying yes.
- **Priority P0 for consent, P1 for layout · M**

### R5. Make the reason easier to see
- **To-do:** 5.
- **Need:** visible reasoning (T3; P3, P6). The position is already right.
- **Change:** join the reason to the recommendation visually and enlarge it.
- **Done when:** it's readable without scrolling on a small phone.
- **Priority P1 · S**

### R6. Better photo step
- **To-do:** 7.
- **Need:** precise instructions (T3; P3, P4, P6); easy upload (P5).
- **Change:** "Show the whole item, flat or hung, in good light." Use one icon for both sides. Remove or tone down the duplicate lower add-photo button (P4). Collapse optional details (P7), but keep damage required (R1). Put "Scan" after the details (P1, P6). If the camera fails, point to "Choose from photos" (P5).
- **Done when:** tested with camera and library on the phone browsers you'll use.
- **Priority P1 · S–M**

### R7. Simpler materials
- **To-do:** 10.
- **Need:** people may not know fibre names or have a tag (T3; P3, P6, P8). Structured details are useful to some (P1, P2, P4).
- **Change:** common-materials picker plus "Don't know" and "Other". Change the "helps the decision" line, since materials don't affect it. Either use materials in wishlist matching or say "may not match: check their requirements" (A5). An optional notes or measurements field (P2) can wait.
- **Done when:** a user can finish without knowing the fibre, and no match implies an unmet requirement is met.
- **Priority P2 for picker, P1 for wording and matching · M**

### R8. Reliable, relevant destinations
- **To-dos:** 11, 12, 13.
- **Need:** a nearby, trusted, low-effort route (T2; P1, P4, P6, P8). Assumption that convenience drives follow-through.
- **Change, in order:**
  1. Fix and test map loading (C3).
  2. Verify every stop: open, address, hours, what it accepts, date checked. Mark samples as samples.
  3. Ask for location; if refused or unavailable, let the user enter an area.
  4. Calculate every distance, including wishlist ones (A4).
  5. Show the nearest suitable stop under the recommendation, with why it matches (P1, P4).
  6. If nothing is nearby, say the demo covers Vancouver only (P8 is in Toronto; P6 was in Surrey).
- **Done when:** no hard-coded distance remains, and an out-of-area user isn't told a Vancouver stop is nearby.
- **Priority P0 for 1, 2 and 4; P1 for the rest · L.** Verification takes manual work.

### R9. Let the trip fit the person
- **To-dos:** 11, 13.
- **Need:** manageable trips (T2; P4, P6, P7, P8). Tests the one-trip assumption.
- **Change:** show total distance and an external directions link with travel time. Allow different days per stop (P4). Offer "fewest stops" where one place accepts everything (P6). Real pick-up needs a partner, so keep it as a proposal. Parking and optimised routes can wait.
- **Done when:** two stops can have different dates.
- **Priority P2 · M**

### R10. Show what the numbers and destinations really mean
- **To-dos:** 14, 23.
- **Need:** credible outcomes (T1, T4; P4, P5, P6, P7, P8; P1 on sorting and export).
- **Change:**
  - For each figure show formula, source and assumption. For example, two tees: 2 × 0.21 kg × 1,600 L/kg = 672 L. This is the figure P6 didn't believe.
  - Say "estimated, if the item is reused". The app can't confirm reuse. State that repair counted as reuse is your own assumption.
  - Add comparisons only with a source (P8). Verify the WRAP and EU JRC values, and source or remove the 10% claim.
  - On Your impact, put estimated impact above the category breakdown (P4).
  - Per destination type: what usually happens, what's unknown, accepted items, whether single items are welcome (P8). Unsourced lines read "Not yet confirmed". Keep "to confirm with DreamStill" as an internal note.
- **Done when:** every number and outcome claim has a source or a visible "estimate" or "unconfirmed" label.
- **Priority P1 · M** (research time not included)

### R11. Explain points and completion
- **To-dos:** 15, D3.
- **Need:** clear, achievable rewards (T4; P2, P5, P6, P7, P8); QR as an extra chore (P3).
- **Change:** short explanation at the first QR or points mention, with the next reward and actions needed. Equal-weight "I dropped it off" path. State that rewards are samples, and remove or qualify "Show the code at the counter". A three-step intro (P7, P5) can follow. Don't change coupon values to settle a preference: P5 and P8 differ.
- **Done when:** a new participant can say what earns points and what counts as impact.
- **Priority P1 · S**

### R12. Understandable navigation and visible impact
- **To-do:** 16.
- **Need:** recognisable functions (T3; P6); findable impact and bag (T4; P2, P8).
- **Change:** label all five tabs; use a person icon for Profile; show a compact impact line near the top of Home. Keeping the tab bar on pushed pages (P4) is optional.
- **Done when:** in a quick check, new users find My clothes, the bag and impact unprompted.
- **Priority P1 · S**

### R13. Complete the claim handover
- **To-dos:** 17, 18. **Fixes:** B6–B8.
- **Need:** usable, safe handoff (T5; P2, P5, P8).
- **Change:**
  1. Show the owner that it was claimed; add it to their bag with the pick-up hub. Settle who chooses the hub; today the claimer does.
  2. States: listed → claimed → at hub → collected, plus cancelled and expired.
  3. Remove finished items from the board.
  4. Add the pick-up code and define who checks it. With no hub-side process, label it a demo.
  5. Expiry (7 days as a design choice), starting from when the item reaches the hub so the claimer isn't penalised for owner delay. Consider a claim limit (P8).
  6. Update Firestore rules and test them. Today only the claimer can release a claim.
  7. Keep sample posts clearly separate, or save their claims.
- **Done when:** two test accounts can finish a claim end to end, including cancel and expiry.
- **Priority P0 for 1–3 if participants will test claims; otherwise P2 · L**

### R14. Plain community labels
- **To-do:** 19.
- **Need:** understand direction of exchange (T5; P7) and what "wanted by" means (T2; P1, P2, P8).
- **Change:** "2 organisations want this type of item". Explain each tab. Say Up for grabs is free, isn't a swap, and uses a hub. Sort wishlists by distance after R8 (P4).
- **Done when:** a participant can explain all three tabs unaided.
- **Priority P1 · S**

### R15. Filters and size
- **To-do:** 20.
- **Need:** relevant listings (T5; P3).
- **Change:** optional size on Sort, with "Unknown"; filter by type and size; keep unfiltered browsing.
- **Done when:** real and sample items filter the same way.
- **Priority P2 · M**

### R16. Flexible goals without easy bonuses
- **To-do:** 21.
- **Need:** low-pressure, personal cadence (T3; P2, P3, P5, P6, P8; P7's cadence question; P4 on "switch").
- **Change:** goals of 1, 3, 5, 10 or custom; week or season; skippable. Consider a no-number "review my closet" goal (P3, P6). Explain "Fall closet switch" plainly.
- **Rewards:** today a goal of 1 would earn 50 + 100 = 150 points, enough for a coupon from one check-in. Scale the bonus to the goal, give none for goals of 1, and limit one bonus per period.
- **Also update:** goal history, badges and the 7-day window in `study/export_study_data.py`.
- **Done when:** old goals still calculate the same and the export reads both kinds.
- **Priority P2 · M**

### R17. Separate "later", "keepsake" and "keep wearing"
- **To-dos:** 22, D2.
- **Need:** postponement under uncertainty (T1). The reasons differ: future repair or styling (P1, P7), memory (P3, P5, P6), checking value (P8). P5 also wants item stories and names.
- **Change:** "Decide later" with an opt-in check-in date (30 days as an editable default; the evidence gives no number); "Keep as a keepsake" with no prompt to wear it; "Keep and wear". Save them as separate statuses with no impact. An optional nickname or note would serve P5 and make reminders recognisable.
- **Done when:** none of the three enters the bag, and no reminder is set without consent.
- **Priority P1 · M**

### Revisit the exclusions
- **Related:** the "Not doing" list, to-dos 17–19.
- Keep strangers' chat and direct meet-ups out. P3's safety conditions would need identity, reviews and moderation.
- Keep ride credits and gift cards out; they need partners.
- Move friend features from "participants don't want this" to **deferred** (E6). A low-cost option is sharing the calendar plan with a friend (P2, P8). It adds no feed or chat.

## 9. Order of work

| Step | Work | Why here |
|---|---|---|
| 0 | Tag `2cc013b`; confirm it matches what participants used. Keep real-name files out of git. Settle E1–E10. Pick one analysis | Protects the study record before the app or write-up changes |
| 1 | R1, A3 from R2, R4 consent, R8 steps 1, 2, 4 | Stops misleading advice, accidental publishing and bad routes |
| 2 | R3, rest of R4, R5, R6, rest of R2 | Core decision flow |
| 3 | R8 rest, R10, R11, R12, R14, R17 | Trust, routes and clarity |
| 4 | R13 (earlier if claims will be tested) | Needs state and rules design |
| 5 | R7 picker, R9, R15, R16 | Flexibility and narrower needs |

**Before each release:** add tests for new rules and states; run a two-account check for claims; check on a real phone; update the export scripts for new fields.

**For the write-up:** your findings describe the build participants used. Report later changes as design responses, not as features that were evaluated. New behaviour needs new testing, and possibly an ethics amendment if data collection changes (for example, location).

## 10. Needs with no matching to-do

These aren't recommendations, since they don't tie to a current to-do. Add a to-do first if you want one.

- Sign-in: copy-and-paste trouble (P7), show-password control (P4)
- DreamStill branding on the first screen (P6)
- Onboarding examples showing who Sorty is for (P5)
- Events in the Community tab, or a shared calendar (P1, P4, P5)
- Care tips (P1, P8)
- Thrift store ratings (P8)
- Referral rewards, languages, FAQ or video (P2)
- Resale "portfolio" and home pick-up service (P6)
- Textile preparation guidance (P4, prompted)

## 11. Decisions for you

| Decision | Recommendation |
|---|---|
| Canonical analysis | 5 themes, after correcting E1; fix E2 if you keep using the 7-theme version |
| Next audience for the app | If more participant testing: do steps 1–2 first. If public release: also do a separate security, privacy and release review |
| Will claims be tested? | If yes, move R13 into step 1 |
| D1 | (a), plus explanation and optional resale price |
| D2 | Opt-in, asked once |
| D3 | Keep 0; make self-report prominent |
| Who verifies stops and outcome facts? | Name an owner, probably with DreamStill. R8 and R10 depend on it |
