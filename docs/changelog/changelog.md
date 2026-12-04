# Sorty changelog: the whole `PICOGS402_NEW` branch, mapped to the research

This is the full record of every change on the branch `PICOGS402_NEW`, from its first commit on 29 October 2026 to the uncommitted work of 4 December 2026 (after `63e99a3`). Each change is tied to the app's goals and to the research documents.

It's written so that a relationship map can be built from it:

- Every change has a fixed ID (`CH-001` to `CH-179`).
- Every research item has a code, defined in section 2.
- Each change's **Maps to** cell is a semicolon-separated list of codes.
- Section 5 lists, for every code, the changes that map to it. It's generated from the catalogue, so the two always agree.
- [changelog-edges.csv](changelog-edges.csv) holds the same links as rows (`change, commit, date, code, relation`), ready to import into a graph tool.

**Last updated:** 4 December 2026. **Base:** `main` at `4241c4e`.

**Paths.** On 4 December the documents moved into folders (CH-179; see [../README.md](../../README.md)). Paths in the catalogue are as they were when each change was made, so older entries say `docs/research-feature-plan.md` where the file is now `docs/research/research-feature-plan.md`.

**Companion documents:**

- [branch-changelog.md](branch-changelog.md): the shorter, date-ordered record of what changed and why.
- [audit-2026-12-02.md](../reviews/audit-2026-12-02.md): the app compared with the Proposed Changes and the to-do list on 2 December.
- [dreamstill-brand.md](../design/dreamstill-brand.md): the DreamStill palette, card style and language, and how the app uses them.
- [figma-wireframe-features.md](../design/figma-wireframe-features.md): the 15 Figma wireframes, screen by screen, compared with the app.

## Contents

1. [How to read this document](#1-how-to-read-this-document)
2. [Codes for the research items](#2-codes-for-the-research-items)
3. [Commit timeline](#3-commit-timeline)
4. [Change catalogue](#4-change-catalogue)
5. [Indexes: which changes map to each code](#5-indexes-which-changes-map-to-each-code)
6. [Status of the to-dos, Proposed Changes and review items](#6-status-of-the-to-dos-proposed-changes-and-review-items)
7. [Effects on the study and its data](#7-effects-on-the-study-and-its-data)
8. [Risks and open items](#8-risks-and-open-items)

---

## 1. How to read this document

### 1.1 Kinds of node

For a map, treat each of these as a kind of node:

| Kind of node | Codes | Defined in |
|---|---|---|
| Change | `CH-001`… | Section 4 |
| Commit | short hash, e.g. `35134eb`, or `uncommitted` | Section 3 |
| App goal | `G1`–`G10` | 2.1 |
| Research question | `TA-RQ1`, `TA-RQ2`, `RP-RQ1`, `RP-RQ2` | 2.2 |
| Theme and facet | `T1`–`T5`, `T1a`… | 2.3 |
| Code outside the themes | `OC-1`–`OC-11` | 2.4 |
| Barrier from the research plan | `RB1`–`RB7` | 2.5 |
| Behaviour change technique | `BCT-01`–`BCT-15` | 2.5 |
| To-do and open decision | `TD-01`–`TD-23`, `TD-D1`–`TD-D3`, `TD-DF-…` | 2.6 |
| Review problem and recommendation | `RV-A1`…, `RV-B1`…, `RV-C1`…, `RV-X1`…, `RV-R1`… | 2.7 |
| Need from plan section 10 | `S10-1`–`S10-9` | 2.7 |
| Proposed Change | `PC-01`–`PC-31` | 2.8 |
| UI-flow comparison row | `UF-…`, e.g. `UF-S7` | 2.9 |
| Evidence correction | `EC-E1`–`EC-E10` | 2.10 |
| Participant | `P1`–`P8` | 2.11 |
| Figma wireframe screen | `FW-01`–`FW-15`, `FW-NAV`, `FW-VIS` | 2.12 |
| DreamStill website element | `DS-PAL`, `DS-UI`, `DS-LANG` | 2.13 |

### 1.2 Kinds of link

Most codes in a **Maps to** cell mean *this change serves or responds to that item*. Two prefixes change the meaning:

| Written as | Meaning | Example |
|---|---|---|
| `G6` | Supports, or responds to | The change serves goal 6 |
| `!G6` | Works against, or conflicts with | The "Analysis" animation conflicts with honesty |
| `~TD-12` | Partly meets | A "Check hours" hint, without real opening hours |

Participant codes (`P1`–`P8`) are included only when a participant's own words or behaviour support that item in the research documents. They come from the to-do list, the themes, plan section 10 and the Proposed Changes. They never mean a participant tested the change.

### 1.3 How sure each reason is

- **Recorded:** the reason is in a commit message, the research documents, or a request made in this work.
- ***Inferred*:** the reason is my reading of the code or the timing. These are marked in italics.
- **Not recorded:** no reason can be found. These are marked as such.

---

## 2. Codes for the research items

### 2.1 App goals (G)

The goals are drawn from the research plan's "big idea" (closing the gap between intending to get rid of clothes responsibly and doing it), the two sets of research questions and the review plan.

| Code | Goal | Main sources |
|---|---|---|
| G1 | **Decide:** help people choose a sensible destination for each item, with reasons they can follow | RP barrier "not knowing what to do"; T3, T1 |
| G2 | **Follow through:** turn a decision into a finished drop-off, sale, gift or keep | RP big idea and RP-RQ1; T3d |
| G3 | **Convenience:** make the nearest suitable route easy to find and use | RP barrier "hassle"; T2c |
| G4 | **Motivation and return:** visible, believable results and proportionate rewards | RP barrier "motivation"; T4; TA-RQ2 |
| G5 | **Safe, useful community exchange:** wishlists, Up for grabs, events and tips that feel optional and safe | RP barrier "trust and community"; T5 |
| G6 | **Honesty:** never claim the app does something it doesn't, and source every figure | Review plan A1–A6, R1, R5, R10 |
| G7 | **Research data integrity:** record what participants actually chose and did, completely and accurately | RP-RQ1, RP-RQ2; study scripts |
| G8 | **Accessibility and usability:** readable, reachable and understandable for everyone, on small phones too | Review plan R12, R14; WCAG |
| G9 | **Privacy and security:** people see only what they should; no secrets or personal data exposed | Review plan engineering issues; T5d |
| G10 | **Reliability, performance and maintainability:** saves don't fail silently, the app starts fast and the code stays testable | OC-5 (P2); review plan |

### 2.2 Research questions (RQ)

| Code | Question | Source |
|---|---|---|
| TA-RQ1 | What motivates young adults (18–29, Metro Vancouver) to use circular apps to get rid of clothing, and what stops them? | Thematic analysis |
| TA-RQ2 | How do they respond to the app's behaviour change features, and what would make them keep using it? | Thematic analysis |
| RP-RQ1 | What stops people following through on getting rid of clothes responsibly? | Research plan |
| RP-RQ2 | How can behaviour change techniques in an app reduce those barriers? | Research plan |

### 2.3 Themes and facets (T)

From the [five-theme analysis (corrected)](../research/thematic-analysis/thematic-analysis-2026-11-25%20-%205%20themes%20-%20corrected.md). Counts are participants and codes.

| Code | Theme or facet | Participants |
|---|---|---|
| **T1** | **Uncertainty about clothing's future makes people keep it** (8/8, 44 codes) | All |
| T1a | Possible future repair or restyling | P1, P7 |
| T1b | Sentimental meaning | P3, P5, P6 |
| T1c | Not knowing what happens at the destination | P1, P2, P4, P5, P6 |
| T1d | Unsure of the item's value or condition | — |
| T1e | Passive postponement | P8 |
| **T2** | **Known people and nearby routes make giving away easier** (8/8, 54 codes) | All |
| T2a | Known recipients | P1, P2 |
| T2b | Verified local demand ("wanted by 2 nearby") | P1, P3, P8 |
| T2c | Practical access and low effort | P1, P2, P3, P6, P7, P8 |
| T2d | Credible routes | P4, P5, P7, P8 |
| **T3** | **Clear guidance helps people choose and finish** (8/8, 95 codes) | All |
| T3a | Decision support | P2, P3, P4 |
| T3b | Visible reasoning that fits their own judgement | P1, P3, P6 |
| T3c | Decisions they can change | P3, P6 |
| T3d | Follow-through tools: calendar, reminders, goals | P1, P2, P5, P8 (P3 against) |
| T3e | Control and plain terms | — |
| **T4** | **Visible results and practical rewards bring people back** (8/8, 37 codes) | All |
| T4a | Visible impact | P1, P2, P4, P8 |
| T4b | Believable calculations | P2, P5, P6, P8 |
| T4c | Confirmation that it's done | P4 (P3 calls it a chore) |
| T4d | Proportionate rewards | P1, P3, P4, P5, P8 |
| **T5** | **People join exchanges when they feel safe, useful and optional** (7/8, 31 codes) | 7 of 8 |
| T5a | Company and accountability | P2, P5, P8 |
| T5b | Relevant listings and events | P1, P3, P8 |
| T5c | Clear language and handover | P4, P5, P7 |
| T5d | Safety and control | P3, P4, P5, P8 |
| T5e | Only relevant notifications | P4 |

### 2.4 Codes outside the themes (OC)

| Code | Code name | Participant |
|---|---|---|
| OC-1 | Marketing-heavy design | P1 |
| OC-2 | Beginners | P1 |
| OC-3 | Fear of missing out on thrift finds | P3 |
| OC-4 | Limited emotional engagement | P3 |
| OC-5 | Reliable functioning | P2 |
| OC-6 | Account without action | P2 |
| OC-7 | Limited use of platforms | P6 |
| OC-8 | Branding visibility | P6 |
| OC-9 | Multipurpose app | P5 |
| OC-10 | Entry-level users | P8 |
| OC-11 | Moderate usability | P8 |

### 2.5 Barriers and behaviour change techniques (RB, BCT)

From the [research plan](../research/research-feature-plan.md).

| Code | Barrier | Techniques (BCT) | Plan's sources |
|---|---|---|---|
| RB1 | Not knowing what to do with an item | BCT-01, BCT-02, BCT-03 | COM-B capability (Michie 2011); Joung & Park-Poaps |
| RB2 | Not thinking about it | BCT-04, BCT-05 | Fogg 2009; WRAP 2025; Zhu 2024 |
| RB3 | Intending but not doing it (the intention–behaviour gap) | BCT-06, BCT-07, BCT-08 | Zhang 2020 |
| RB4 | Hassle | BCT-09 | Laitala 2014; Fogg |
| RB5 | Low motivation | BCT-10, BCT-11, BCT-12 | Jiang & Macintyre 2025 |
| RB6 | Trust and community | BCT-13, BCT-14 | COM-B social opportunity; Schoeppe 2016 |
| RB7 | Not knowing what gets in the way (for the research) | BCT-15 | — |

| Code | Technique as built in Sorty |
|---|---|
| BCT-01 | Recommendation with a reason |
| BCT-02 | Price information (resale range) |
| BCT-03 | A choice of options, including Keep |
| BCT-04 | Prompt (seasonal nudge) |
| BCT-05 | Goal setting (weekly goal) |
| BCT-06 | Commitment: impact counts only when done |
| BCT-07 | Action planning, with a reminder or calendar entry |
| BCT-08 | Verification (QR check-in) |
| BCT-09 | Make it easier: one trip, nearest spot |
| BCT-10 | Specific, sourced feedback on impact |
| BCT-11 | Rewards tied to verified behaviour |
| BCT-12 | Self-monitoring: badges, goals, history |
| BCT-13 | Social opportunity: wishlists, Up for grabs |
| BCT-14 | Social support: swap events, sharing |
| BCT-15 | Reasons for rejecting advice, recorded |

### 2.6 To-dos and open decisions (TD)

From the [corrected to-do list](../planning/todo-list%20-%20corrected.md). The status is as of 4 December; section 6.1 gives the changes behind each one.

| Code | To-do | Participants |
|---|---|---|
| TD-01 | Change the option later, without rescanning | P6 |
| TD-02 | One main button on the result; other hand-overs grouped | — |
| TD-03 | "Yes, donate it" / "Not quite right" | P5 |
| TD-04 | Clear next step after choosing | P6 |
| TD-05 | "Why" under the recommendation, larger | P6 |
| TD-06 | "3 out of 4" on the stars | P4 |
| TD-07 | Clearer photo instructions; matching icons | P3, P4, P6 |
| TD-08 | Split the tear question into how many and how big | P4 |
| TD-09 | Keep what was typed when going back | P6 |
| TD-10 | Pick materials from a list | P3 |
| TD-11 | Nearest matching stop under the recommendation | P4 |
| TD-12 | Opening hours on each stop | P1 |
| TD-13 | Map uses real location | P4 |
| TD-14 | "How we calculated this", with source and comparison | P5, P6 |
| TD-15 | Explain points | P2 |
| TD-16 | Text labels under the tab icons | P6 |
| TD-17 | Pick-up code in My claims | P2, P5 |
| TD-18 | Claims expire after 7 days | P8 |
| TD-19 | One-line explanations under the Community tabs | P7 |
| TD-20 | Up for grabs filters; size on Sort | P3 |
| TD-21 | Goal of 1; "this season" | P2 |
| TD-22 | "Decide later" and "Keep: it means something to me" | P3, P5, P6 |
| TD-23 | "What happens after drop-off" | P4, P6, P7 |
| TD-D1 | Decision: "It's always donate" | — |
| TD-D2 | Decision: reminders on or off by default | — |
| TD-D3 | Decision: points without a QR code | — |
| TD-ND | Not doing: direct meet-ups, ride credits, gift cards | — |
| TD-DF-chat | Deferred: chat | P3, P8 |
| TD-DF-friends | Deferred: friends' listings | P1, P8 |
| TD-DF-trips | Deferred: trips with friends | P2, P5, P8 |

### 2.7 Review plan items (RV, S10)

From the [review and change plan](../planning/sorty-review-and-change-plan.md).

**Honesty problems (A)**

| Code | Problem |
|---|---|
| RV-A1 | An unanswered damage question was treated as "No damage" and rated 4 out of 4 |
| RV-A2 | The app implies photos are assessed; they aren't |
| RV-A3 | Severe damage mixed with another kind could still be advised for donation |
| RV-A4 | Fixed, made-up distances shown as real |
| RV-A5 | Wishlist matching implies requirements were checked |
| RV-A6 | "Fashion causes about 10% of global emissions", with no source |

**Flow and data problems (B)**

| Code | Problem |
|---|---|
| RV-B1 | Reject was a dead end |
| RV-B2 | The chosen option can't be changed |
| RV-B3 | No price shown when Resell is chosen rather than recommended |
| RV-B4 | Rescanning creates duplicate records |
| RV-B5 | Choosing a hub lists the item publicly |
| RV-B6 | The owner isn't told about a claim |
| RV-B7 | Finished items stay on Up for grabs |
| RV-B8 | Claims on sample posts are kept only in memory |
| RV-B9 | "1 items" |

**Location problems (C)**

| Code | Problem |
|---|---|
| RV-C1 | Map centred on a fixed point, not the user |
| RV-C2 | No opening hours |
| RV-C3 | Google Maps fails to load |

**Engineering and privacy problems (X)**

| Code | Problem |
|---|---|
| RV-X1 | Records readable by other users |
| RV-X2 | Points can be forged by tapping |
| RV-X3 | Front and back uploads overwrite each other |
| RV-X4 | The pronouns field isn't saved |
| RV-X5 | Old, unused screens left in the code |
| RV-X6 | Participant data in the repository |
| RV-X7 | `AGENTS.md` out of date |

**Recommendations (R)**

| Code | Recommendation | Code | Recommendation |
|---|---|---|---|
| RV-R1 | Honest condition rating | RV-R10 | Say what the numbers mean |
| RV-R2 | Damage rules | RV-R11 | Explain points |
| RV-R3 | Editable decision (large) | RV-R12 | Navigation |
| RV-R4 | One action per button; consent before listing | RV-R13 | Claim handover (large) |
| RV-R5 | Make the reason visible | RV-R14 | Plain labels |
| RV-R6 | Photo step | RV-R15 | Up for grabs filters |
| RV-R7 | Materials | RV-R16 | Goals |
| RV-R8 | Show destinations | RV-R17 | Decide later, keepsake and keep wearing |
| RV-R9 | Trip fits the person | | |

**Needs from plan section 10 that had no to-do (S10)**

| Code | Need | Participants |
|---|---|---|
| S10-1 | Sign-in wording and show password | P4, P7 |
| S10-2 | DreamStill branding | P6 |
| S10-3 | Onboarding | P5 |
| S10-4 | Events | P1, P4, P5 |
| S10-5 | Care tips | P1, P8 |
| S10-6 | Store ratings | P8 |
| S10-7 | Referrals and FAQ | P2 |
| S10-8 | Portfolio and pick-up | P6 |
| S10-9 | Preparing textiles | P4 |

### 2.8 Proposed Changes (PC)

In the order of the table in [audit-2026-12-02.md](../reviews/audit-2026-12-02.md), section 5.

| Code | Proposed Change | Code | Proposed Change |
|---|---|---|---|
| PC-01 | Nav bar on every page | PC-17 | Distance and hours on drop-offs |
| PC-02 | Sort icon as a camera or arrows | PC-18 | Bag: items first, then plan; no map |
| PC-03 | Fix Google Maps | PC-19 | "Add to your calendar" |
| PC-04 | Maps use current location | PC-20 | My clothes: edit entries and names |
| PC-05 | Show/hide password | PC-21 | Done back to To do |
| PC-06 | "Back" icon: a photo, not a document scan | PC-22 | Remove the "Rejected" category |
| PC-07 | Photo instructions at the top | PC-23 | AI description; Facebook Marketplace |
| PC-08 | Material dropdown | PC-24 | Directions on Wanted listings |
| PC-09 | Damage in two steps | PC-25 | Lister's photo, name, profile and chat |
| PC-10 | Scan now after the questions | PC-26 | All items from one profile; search; filters |
| PC-11 | Remove the "show me the map" button | PC-27 | Both people confirm a claim; 7-day expiry |
| PC-12 | "Yes, … it" / "Not quite right" | PC-28 | Points only with a QR check-in |
| PC-13 | Remove "Wanted by X nearby" | PC-29 | Points for Up for grabs |
| PC-14 | Home, Sort another, See all items | PC-30 | Clearer rewards explanation |
| PC-15 | Pop-up with location; save to bag | PC-31 | Repair tutorials |
| PC-16 | Follow-up after "Not quite right" | | |

### 2.9 UI-flow comparison rows (UF)

Rows of [ui-flow-comparison.md](../reviews/ui-flow-comparison.md), written `UF-` plus the row ID. Only the rows used here are listed.

| Code | Row |
|---|---|
| UF-O1, UF-O2 | Tab bar showed icons only; Profile used a gear icon |
| UF-O3 | Result heading "You did it!" |
| UF-O4, UF-O5, UF-O6 | "Wanted nearby" with distances; "Wanted by 2 nearby"; wishlist sheet promised to tell people nearby |
| UF-O7 | Line above My claims |
| UF-O9 | "Optional, but it helps the decision" |
| UF-O10 | Back photo box had its own "flip" icon |
| UF-O14 | Fashion "10% of global emissions" |
| UF-O15 | White "Hello!" on the start screen, no "Sorty by DreamStill" |
| UF-O16 | Outline-only buttons, flat cards, light purple and grey |
| UF-N1–UF-N15 | Changes the current build already had on 30 November (e.g. UF-N5 "No damage" required) |
| UF-S1, UF-S4–UF-S7 | Sort screen rows; UF-S7 warns against captions such as "Examining fabric…" |
| UF-R-1, UF-R-2, UF-R-3, UF-R-5 | Result screen rows; UF-R-2 warns that confetti may feel like completion |
| UF-C2–UF-C11 | Community rows: tips, posting, profiles (UF-C4 privacy), events, hub sections; UF-C11 typed-in figures |
| UF-F1, UF-F3 | Raised Sort button; "Ask" assistant tab |
| UF-H6, UF-H7, UF-H8 | Recent items; placeholders; typed-in community figures ("Don't copy") |
| UF-V1, UF-V5 | Serif headings with a sans body; loading spinners |
| UF-U4 | Pill behind the selected tab |

### 2.10 Evidence corrections (EC)

From [evidence-change-log.md](../research/evidence-change-log.md). They changed what the research documents claim, so they change which participants support a change.

| Code | Correction |
|---|---|
| EC-E1 | The app didn't detect P3's damage; P3 entered it, and photos weren't assessed |
| EC-E2 | "Initially missed the small why" moved from P2 to P6 |
| EC-E3 | "The strongest theme" removed (affects TD-22) |
| EC-E4 | Seasonal clear-out evidence rewritten (affects TD-21) |
| EC-E5 | "A little vague" credited to P4 only (affects TD-07) |
| EC-E6 | "Not doing" split into not doing and deferred |
| EC-E7 | P8's actual suggestion described; 7 days labelled a design choice (affects TD-18) |
| EC-E8 | Interviewer prompts noted for P1, P3 and P7 |
| EC-E9 | Context added to P5's question about the numbers (affects TD-14); closed by assumption |
| EC-E10 | The project user is P8 |

### 2.11 Participants (P)

P1–P8 are the eight interview participants. Per EC-E10, P8 is the project user.

### 2.12 Figma wireframe screens (FW)

From the Figma file "Sorty app screens" ("Sorty wireframes (based on interview codes, RQ2 prototype feedback)"), written up in [figma-wireframe-features.md](../design/figma-wireframe-features.md). Each screen cites the interview codes behind it; a change mapped to a screen applies something that screen shows.

| Code | Screen | What it adds or changes | Participants cited in that section of the write-up |
|---|---|---|---|
| FW-NAV | Bottom tabs | Home · Sort · Impact · Community · Profile; Impact gets its own tab | P8 |
| FW-01 | Home | "Every garment deserves a next best life"; sort card "Takes about a minute"; optional goal per clear-out; seasonal nudge | P4, P5, P6, P7, P8 |
| FW-02 | Sort ("Add a garment", step 1 of 2) | Step counter, damage chips with sizes, +10 points per sort | P4, P5, P6, P7 |
| FW-03 | Result | "Go with Donate" / "Try something else"; "Needed nearby"; a "when it fits" line per option; name the item | P4, P5, P6, P7, P8 |
| FW-04 | Drop-off plan | Trip and walking time, opening hours, change a stop, split over two days, "+50 pts when you check in", choice of calendar | P4, P5, P6, P7, P8 |
| FW-05 | Check-in and follow-up | Wallet points card, planned-day bonus | P4, P5, P7, P8 |
| FW-06 | Impact | Comparisons such as "≈ 30 showers"; where items went, by store; CO₂ in the details | P4, P5, P6, P8 |
| FW-07 | Profile and rewards | Ways to earn, opt-in friends leaderboard, wallet card | P5, P7, P8 |
| FW-08 | Community | "Needed nearby", Events, Up for Grabs; tokens; "N going" | P4, P5, P7, P8 |
| FW-09 | My closet | "My closet"; hangers freed; filters All, In my bag, Done, Kept; edit details | P4, P5, P6 |
| FW-10 | Notification settings | Frequency, time of day, phone or email, switches per type | P5, P6, P7, P8 |
| FW-11 | Up for Grabs | Size filter, friends-only items, tokens | P4, P5, P7, P8 |
| FW-12 | Claim with a token | 48-hour hold, pickup time slots | P4, P5, P7, P8 |
| FW-13 | Onboarding step 1 (the write-up covers steps 1–3 together) | "Sorty is for…", clear out slowly, branding from the start | P5, P6, P7, P8 |
| FW-14 | Onboarding step 2 | The plan: stops, a day, a reminder | P5, P6, P7, P8 |
| FW-15 | Onboarding step 3 | Pick a nudge frequency now, change it later | P5, P6, P7, P8 |
| FW-VIS | Visual spec | Inter, lime and cream, 16px corners, 1px outlines, no shadows | — |

### 2.13 DreamStill website (DS)

From dreamstill.ca (`/`, `/about`, `/sorty` and its stylesheet), read 3 December, written up in [dreamstill-brand.md](../design/dreamstill-brand.md).

| Code | Element | What it is |
|---|---|---|
| DS-PAL | Palette | The site's CSS colours: forest, ink, cream, paper, lime, leaf, coral, mint, sky, pink, gold, lavender |
| DS-UI | Cards and UI elements | Ink outlines, hard offset shadows, pills, coral-dot eyebrows, lime status badges, the pink corner circle |
| DS-LANG | Language | "Every garment deserves a next best life", "Sort better, waste less", "next best life", the site's tone |

---

## 3. Commit timeline

18 commits on the branch since `main` (`4241c4e`), plus uncommitted work.

| # | Commit | Date | Author | Message | Files | What it actually contains |
|---|---|---|---|---|---|---|
| 1 | `dfe6e68` | 29 Oct | Ritisha Jhamb | "took the figma designs, and remade version of the app" | 2 | **Message and diff differ.** The diff only deletes two files. The long message describes the rebuild, which is in `d309749` |
| 2 | `d309749` | 29 Oct | Ritisha Jhamb | "v2" | 47 | The Figma rebuild: models, services, screens, Figma images, tests, iOS files |
| 3 | `1251b6a` | 29 Oct | Ritisha Jhamb | "Update research feature plan, add full roadmap" | 2 | Documents only |
| 4 | `baa69ae` | 29 Oct | Ritisha Jhamb | "Add clear-out journey and points/rewards to the study demo" | 26 | Clear-out bag, QR check-in, rewards, seasonal nudge |
| 5 | `33cb33e` | 29 Oct | Ritisha Jhamb | "Remove reward-motivation citations from research feature plan" | 1 | Documents only |
| 6 | `afbf1ec` | 5 Nov | Ritisha Jhamb | "Study build: claims tab, direct offers, delete, QR-only points, secure rules" | 27 | The study build |
| 7 | `f5c8bf0` | 5 Nov | Ritisha Jhamb | "Front and back photos, session log, .env support" | 10 | |
| 8 | `eb1297d` | 8 Nov | Ritisha Jhamb | "Let participants pick a goal after Not now; stop web caching" | 4 | |
| 9 | `2cc013b` | 9 Nov | Ritisha Jhamb | "Remove outdated HTML copy of the research plan" | 1 | Last commit before the interviews were analysed. Participants used a build from commits 1–9; which one is unconfirmed |
| 10 | `1a86006` | 30 Nov | Anuj Kulkarni | "git ignore change" | 1 | `docs/` ignored |
| 11 | `35134eb` | 30 Nov | Anuj Kulkarni | "changes to small functionality and wording across app" | 28 | Part A: wording, honesty, saving and navigation fixes |
| 12 | `71f108a` | 30 Nov | Anuj Kulkarni | "changed UI elements to appear a little more modern…" | 26 | Parts B and C: accessibility, design from `develop`, Tips and Events |
| 13 | `e9b38f4` | 1 Dec | Anuj Kulkarni | "made changes to UI and certain page layouts…" | 37 | Community Hub, restyle, settings pages, "Analysis" step, raised Sort button |
| 14 | `7f40761` | 1 Dec | Anuj Kulkarni | "added fonts to assets, improved FE performance" | 37 | Bundled fonts, placeholders, older screens restyled |
| 15 | `7b94586` | 2 Dec | Anuj Kulkarni | "git push documentation" | 19 | Research documents committed, including participant data |
| 16 | `ea09a34` | 3 Dec | Anuj Kulkarni | "Proposed-changes pass: sort, result, community, location and layout fixes" | 45 | Small and medium Proposed Changes, brands, map pop-up, equal boxes |
| 17 | `737efcf` | 3 Dec | Anuj Kulkarni | "Large changes: item changes, claim handover, profiles, chat; goals and fixes" | 34 | Large changes: change an option, claim handover, public profiles, chat; accessibility fixes; goal of 1 and season goals; honest "working out" step |
| 18 | `63e99a3` | 3 Dec | Anuj Kulkarni | "Result: equal-height option tiles; shorter Repair text" | 4 | Equal-height option tiles on the result (CH-146), and the changelog |
| — | uncommitted | 3–4 Dec | — | — | 66 (57 changed, 9 new) | DreamStill palette, language and card style; Figma wireframes documented and the ready changes applied; one stage per item; onboarding and clear-out reminders; borderless cards; documents reorganised into folders (CH-147 to CH-179) |

---

## 4. Change catalogue

Columns:

- **ID:** the change's fixed ID.
- **Change:** what a user or researcher would notice.
- **Technical detail:** files, data and logic.
- **Why:** the reason, and how sure it is (see 1.3).
- **Maps to:** codes from section 2, separated by semicolons.

### 4.1 `dfe6e68` (29 Oct): removed dead code

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-001 | Old result screen and template test removed | Deleted `lib/screens/result_screen.dart` (847 lines) and `test/widget_test.dart` (30 lines) | Dead code, replaced by the new result screen in `d309749`. The commit message also records the reasons for the whole rebuild, used for CH-002 to CH-016 | G10; RV-X5 |

### 4.2 `d309749` (29 Oct, "v2"): the Figma rebuild

Reasons in this section come from `dfe6e68`'s commit message, which describes this work.

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-002 | Advice comes from a tested decision tree; Resell can be recommended again | New `lib/services/decision_service.dart` (160 lines): rules on brand, damage kind and severity give Resell, Donate, Repair or Recycle with a reason. `test/decision_service_test.dart` (130 lines) | The old placeholder analysis didn't depend on the item | G1; G6; T3a; T1d; RB1; BCT-01; RP-RQ2 |
| CH-003 | Rules-based resale range | `DecisionService` gives a price range from the brand | Give a price signal, which people weigh when choosing to resell | G1; G4; T1d; RB1; BCT-02 |
| CH-004 | Sort asks item type, brand, materials, damage and severity | `lib/screens/sort_clothes.dart` (678 lines), `lib/models/sort_data.dart` | Inputs for the rules and for impact estimates | G1; G7; T3a; RB1 |
| CH-005 | Result shows every option; accept the recommendation or choose another; rejecting asks why | `lib/screens/sort_result.dart` (426 lines); new `lib/widgets/reject_reason_sheet.dart` (138 lines) | Study what people choose and why they disagree with the advice | G1; G7; T3c; RB1; RB7; BCT-03; BCT-15; RP-RQ1; TA-RQ2 |
| CH-006 | Accepted items become to-dos in My clothes; impact counts only when an item is done | New `lib/models/sort_record.dart` (113 lines) with status and decision; `lib/screens/my_sorts.dart` (314 lines) | Study the gap between intending and doing | G2; G4; G6; G7; T3d; T4c; RB3; BCT-06; RP-RQ1 |
| CH-007 | Impact estimates from EU JRC and WRAP figures | New `lib/services/impact_service.dart` (106 lines); `test/impact_service_test.dart` (57 lines); `stats_screen.dart` | Sourced estimates rather than invented ones | G4; G6; T4a; T4b; RB5; BCT-10 |
| CH-008 | Five tabs; new Home | `lib/screens/main_navigation.dart` (156 lines), `lib/screens/home.dart` (451 lines) | Match the Figma frames | G8; G3 |
| CH-009 | Community: wishlists from organisations, Up for grabs, and a hub handover | `lib/screens/community.dart` (932 lines); `lib/data/demo_wishlists.dart` (99 lines) | Walk participants through destinations and exchange. Hubs avoid meeting strangers | G5; G3; T2a; T2b; T5b; T5d; RB6; BCT-13; TA-RQ1 |
| CH-010 | Map of drop-off spots | `lib/screens/map.dart` (333 lines); `lib/data/demo_locations.dart` (32 lines) | Show where clothes can go | G3; T2c; T2d; RB4; BCT-09 |
| CH-011 | Share screen | `lib/screens/share_screen.dart`, `lib/services/share_helper.dart` | Let people share what they did | G5; T5a; BCT-14 |
| CH-012 | Profile with profile types | `lib/screens/profile_page.dart` (360 lines), `profile_setup.dart`, `lib/models/app_user.dart` | Describe the user, e.g. a student or a business | G5; G7 |
| CH-013 | Each sort and choice is saved | `lib/services/sort_service.dart` (119 lines), `storage_service.dart` | Research data | G7; RP-RQ1 |
| CH-014 | Runs in a web browser; iOS target 15 | `web/index.html`; iOS project files; `ios/Podfile.lock` removed | Let participants use it in a browser | G10; G7 |
| CH-015 | Figma colours, fonts and images; new start screen | `lib/theme/figma.dart`; Figma PNGs; `lib/screens/welcome/start.dart` | Match the designs | G8 |
| CH-016 | Research plan added to the repository | `docs/research-feature-plan.md` (188 lines) | Record what the build is for | G7; RP-RQ1; RP-RQ2 |

### 4.3 `1251b6a` and `33cb33e` (29 Oct): documents

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-017 | Research plan revised; full roadmap added | `docs/research-feature-plan.md` (+390, −186); new `docs/full-roadmap.md` (190 lines) | Record what was built and what comes next | G7; RP-RQ1; RP-RQ2 |
| CH-018 | Reward-motivation citations removed from the plan | `docs/research-feature-plan.md` (3 lines) | **Not recorded.** *Inferred:* the citations didn't support the claim | G6 |

### 4.4 `baa69ae` (29 Oct): clear-out journey and rewards

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-019 | Seasonal nudge and a weekly goal of 3, 5 or 10 items on Home | `home.dart` (+289); goal fields in `app_user.dart`, `user_service.dart` | Prompt people to start; clear-outs happen at natural moments | G2; T3d; RB2; BCT-04; BCT-05; RV-R16 |
| CH-020 | Result shows a price and a plain reason, e.g. "Resell: ~$25" | `sort_result.dart` (+92), `decision_service.dart` (+88) | Explain the advice | G1; T3b; T1d; RB1; BCT-01; BCT-02 |
| CH-021 | "Keep & wear it" option, which adds no impact | `sort_result.dart`; `sort_record.dart` | Allow keeping without pretending it counts as diverted | G1; G6; T1a; T1b; BCT-03 |
| CH-022 | Clear-out bag that plans one trip across stops | New `lib/screens/clear_out_bag.dart` (309 lines), `lib/data/clear_out.dart` (89 lines), `lib/services/trip_service.dart` (65 lines) | Reduce hassle with one trip | G2; G3; T2c; T3d; RB4; BCT-09 |
| CH-023 | Pick a day for the trip and add it to the calendar | `clear_out_bag.dart`, `clear_out.dart` | Action planning helps people follow through | G2; T3d; RB3; BCT-07 |
| CH-024 | QR check-in at drop-off spots | New `lib/screens/qr_check_in.dart` (144 lines) | Confirm the item was really dropped off | G2; G6; G7; T4c; RB3; BCT-08 |
| CH-025 | Points (+50 per QR check-in, +20 per self-report, +100 per goal), coupons and 9 badges | New `lib/services/rewards_service.dart` (192 lines), `lib/screens/rewards_screen.dart` (222 lines); `test/rewards_service_test.dart` | Reward follow-through | G4; T4d; RB5; BCT-11; BCT-12 |
| CH-026 | Impact and a swap event shown on Home | `home.dart` | ***Inferred:*** visibility and motivation | G4; G5; T4a; T5b; BCT-14 |
| CH-027 | Hosting config and tests | `firebase.json`; `test/clear_out_test.dart` (84 lines); decision tests (+25) | Run sessions on the web; keep logic tested | G10; G7 |
| CH-028 | Research plan updated for the journey | `docs/research-feature-plan.md` (+67) | Record what was built | G7 |

### 4.5 `afbf1ec` (5 Nov): the study build

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-029 | Points only from QR check-ins; self-reports earn nothing; the balance never goes below zero | `rewards_service.dart` (+61), `rewards_screen.dart` | Stop points being earned by tapping | G4; G6; G9; T4d; BCT-11; RV-X2; TD-D3; PC-28 |
| CH-030 | The goal can be changed or stopped, and each change is logged | `home.dart`, `user_service.dart` | ***Inferred:*** flexibility, with a data trail | G2; G7; T3d; T3e; BCT-05 |
| CH-031 | Items can be deleted; finished ones keep a bare record | `my_sorts.dart` (+108), `sort_service.dart` (+51) | Let people remove data without losing points | G9; G7; T3e |
| CH-032 | My claims tab, with cancel | `community.dart` (+108) | ***Inferred:*** complete the community flow | G5; T5c; T5d; RV-R13 |
| CH-033 | Offer an item directly to one organisation, with directions | `sort_result.dart` (+67), `demo_locations.dart` (+55) | ***Inferred:*** a known recipient | G3; G5; T2a; T2d |
| CH-034 | One-word check-in codes | `qr_check_in.dart` (−41) | Run sessions without printed QR codes | G7; G2 |
| CH-035 | Admin console and QR codes page removed | Deleted `lib/screens/admin_console.dart` (1,125 lines) | ***Inferred:*** unneeded, and open to anyone | G9; G10; RV-X5 |
| CH-036 | Settings and Your impact restyled | `settings_screen.dart` (325 lines changed), `stats_screen.dart` (408 lines changed) | ***Inferred:*** consistency with the Figma design | G8; G4 |
| CH-037 | Photos fall back to a plain `<img>` on the web | Web image fallback | Some browsers blocked the images | G10 |
| CH-038 | Firestore and storage rules locked down | `firestore.rules` (+53); `storage.rules` | Participants see only their own data plus listed items | G9; RV-X1 |
| CH-039 | Scripts to create participant logins and export study data | New `study/create_participants.py` (72 lines), `study/export_study_data.py` (170 lines) | Run the study and analyse it | G7; RP-RQ1; RP-RQ2 |
| CH-040 | Research plan expanded, plus an HTML copy | `docs/research-feature-plan.md` (+500), `.html` (408 lines) | Share the plan | G7 |

### 4.6 `f5c8bf0`, `eb1297d` and `2cc013b` (5–9 Nov)

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-041 | Front and back photos both required | `sort_clothes.dart` (+112), `sort_record.dart` | Damage is often on the back | G1; G7; T1d; T3a |
| CH-042 | Session log script | New `study/session_log.py` (128 lines) | Review what happened in each session | G7 |
| CH-043 | Keys read from `.env` | `.env.example`; `.gitignore` | Keep keys out of git | G9 |
| CH-044 | Rules record who cancelled a claim; export updated | `firestore.rules`; `export_study_data.py` (+43) | Study data | G7; G5; T5d |
| CH-045 | "Not now" on the goal leaves a "Set a goal" card | `home.dart` (+22), `app_user.dart` (`eb1297d`) | Let people change their mind that week | G2; T3d; T3e; RB2; BCT-05; RV-R16 |
| CH-046 | Web pages sent with no-cache headers | `firebase.json` (`eb1297d`) | Phones load the newest version | G10; G7 |
| CH-047 | HTML copy of the research plan removed | `docs/research-feature-plan.html` deleted (`2cc013b`) | Out of date | G10 |

### 4.7 `1a86006` (30 Nov): participant data kept local

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-048 | `docs/` excluded from git | `.gitignore` (+3) | Keep participant transcripts and coding off GitHub | G9; G7; RV-X6 |

### 4.8 `35134eb` (30 Nov): Part A, wording, honesty, saving and navigation

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-049 | Damage answer required, with a new "No damage" option | `sort_clothes.dart`; `DecisionService` no longer treats no answer as no damage | An unanswered question was rated 4 of 4, "Excellent" | G6; G1; G7; T3a; RV-A1; RV-R1; RV-R2; UF-N5 |
| CH-050 | Material picker with "Don't know" and "Other"; typing still works | `sort_clothes.dart` | Participants didn't know fibre names | G1; G8; T3a; RB1; TD-10; RV-R7; PC-08; UF-N6; P3 |
| CH-051 | Photo instructions: "Lay the item flat or hang it, show all of it, and use good light"; clear camera errors | `sort_clothes.dart` | Participants weren't sure how to take the photos | G8; T3a; TD-07; RV-R6; UF-N7; EC-E5; P3; P4; P6 |
| CH-052 | Scanning again updates the same item | `sort_service.dart`, `sort_gateway.dart`; scan history saved per item | Duplicate records skewed the data | G7; G10; ~TD-09; RV-B4; UF-N8; P6 |
| CH-053 | Result heading "Your result"; "3 out of 4 · Good" by the stars; larger reason text | `sort_result.dart` (+188) | Nothing is done yet; the scale wasn't clear; the reason was too small | G1; G6; G8; T3b; TD-05; TD-06; RV-R5; UF-O3; UF-N9; EC-E2; P4; P6 |
| CH-054 | "Sort another item" and "Back to Home" after accepting | `sort_result.dart` | Participants expected Accept to return Home | G2; G8; T3d; TD-04; UF-N11; P6 |
| CH-055 | Banner with Retry if a save fails; saves time out after 15 s and uploads after 60 s | New `lib/services/sort_gateway.dart`; `sort_service.dart` | Failed saves were silent | G10; G7; UF-N10; OC-5; P2 |
| CH-056 | Repair terms and estimates explained at more length | `sort_result.dart`, `impact_service.dart` | Make terms and numbers understandable | G1; G8; T3e; UF-N12 |
| CH-057 | Front and back uploads no longer overwrite each other | `storage_service.dart`: a unique temporary file name per upload | Photos were being lost | G10; G7; RV-X3 |
| CH-058 | Made-up wishlist distances and "nearby" removed | `community.dart`, `demo_wishlists.dart` | Fixed distances were shown as real | G6; T2b; RV-A4; ~PC-13; UF-O4; UF-O5 |
| CH-059 | "Matched by item type only. Material, condition and size aren't checked." | `community.dart` | Matching implied requirements were checked | G6; T2b; RV-A5 |
| CH-060 | Unsourced "10% of global emissions" removed | `stats_screen.dart`, `impact_service.dart` | No source | G6; T4b; RV-A6; UF-O14 |
| CH-061 | Wishlist sheet and hub text no longer promise notifications | `community.dart` | The app sends none; the owner isn't told about claims | G6; T5e; RV-B6; UF-O6; P4 |
| CH-062 | Finished items leave Up for grabs | `sort_record.dart` (`onBoard`), `community.dart` | Done items stayed listed | G5; T5b; RV-B7; RV-R13; UF-N13 |
| CH-063 | "How we calculate this" on Your impact; each estimate says "if the item is used again" and names its source | `stats_screen.dart` (+38), `impact_service.dart` (+21) | Participants didn't understand or trust the numbers | G4; G6; T4b; ~TD-14; RV-R10; BCT-10; EC-E9; P5; P6 |
| CH-064 | Points explained on Home and in the clear-out bag | `home.dart`, `clear_out_bag.dart`, `rewards_service.dart` | "I don't know what the points means" (P2) | G4; G6; T4d; TD-15; RV-R11; UF-N4; P2 |
| CH-065 | Labels under all five tab icons; highlight on the selected tab; person icon for Profile | `main_navigation.dart` (+42) | Participants couldn't tell what the icons meant | G8; TD-16; RV-R12; UF-O1; UF-O2; P6 |
| CH-066 | One line under each Community tab; "Wanted nearby" became "Wanted"; wishlists labelled as samples | `community.dart`, `demo_wishlists.dart` | "Wanted nearby" was misread | G5; G6; G8; T5c; TD-19; RV-R14; UF-O4; UF-O7; EC-E8; P7 |
| CH-067 | Show/hide password; plain sign-in errors such as "Incorrect login credentials" | `sign_in.dart`, `sign_up.dart`, `auth_service.dart` | Participants asked for it | G8; S10-1; PC-05; UF-N14; P4; P7 |
| CH-068 | "Sorty by DreamStill" on the first screen; "Sorty" title on Home | `start.dart`, `home.dart` | Branding wasn't visible | G8; S10-2; OC-8; UF-N1; UF-O15; P6 |
| CH-069 | Clear-out bag card near the top of Home when it has items | `home.dart` | Keep planned items in view | G2; T3d; UF-N2 |
| CH-070 | Export: "followed advice" is yes, no or blank; no choice is recorded when none was made; new `times_scanned` column | `study/export_study_data.py` (+31); new `study/test_export_study_data.py` (111 lines) | The recommendation was being recorded as the participant's choice | G7; RP-RQ1; TA-RQ2 |
| CH-071 | App tests grew from 49 to 160 | New `test/helpers.dart`, `sort_flow_test.dart`, `navigation_flow_test.dart`, `layout_test.dart`, `community_bag_test.dart`, `impact_account_test.dart`; `tool/test_all.sh` | Keep the fixes from regressing | G10; G8 |

### 4.9 `71f108a` (30 Nov): Parts B and C, accessibility and design

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-072 | Darker purple, grey, orange, green and decision colours | `figma.dart`, `app_theme.dart`; `test/contrast_test.dart` (44 lines) | Text must meet WCAG contrast (4.5:1) | G8; UF-O16 |
| CH-073 | Tap targets of at least 48 px; screen-reader labels; filled secondary buttons | Across screens; `test/accessibility_test.dart` (83 lines) | Accessibility | G8; UF-N15 |
| CH-074 | Shared card, badge, tab and motion widgets; motion off when the phone asks for reduced motion | New `lib/widgets/soft_ui.dart` (224 lines), `lib/widgets/tap_card.dart` (49 lines) | One consistent look from `develop`, easier to maintain | G8; G10; UF-V1 |
| CH-075 | Sort: three square photo slots (Front and Back required, Brand tag optional); each details card says whether it changes the advice | `sort_clothes.dart` (+226) | "Optional, but it helps the decision" was untrue for most fields | G6; G1; T3b; RV-A2; UF-S1; UF-S4; UF-S5; UF-O9; EC-E1; ~TD-D1 |
| CH-076 | Result: a large card in the decision's colour; "Why this decision" card with one point per reason and "What you told us" | `sort_result.dart` (+268) | Make the reason visible | G1; G6; T3b; TD-05; RV-R5; UF-R-1; UF-R-3; UF-R-5; P1; P3; P6 |
| CH-077 | Home: shortcuts, "Quick tip" banner, Recent items | `home.dart` (+347) | Care tips were requested; faster routes | G3; G4; S10-5; UF-H6; P1; P8 |
| CH-078 | Community Tips and Events tabs; new posts reviewed before others see them; "Add to calendar" on events | New `lib/screens/community_feed.dart` (488 lines), `lib/services/community_posts.dart` (210 lines) | Events and tips were requested; review keeps posts safe | G5; G9; T5a; T5b; S10-4; S10-5; BCT-14; UF-C2; UF-C3; UF-C5; UF-C6; P1; P4; P5 |
| CH-079 | Rules for `tips` and `events`: pending until approved, length limits, authors can delete their own | `firestore.rules` (+35) | Only approved posts are public | G9; G5; T5d |
| CH-080 | Two crashes fixed | `rewards_service.dart`: points stream allows more than one listener; share-tip and event sheets no longer crash on close | Home crashed on the web; sheets crashed in tests | G10; OC-5 |
| CH-081 | Left out on purpose: "AI scanning" animation, confetti, results on the form page, raised Sort button, chat tab, guest mode, dark mode, typed-in community figures | No code; recorded in the 30 November changelog | The app doesn't read photos; confetti suggests the item is done; typed-in figures aren't real | G6; RV-A2; UF-S7; UF-R-2; UF-H8; UF-F3; UF-C11 |

### 4.10 `e9b38f4` (1 Dec): restyle, Community Hub and settings pages

The commit message says only that UI and layouts changed while keeping every flow. **Specific reasons weren't recorded** unless stated.

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-082 | Community Hub: header, upcoming events, tips, local initiatives and summary figures | New `lib/screens/community_hub.dart` (319 lines) | **Not recorded.** *Inferred:* matches `develop`'s Community page | G5; T5b; UF-C7; UF-C8; UF-C9; UF-C10 |
| CH-083 | Tips can be liked | `community_posts.dart`; `firestore.rules`: a `likeChange` rule allows only a ±1 change | **Not recorded** | G5; G9; T5a |
| CH-084 | Restyled Home, My clothes, Map, clear-out bag, Rewards, Profile, profile setup, QR, share, settings and sign-in; Map links to a Google Maps search | 25 screen files; `map.dart` (93 lines changed) | **Not recorded.** *Inferred:* the search link works when the embedded map fails | G8; ~RV-C3 |
| CH-085 | Settings pages: Our Story (DreamStill founders), Get help, Terms & policies, Privacy Policy, Terms & Conditions | `lib/screens/settings/*.dart` | **Not recorded.** The Privacy Policy is DreamStill's text dated 20 March 2025 and hasn't been reviewed for Sorty | G8; S10-2; ~S10-7; !G9 |
| CH-086 | Welcome: "Sorty by DreamStill", "Divert your clothes now" | `start.dart` (+120), `welcome.dart` | **Not recorded** | G8; S10-2; OC-8; P6 |
| CH-087 | A 1.6-second "Analysis" step after Scan now | `sort_clothes.dart`, copied from `main` | **Not recorded.** It suggests photos are analysed, which they aren't. `ui-flow-comparison.md` advised against copying it | !G6; !RV-A2; !UF-S7 |
| CH-088 | Raised Sort button in the tab bar; pill behind the selected tab | `main_navigation.dart` | **Not recorded.** This reverses the 30 November decision in CH-081 | G8; TD-16; UF-F1; UF-U4 |
| CH-089 | Tests updated for the new layouts | `test/` (7 files) | Keep tests passing | G10 |

### 4.11 `7f40761` (1 Dec): fonts and loading

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-090 | Alegreya and Alegreya Sans bundled in the app, with their OFL licences | `assets/google_fonts/`; `pubspec.yaml`; `main.dart`: `allowRuntimeFetching = false` and waiting for fonts before the first frame | Faster start, no font swap after loading, works offline | G10; G8; UF-V1 |
| CH-091 | Grey placeholders while content loads | `soft_ui.dart`: `Skeleton`, `LoadingBlock` | No layout jumps or bare spinners | G10; G8; UF-H7; UF-V5 |
| CH-092 | Older screens restyled to match | `avatar_setup`, `challenges`, `chatbot`, `contact_page`, `events_list`, `my_bundles`, `online_resellers`, `sort_history`, `shared/` | Consistency. These screens are still unused | G8; RV-X5 |
| CH-093 | Test font setup | New `test/flutter_test_config.dart` | Tests use the bundled fonts | G10 |

### 4.12 `7b94586` (2 Dec): research documents committed

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-094 | 19 research documents committed and `docs/` no longer ignored: interview transcripts, initial and focused coding, four thematic analyses, to-do list, review plan, audit, comparisons, changelog, evidence log, screenshots | `.gitignore` (−2); `docs/` (+9,979 lines) | **Not recorded.** It reverses CH-048 | G7; !G9; !RV-X6 |

### 4.13 `ea09a34` (3 Dec): small Proposed Changes

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-095 | "Leave it at a hub" lists the item publicly only if "Also show in Up for grabs" is switched on (off by default) | `sort_result.dart` | It published the item and photo without saying so | G9; G5; T5d; RV-B5; RV-R4 |
| CH-096 | Severe damage mixed with another kind is no longer donated; severe shrinkage is recycled | `decision_service.dart`; tests | Badly damaged items were advised for donation | G6; G1; T1c; RV-A3; RV-R2 |
| CH-097 | Scraping-service key removed from the code | `price_estimation.dart` | Secret committed to git; it stays in history | G9 |
| CH-098 | Photo instructions at the top, including "ask a friend to hold it" | `sort_clothes.dart` | Proposed Change | G8; T3a; TD-07; PC-07 |
| CH-099 | Same camera icon on every photo slot | `sort_clothes.dart` | The Back slot had a different icon | G8; TD-07; PC-06; UF-O10 |
| CH-100 | Scan button after the questions, pinned above the tab bar; hidden while typing | `sort_clothes.dart`, `main_navigation.dart` | Proposed Change; your request that it stay in reach without covering a field | G8; PC-10; UF-S1 |
| CH-101 | "Yes, … it" and "Not quite right" in place of "ACCEPT" and "REJECT" | `sort_result.dart` | Softer wording | G8; T3e; TD-03; PC-12; RV-R14; P5 |
| CH-102 | Map card removed from the result | `sort_result.dart` | Fewer choices on the result | G8; T3a; PC-11 |
| CH-103 | Home, Sort another item and See all items always shown, as three small tiles | `sort_result.dart` | A clear way out of the result | G2; G8; TD-04; PC-14 |
| CH-104 | Clear-out bag: items first, then the plan; embedded map removed; "Add to your calendar" | `clear_out_bag.dart` (+117), `trip_service.dart` | Proposed Change | G2; G3; T3d; BCT-07; PC-18; PC-19 |
| CH-105 | Clearer wording about rewards | `rewards_screen.dart` | Proposed Change | G4; T4d; TD-15; RV-R11; PC-30 |
| CH-106 | Address and "Get directions" on Wanted listings | `community.dart` | Proposed Change | G3; G5; T2b; T2c; PC-24 |
| CH-107 | Documents updated; 2 December audit added | `AGENTS.md`, `docs/audit-2026-12-02.md` (220 lines), `branch-changelog.md`, `changelog.md`, `main-comparison.md`, `sorty-audit.md` | Out-of-date documents; record the audit | G7; ~RV-X7 |

### 4.14 `ea09a34` (3 Dec): medium Proposed Changes

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-108 | Damage in two steps: yes or no, then kind and severity; tears ask how many and how big separately | `sort_clothes.dart` (+269) | Participants confused count with size | G1; G7; T3a; TD-08; PC-09; P4 |
| CH-109 | Optional size and colour on Sort | `sort_clothes.dart`, `sort_data.dart`, `sort_service.dart` | Needed for Up for grabs filters | G5; G7; TD-20; PC-26; P3 |
| CH-110 | Pop-up after "Yes": a small map, the nearest matching spot, its address and distance, "Check hours before you go"; "Save to my bag for later" as the main button and "Get directions" as a link | `sort_result.dart` (+321) | Know where to go straight away; one main action | G3; G2; T2c; T2d; RB4; BCT-07; BCT-09; TD-11; ~TD-02; ~TD-12; RV-R8; PC-15; ~PC-17; P1; P4; ~RV-C2 |
| CH-111 | "Not quite right" asks the reason from a list, then "What will you do instead?", which becomes the item's label | `lib/widgets/reject_reason_sheet.dart` (+75) | Tell apart a wrong option, a wrong assessment and practical barriers; no dead end | G1; G7; T3c; RB7; BCT-15; RV-B1; PC-16; TA-RQ2 |
| CH-112 | "Decide later" option, with a suggested date 30 days out and no reminder | `sort_result.dart`; `sort_record.dart` (`decideBy`) | Uncertainty leads people to keep clothes; reminders need consent | G1; G2; T1; T1e; TD-22; TD-D2; RV-R17; EC-E3; P8; EC-E10 |
| CH-113 | "Keep" splits into "Keep wearing it" and "Keep as a keepsake" | `sort_result.dart`; `sort_record.dart` (`keepsake`) | Sentimental items need no prompt to wear them | G1; G6; T1b; TD-22; RV-R17; EC-E3; P3; P5; P6 |
| CH-114 | "Rejected" filter removed from My clothes | `my_sorts.dart`, `home.dart` | Proposed Change; the word felt negative | G8; T3e; PC-22 |
| CH-115 | Edit an item's name, type, size and colour | `my_sorts.dart` (+148), `sort_record.dart` | Let people name their own items | G8; G7; T3c; T3e; PC-20; P6 |
| CH-116 | Uses the phone's location for the map centre, nearest-first order, trip order and distances; works without permission too | New `lib/services/location_service.dart` (53 lines); `map.dart`, `clear_out_bag.dart`, `community.dart` | Distances were measured from downtown Vancouver | G3; G6; G9; T2c; TD-13; RV-C1; RV-R9; PC-04; ~PC-03; P4 |
| CH-117 | Tab bar stays on pages opened from a tab; tapping the current tab returns to its start | `main_navigation.dart` (+77), `settings_screen.dart` | Proposed Change | G8; RV-R12; PC-01 |
| CH-118 | Up for grabs: search, and type, size and colour filters; colour on sample posts | `community.dart` (+159), `demo_wishlists.dart` | Find relevant items | G5; T5b; TD-20; RV-R15; PC-26; P3 |
| CH-119 | Deleting a finished item also removes its name | `sort_service.dart` | A name is personal detail | G9 |
| CH-120 | Export: columns for name, size, colour, "not quite right", what's off, keepsake and decide-by; counts of "decide later" | `export_study_data.py` (+12) | Keep the research data complete | G7; RP-RQ1; TA-RQ2 |
| CH-121 | Tests for the medium changes | New `test/m_changes_test.dart` (129 lines); `sort_flow_test.dart` (+144) | Cover the new behaviour | G10 |

### 4.15 `ea09a34` (3 Dec): brands, equal boxes, iOS

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-122 | Brand list grew from about 30 to about 120 names, with common spellings ("levis", "tnf") | `decision_service.dart` (+95) | Your request; more items get a brand-based price. Prices are my rough estimates, not checked figures, and they change advice | G1; T1d; BCT-02; !G6; ~TD-D1 |
| CH-123 | Brand field suggests matching brands as you type | `sort_clothes.dart` | Your request; faster entry, consistent spelling | G8; G1; G7 |
| CH-124 | "Why this decision" no longer splits a point after "Dr." in "Dr. Martens" or "RW&Co." | `sort_result.dart` | "Dr." and "Martens" appeared as separate points | G8; G6; T3b |
| CH-125 | Boxes in a row stay the same height: labels take a set number of lines | New `LinesText` in `soft_ui.dart`; labels on Home, Profile, Community, Rewards, Map, Your impact, link cards, My clothes | Your request; boxes grew when text wrapped | G8 |
| CH-126 | Wanted cards restacked: header row, a "Looking for" block, then address, distance and "Get directions"; narrower layout below 300 px | `community.dart` (`_wishlistTile`) | Your request; the icon sat centred in a tall left column | G8; T2b |
| CH-127 | Google Maps on iOS moved from CocoaPods to Swift Package Manager | `ios/Podfile`, `Podfile.lock`, `project.pbxproj` | **Not recorded.** *Inferred:* Flutter tooling. Not built | G10 |

### 4.16 `737efcf` (3 Dec): large changes

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-128 | Change what you'll do with an item after accepting, including a finished one, without rescanning | New `lib/services/item_change.dart`; `my_sorts.dart`: "What you'll do" card, `ChangeOptionSheet`. Locked when the item is deleted, QR-checked-in or claimed. Clears the planned trip if the destination changes, and takes it off Up for grabs unless the option is still to give it away | Decisions should be editable; finished items can go back to To do | G1; G2; G7; T3c; T1e; TD-01; RV-B2; RV-R3; PC-20; PC-21; TA-RQ2; P3; P6 |
| CH-129 | The first answer is kept, and every change is logged | `sort_record.dart`: `firstChoice`, `changeCount`, `copyWith` that can clear fields; `optionChanges` list in Firestore | Changing an option mustn't overwrite what the participant first chose | G7; G10; RP-RQ1 |
| CH-130 | Export: "followed advice" uses the first answer; new `first_chose`, `times_changed`, `last_changed_at` and `changed_option_later` | `study/export_study_data.py`; 2 new tests | Report both the first decision and later changes | G7; RP-RQ1; RB3; TA-RQ2 |
| CH-131 | Up for grabs handover: a 6-character pick-up code, a 7-day limit, "I've dropped it off", "I picked it up", and cancel or release by either side; owners see "Someone claimed your …" on Home | New `lib/services/claim_service.dart`; the code sits in `sorts/{id}/handover/code`, readable only by the two people; `community.dart` My claims grouped by stage; `my_sorts.dart` handover card; `home.dart` notices | Both people confirm the handover; claims can't block an item forever; the owner is told | G5; G9; G2; T5c; T5d; TD-17; TD-18; RV-B6; RV-R13; PC-27; EC-E7; P2; P5; P8; EC-E10 |
| CH-132 | Public profiles you choose to turn on: a name, photo, profile type and a line about you; never your email or location | New `lib/services/profile_service.dart`, `lib/screens/public_profile.dart`; switch in `profile_page.dart`; stored in `profiles/{uid}` | Knowing who is listing builds trust; see all of one person's items | G5; G9; T5d; PC-25; PC-26; UF-C4; P3 |
| CH-133 | Listings show who listed them, with "Their items" and Message | `community.dart`: `_lister` | Identity and contact for an item | G5; T5c; T5d; PC-25; P3 |
| CH-134 | Messages between two people, with a safety banner, block and report; blocked people's posts hidden; Messages button with an unread badge on Home and Community | New `lib/services/chat_service.dart`, `lib/screens/chat.dart` (`InboxScreen`, `ChatScreen`, `ReportSheet`, `MessagesButton`); `chats/{a_b}/messages`; `reports` | Arrange handovers safely; block and report protect people | G5; G9; T5a; T5c; T5d; PC-25; TD-DF-chat; P3; P8; EC-E6; EC-E10 |
| CH-135 | Rules for claims, handover codes, profiles, chats, messages and reports | `firestore.rules` | Only the right people can read or change each document. **Untested** | G9; RV-X1 |
| CH-136 | Account button removed from the Home and Community headers | `home.dart`, `community.dart` | Your request | G8 |
| CH-137 | Screen readers can now activate 9 buttons that weren't announced as tappable; two tap areas raised from 40 and 44 px to 48 px | `home.dart`, `profile_setup.dart`, `community_hub.dart`, `sort_clothes.dart`, `community_feed.dart`, `soft_ui.dart`; new button check in `test/accessibility_test.dart` | Found while testing the lister row | G8 |
| CH-138 | Fix for an error drawing the "Up for grabs" switch on the item page | `my_sorts.dart`: switch wrapped in a transparent `Material` | Flutter assertion | G10 |
| CH-139 | Tests for the large changes | New `test/l_changes_test.dart` (24 tests); `layout_test.dart` (+8 at 320 px); `accessibility_test.dart` (+7 screens); fakes in `test/helpers.dart` | Cover the new behaviour | G10; G8 |

### 4.17 `737efcf` (3 Dec): goal of 1, season goals, honest "working out" step, pinned bag card

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-140 | The Home goal offers 1, 3, 5 or 10 things, and "This week" or "This season" (90 days); the card shows when a season goal ends | `app_user.dart`: `ClearOutGoal.period`, `days`, `endsAt`, `targets`; `home.dart` nudge, card and editor; `user_service.dart` saves `period`; `rewards_service.dart` counts check-ins up to `endsAt`; `rewards_screen.dart` | A smaller first step and a goal that fits seasonal clear-outs. 90 days is a design choice. The card keeps one height whichever is picked: the question stays on one line, shrinking slightly on narrow phones rather than wrapping, and "A week is 7 days. A season is 3 months." is always shown (your request) | G2; G4; T3d; RB2; BCT-05; TD-21; RV-R16; EC-E4; P2 |
| CH-141 | A goal of 1 earns a 25-point bonus instead of 100 | `RewardsService.goalPoints`, `pointsGoalOfOne`; `GoalResult.points`; Rewards "How to earn" row | Otherwise one check-in would earn 150 points every week | G4; G6; T4d; BCT-11; RV-R11 |
| CH-142 | The step after Scan now is "Working out your result": it says "From the damage and brand you entered. Photos aren’t assessed.", has no percentage and lasts 0.9 s instead of 1.6 s | `sort_clothes.dart`: `_analysisCard`, controller duration | The "Analysis" heading and percentage implied the photos were examined. Kept because it was added on purpose on 1 December | G6; G8; T3b; RV-A2; UF-S7; EC-E1 |
| CH-143 | Export and session log read the goal period and bonus; `goals.csv` gains `period` and `checked_in_in_period` | `study/export_study_data.py`: `goal_days`, `goal_points`; `study/session_log.py` | Keep study data matching the app | G7; RP-RQ1; TA-RQ2 |
| CH-144 | Tests for season goals, goal targets and bonus, saved period, nudge hiding, the new step's wording and the export helpers | `test/rewards_service_test.dart` (+5), `test/sort_flow_test.dart`, `study/test_export_study_data.py` (+1). The Home goal card isn't tested: Home needs a signed-in user | Cover the new behaviour | G10 |
| CH-145 | My clothes: the clear-out bag card sits just above the tab bar and stays pinned while the items scroll behind it | `my_sorts.dart`: card moved into a `Stack` over the grid, with elevation; grid bottom padding grows by the card's height; `MySortsScreen(records:)` for tests; new pinned-card test in `test/layout_test.dart` | Your request; keep the bag in reach while scrolling | G2; G8; T3d; BCT-07 |

### 4.18 `63e99a3` (3 Dec): equal option tiles

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-146 | Result: the five option tiles are the same height. Descriptions shortened to about two lines each; Repair went from about five lines to two ("Mend it with a tailor, or at a repair café where volunteers help.") | `sort_result.dart`: descriptions in `LinesText` (2 lines), impact line 1 line; the selected tile's padding drops 1 px to offset its 2 px border; new equal-height test in `test/layout_test.dart` | Your request: the Repair tile was bloated. The fabric-shaver tip still shows under "Why this decision" when pilling is entered | G8; G1; T3a; UF-N12 |

### 4.19 Uncommitted (3 Dec): DreamStill palette and language

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-147 | The whole app uses the dreamstill.ca palette in place of the purple and lilac one: forest green for buttons and links, dark ink text, cream page, lime highlights, and coral, gold, pink, sky, mint and lavender for tiles. Each pastel has a darker shade for text | `lib/theme/figma.dart`: brand colours (`forest #064D3B`, `ink #17342A`, `lime #D7EF70`, `leaf`, `coral`, `gold`, `pink`), surfaces (`page #FFF9ED`, `paper`, `field`, `skeleton`), pale tiles (`limeSoft`, `mint`, `sky`, `pinkSoft`, `goldSoft`, `lavenderSoft`) and text shades (`inkSoft`, `muted`, `leafText`, `skyText`, `goldText`, `coralText`, `pinkText`, `lavenderText`); `app_colors.dart` points its old names at them; about 40 screens had hard-coded colours (`#4C8059`, `#4376BA`, `lavenderDark`, `orangeText`, `greenText`) replaced by tokens | Your request: the app is based on the DreamStill website. The pastels are backgrounds only; every text shade reaches 4.5:1 on white, the page and its own tile | S10-2; OC-8; G8; DS-PAL; FW-VIS; P6 |
| CH-148 | Each option has its own colour, the same everywhere: Resell leaf green, Donate sky blue, Recycle gold, Repair coral, Keep lavender | `Figma.decision()`; `sort_result.dart` `decisionColor` | One colour per outcome; white text on each is above 5:1, so the result card still reads | G8; G1; DS-PAL |
| CH-149 | Contrast checks cover the new colours | `test/contrast_test.dart` rewritten for the tokens. A pair for `inkSoft` on pink failed; nothing uses it, so the test now checks ink on pink and `inkSoft` on `pinkSoft` | Keep every text and background pair at WCAG AA | G8; G10 |
| CH-150 | The site's wording: the start screen says "Every garment deserves a next best life." and "Sort better, waste less."; "second life" became "next best life" on the Home hero, the Community intro and the share text | `welcome/start.dart`, `home.dart`, `community_hub.dart`, `share_screen.dart` | Your request to reuse the site's language | S10-2; OC-8; DS-LANG; FW-01; P6 |
| CH-151 | Brand document: how each site colour maps to the app, the rules for using them, the site's tone and phrases, and the site's own figures, which disagree between pages (4,000+ garments, 2,500+ lbs, 500+ participants) | New `docs/dreamstill-brand.md` | Record the mapping; stop unchecked figures being copied into the app | G6; G7; DS-PAL; DS-LANG; DS-UI |

### 4.20 Uncommitted (3 Dec): the website's card and UI style (outlines replaced on 4 Dec)

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-152 | Cards, buttons, chips and fields took the site's look: pill buttons, lime selected chips, a coral dot before group labels, white fields, a lime pill behind the current tab and a raised forest Sort button. At first cards also had dark ink outlines and a hard offset shadow; **those were replaced by CH-175** | `figma.dart`: `pill`, `secondaryButton`, `card()`; `soft_ui.dart`: `StatusPill`, `CornerBlob`, `GroupLabel` with a coral dot, `PressableCard` (sinks while pressed, still under reduced motion), `TagChip`, `softInput`, `primaryButton`; `app_theme.dart` button, chip, input, card and snackbar themes; `main_navigation.dart` bar | Your request to follow the website's cards and UI elements | G8; S10-2; OC-8; DS-UI |
| CH-153 | Home's green "Ready to sort your clothes?" card: the elements sit flush with the card. A pink circle peeks over the top-right corner, a "Give it a next best life" pill sits top left, the heading leaves room for the circle, and the button is cream with dark text | `home.dart` `_SortHero`: `CornerBlob(size: 120)`, `StatusPill`, heading padded 56 px on the right, `mainAxisSize.min` | Your request: the elements weren't flush with the box | G8; DS-UI; S10-2 |
| CH-154 | Tests load the extra-bold font weight used by buttons | `test/flutter_test_config.dart` preloads weight 800; `accessibility_test.dart` maps it to Roboto Bold | Font loading timed out in tests | G10 |

### 4.21 Uncommitted (3–4 Dec): the Figma wireframes read and documented

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-155 | All 15 wireframes in "Sorty app screens" are written up: what each screen shows, the interview codes it cites, how it differs from the app, the new features it implies, the decisions it needs and its visual spec | New `docs/figma-wireframe-features.md`, `docs/figma/wireframes-overview.png`; read from the `.fig` export `docs/design/wireframes/Sorty app screens.fig` (untracked), because the Figma site refuses automated access | Your request: document the features in the screens without building them | G7; FW-NAV; FW-01; FW-02; FW-03; FW-04; FW-05; FW-06; FW-07; FW-08; FW-09; FW-10; FW-11; FW-12; FW-13; FW-14; FW-15; FW-VIS |

### 4.22 Uncommitted (4 Dec): wireframe changes that needed no decision

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-156 | "Wanted" became "Needed": the Community segment, and "Needed by N sample organizations" on the result. Not "Needed nearby": Community isn't sorted by distance | `community.dart`, `demo_wishlists.dart` (`wantedLabel`) | Wireframes 3 and 8; participants misread "Wanted". A test (`community_bag_test.dart`) forbids "nearby" there | FW-03; FW-08; T2b; G6; ~PC-13; P7; P8 |
| CH-157 | "My clothes" became "My closet": the tab, the Home tile, the page title and messages | `main_navigation.dart`, `home.dart`, `my_sorts.dart`, `sort_result.dart` | Wireframes 9 and the tab bar | FW-09; FW-NAV; G8; T3e |
| CH-158 | The accept button reads "Go with Donate" (or the chosen option), and "I’ll keep it" for Keep. "Not quite right" stays, because it opens the feedback form | `sort_result.dart` `_acceptLabel`; labels in the tests | Wireframe 3; gentler wording | FW-03; TD-03; PC-12; G8; T3e; P5 |
| CH-159 | Home sort card: "Takes about a minute." added. The 4 December wording "Snap a photo of something you’re done with and we’ll suggest…" implied photos drive the advice, so it now reads "Tell us about something you’re done with and we’ll suggest what to do with it. Takes about a minute." | `home.dart` `_SortHero` | Wireframe 1. Photos aren't assessed, so the wireframe's "Snap a photo" isn't used | FW-01; G8; G6; RV-A2; T2c |
| CH-160 | Sort screen: "Step 1 of 2 · Photos of both sides, then a few details." | `sort_clothes.dart` | Wireframe 2; say how long it is | FW-02; G8; T3a |
| CH-161 | Clear-out bag plan card: "+50 pts for each item you check in." | `clear_out_bag.dart`, from `RewardsService.pointsCheckIn` | Wireframe 4; say what checking in earns | FW-04; G4; T4d; BCT-11; TD-15 |
| CH-162 | Your impact: water saved also shows "≈ N showers" (65 L a shower), with the source added to "How we calculated this" | `impact_service.dart`: `litresPerShower`, `showersLabel()`, US EPA WaterSense in `sourcesText`; `stats_screen.dart` | Wireframe 6: comparisons make kg and litres easy to picture | FW-06; TD-14; G4; G6; T4a; T4b; BCT-10; RV-R10; P5; P8 |
| CH-163 | My closet opens with "N hangers freed up · from M items you sorted" | `my_sorts.dart`, `ImpactService.hangersFreed` | Wireframe 9 | FW-09; G4; T4a; BCT-12 |
| CH-164 | The wireframe document lists what was applied and why "nearby" and the damage chips weren't | `docs/figma-wireframe-features.md` "Applied so far" | Record it | G7 |

### 4.23 Uncommitted (4 Dec): each item is in one stage, so flows can't collide

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-165 | Every item is in exactly one stage (undecided, decide later, planned, handover, kept, done, deleted), and only that stage's actions are offered | New `lib/services/item_flow.dart` (`ItemStage`, `ItemFlow.stage`, `changeLockedReason`, `onlyUndo`, `inBag`, `canMarkDone`, `canList`, `canEditDetails`, `canRename`, `canDelete`, `canBeClaimed`); `item_change.dart` delegates to it | Your request: a sold item could still be edited and changed, and accepting one option didn't close the others | G10; G7; G2; T3c |
| CH-166 | A done item (sold, donated, recycled, repaired) can only be undone with "Not done yet?", not switched to another option. Checked-in and handed-over items can't change at all | `ItemChange.choicesFor`; `my_sorts.dart`: the button reads "Not done yet?" and the sheet's heading and text change | It really left the house, or it didn't; switching would corrupt the record | G7; G6; T3c; T4c |
| CH-167 | Item page: "I dropped it off" only for planned items in the bag; the Up for grabs switch only for planned items; type, size and colour freeze once done or claimed (the name can always change); each handler checks again | `my_sorts.dart` `SortDetailScreen`, `_EditSheet(lockDetails:)` | They set the item's impact and what a claimer expects | G7; G5; G10; T5c |
| CH-168 | A claimed item leaves the clear-out bag, so it can't be dropped off elsewhere or checked in for points. Kept, done or deleted items with an old "listed" flag no longer show in Up for grabs. A claim is refused unless the item is listed, planned and not the claimer's own | `sort_record.dart` `inBag`, `onBoard`; `claim_service.dart` transaction uses `ItemFlow.canBeClaimed` | Two flows could act on the same item | G5; G2; T5c; T5d; RV-B7; RV-R13 |
| CH-169 | Result screen: after "Decide later", the other options, offering and "Not quite right" close, with the note "offering it is paused"; after accepting, the option is fixed; a done item can't be offered; Keep clears a wishlist offer | `sort_result.dart`: `_decided`, `_canPickOption`, `_canOffer`, `_canComplete`; handlers guarded | Accepting one option should close the others | G7; G1; T3c; RV-R4 |
| CH-170 | Tests for stages, locks, the item page and the result screen | New `test/item_flow_test.dart` (16 tests) | Cover the new behaviour | G10 |

### 4.24 Uncommitted (4 Dec): onboarding and clear-out reminders

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-171 | Three short steps after sign-up, shown once: "Tell us about it. Sorty suggests its next best life." (for anyone who wants to clear out slowly; not the wireframe's "Snap it", because photos aren't assessed), "Get a plan you can actually follow." and "Make it yours." Skip on every step goes to Home; "Start sorting" opens the Sort tab. If the app closes part-way, they show again next launch. Signing in to an existing account never shows them | New `lib/screens/welcome/onboarding.dart`; `main_navigation.dart` shows it in place of the tabs; `auth_service.dart` `justSignedUp` and `UserService.markNeedsOnboarding`; `finishOnboarding` saves `needsOnboarding: false` and `onboardedAt` | Wireframes 13–15; your choice of "after sign-up, first run only" | S10-3; FW-13; FW-14; FW-15; OC-2; OC-10; S10-2; G8; G6; RV-A2; RB2; P1; P5; P6; P7; P8 |
| CH-172 | Step 3 asks how often to be nudged: Seasonal (default), Quarterly, Monthly or Off. After "Not now" or a goal, Home's clear-out prompt stays away until the next month, quarter or season (and at least until a running goal ends). Off removes it, though a running goal still shows. Accounts with no choice keep the 7-day rule. The small card now says "No clear-out goal right now" | `app_user.dart`: `nudgeFrequency`, `NudgeFrequency` (`nextAfter`, `nextSeasonStart`), `ClearOutGoal.hidesNudgeFor`; `home.dart` `_goalOrNudge`, `_nudgeOff` | Your choice: the answer drives the Home prompt. Nothing is sent by push or email | FW-15; FW-10; ~TD-D2; T5e; T3e; BCT-04; RB2; G2; P4; P8 |
| CH-173 | Settings has a "Clear-out reminders" row showing the current choice; it opens a sheet to change it, and Home updates straight away | `settings_screen.dart`; new `lib/widgets/nudge_frequency_sheet.dart`; `UserService.saveNudgeFrequency`; `MainNavigation.userListenable` | Wireframe 10: change it later | FW-10; T3e; T5e; G8 |
| CH-174 | Tests for the frequencies, prompt timing, onboarding steps, Skip, first run and the Settings sheet | New `test/onboarding_test.dart` (13 tests) | Cover the new behaviour | G10 |

### 4.25 Uncommitted (4 Dec): borderless cards

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-175 | Hard outlines are gone. Cards are set apart by spacing, a light blurred shadow and subtle fills: white or pastel cards lift off the page, tiles inside them are flat fills, buttons and pills have no outline, the tab bar is white with a soft shadow above it, the Home hero has no outline, and the result's selected option is a flat lime tile with a filled radio | `figma.dart`: `Figma.surface()` replaces `sticker()`, `lift` and `liftSmall` replace `hardShadow`, `pill` has no side, `card()` has no outline; `inkSide`, `softSide` and `stroke` removed; `soft_ui.dart`, `app_theme.dart` (cards elevation 2); outlines removed in about 30 screens, including info boxes, chat rows and bubbles, badges and photo slots | Your request: "remove hard background borders … proper spacing, light elevation and subtle background fills". A deliberate move away from the site's outlined style | G8; FW-VIS; !DS-UI |
| CH-176 | Controls keep a thin, quiet edge: text fields, unselected chips and outlined buttons. Selected chips are a lime fill with no edge | `Figma.edge #7F8D85`, `fieldSide`, `chipSide(selected)`; 5 new edge pairs in `test/contrast_test.dart` | WCAG 1.4.11 asks for a 3:1 boundary on controls; a white field on the cream page is 1.05:1 | G8; G10 |
| CH-177 | More space between stacked cards: Settings and Profile rows 10 → 12 px, the Rewards badge grid 10 → 12 px | `settings_screen.dart`, `profile_page.dart`, `rewards_screen.dart` | Without outlines, gaps separate the cards | G8 |
| CH-178 | Brand document's card section rewritten for the borderless style; the wireframe document's shadow notes updated | `docs/dreamstill-brand.md` §1b, `docs/figma-wireframe-features.md` | Record it | G7 |

### 4.26 Uncommitted (4 Dec): documents organised into folders

| ID | Change | Technical detail | Why | Maps to |
|---|---|---|---|---|
| CH-179 | The 34 files in `docs/` are grouped into `research/` (plan, transcripts, coding, thematic analyses, evidence log), `planning/` (to-do list and its screenshots, review and change plan, roadmap), `reviews/` (audits and comparisons), `changelog/` and `design/` (brand, wireframe write-up, original Figma frames, new wireframes). A new `docs/README.md` says what each file is and where to start. File names are unchanged | Tracked files moved with `git mv`; every relative link in the documents rewritten (about 70); the comment in `lib/theme/figma.dart` updated. One link was already broken: `reviews/sorty-audit.md` points to `result_screen.dart`, deleted in CH-001 | Your request: organise the folder. Participant data now sits together in `research/`, which makes it easier to protect | G7; G9; G10 |

## 5. Indexes: which changes map to each code

Generated from the **Maps to** cells in section 4. **Supports** lists changes that serve the item; **Partly** lists changes that partly meet it; **Works against** lists changes that conflict with it. A theme’s row includes the changes mapped to its facets. A code with no changes is a gap: nothing on the branch addresses it yet.

### 5.1 App goals

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| G1 | Decide: help people choose a sensible destination for each item, with reasons they can… | CH-002, CH-003, CH-004, CH-005, CH-020, CH-021, CH-041, CH-049, CH-050, CH-053, CH-056, CH-075, CH-076, CH-096, CH-108, CH-111, CH-112, CH-113, CH-122, CH-123, CH-128, CH-146, CH-148, CH-169 | — | — | 24 |
| G2 | Follow through: turn a decision into a finished drop-off, sale, gift or keep | CH-006, CH-019, CH-022, CH-023, CH-024, CH-030, CH-034, CH-045, CH-054, CH-069, CH-103, CH-104, CH-110, CH-112, CH-128, CH-131, CH-140, CH-145, CH-165, CH-168, CH-172 | — | — | 21 |
| G3 | Convenience: make the nearest suitable route easy to find and use | CH-008, CH-009, CH-010, CH-022, CH-033, CH-077, CH-104, CH-106, CH-110, CH-116 | — | — | 10 |
| G4 | Motivation and return: visible, believable results and proportionate rewards | CH-003, CH-006, CH-007, CH-025, CH-026, CH-029, CH-036, CH-063, CH-064, CH-077, CH-105, CH-140, CH-141, CH-161, CH-162, CH-163 | — | — | 16 |
| G5 | Safe, useful community exchange: wishlists, Up for grabs, events and tips that feel opt… | CH-009, CH-011, CH-012, CH-026, CH-032, CH-033, CH-044, CH-062, CH-066, CH-078, CH-079, CH-082, CH-083, CH-095, CH-106, CH-109, CH-118, CH-131, CH-132, CH-133, CH-134, CH-167, CH-168 | — | — | 23 |
| G6 | Honesty: never claim the app does something it doesn't, and source every figure | CH-002, CH-006, CH-007, CH-018, CH-021, CH-024, CH-029, CH-049, CH-053, CH-058, CH-059, CH-060, CH-061, CH-063, CH-064, CH-066, CH-075, CH-076, CH-081, CH-096, CH-113, CH-116, CH-124, CH-141, CH-142, CH-151, CH-156, CH-159, CH-162, CH-166, CH-171 | — | CH-087, CH-122 | 33 |
| G7 | Research data integrity: record what participants actually chose and did, completely an… | CH-004, CH-005, CH-006, CH-012, CH-013, CH-014, CH-016, CH-017, CH-024, CH-027, CH-028, CH-030, CH-031, CH-034, CH-039, CH-040, CH-041, CH-042, CH-044, CH-046, CH-048, CH-049, CH-052, CH-055, CH-057, CH-070, CH-094, CH-107, CH-108, CH-109, CH-111, CH-115, CH-120, CH-123, CH-128, CH-129, CH-130, CH-143, CH-151, CH-155, CH-164, CH-165, CH-166, CH-167, CH-169, CH-178, CH-179 | — | — | 47 |
| G8 | Accessibility and usability: readable, reachable and understandable for everyone, on sm… | CH-008, CH-015, CH-036, CH-050, CH-051, CH-053, CH-054, CH-056, CH-065, CH-066, CH-067, CH-068, CH-071, CH-072, CH-073, CH-074, CH-084, CH-085, CH-086, CH-088, CH-090, CH-091, CH-092, CH-098, CH-099, CH-100, CH-101, CH-102, CH-103, CH-114, CH-115, CH-117, CH-123, CH-124, CH-125, CH-126, CH-136, CH-137, CH-139, CH-142, CH-145, CH-146, CH-147, CH-148, CH-149, CH-152, CH-153, CH-157, CH-158, CH-159, CH-160, CH-171, CH-173, CH-175, CH-176, CH-177 | — | — | 56 |
| G9 | Privacy and security: people see only what they should; no secrets or personal data exp… | CH-029, CH-031, CH-035, CH-038, CH-043, CH-048, CH-078, CH-079, CH-083, CH-095, CH-097, CH-116, CH-119, CH-131, CH-132, CH-134, CH-135, CH-179 | — | CH-085, CH-094 | 20 |
| G10 | Reliability, performance and maintainability: saves don't fail silently, the app starts… | CH-001, CH-014, CH-027, CH-035, CH-037, CH-046, CH-047, CH-052, CH-055, CH-057, CH-071, CH-074, CH-080, CH-089, CH-090, CH-091, CH-093, CH-121, CH-127, CH-129, CH-138, CH-139, CH-144, CH-149, CH-154, CH-165, CH-167, CH-170, CH-174, CH-176, CH-179 | — | — | 31 |

### 5.2 Research questions

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| RP-RQ1 | What stops people following through on getting rid of clothes responsibly? | CH-005, CH-006, CH-013, CH-016, CH-017, CH-039, CH-070, CH-120, CH-129, CH-130, CH-143 | — | — | 11 |
| RP-RQ2 | How can behaviour change techniques in an app reduce those barriers? | CH-002, CH-016, CH-017, CH-039 | — | — | 4 |
| TA-RQ1 | What motivates young adults (18–29, Metro Vancouver) to use circular apps to get rid of… | CH-009 | — | — | 1 |
| TA-RQ2 | How do they respond to the app's behaviour change features, and what would make them ke… | CH-005, CH-070, CH-111, CH-120, CH-128, CH-130, CH-143 | — | — | 7 |

### 5.3 Themes and facets

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| T1 | Uncertainty about clothing's future makes people keep it (8/8, 44 codes) | CH-002, CH-003, CH-020, CH-021, CH-041, CH-096, CH-112, CH-113, CH-122, CH-128 | — | — | 10 |
| T1a | Possible future repair or restyling | CH-021 | — | — | 1 |
| T1b | Sentimental meaning | CH-021, CH-113 | — | — | 2 |
| T1c | Not knowing what happens at the destination | CH-096 | — | — | 1 |
| T1d | Unsure of the item's value or condition | CH-002, CH-003, CH-020, CH-041, CH-122 | — | — | 5 |
| T1e | Passive postponement | CH-112, CH-128 | — | — | 2 |
| T2 | Known people and nearby routes make giving away easier (8/8, 54 codes) | CH-009, CH-010, CH-022, CH-033, CH-058, CH-059, CH-106, CH-110, CH-116, CH-126, CH-156, CH-159 | — | — | 12 |
| T2a | Known recipients | CH-009, CH-033 | — | — | 2 |
| T2b | Verified local demand ("wanted by 2 nearby") | CH-009, CH-058, CH-059, CH-106, CH-126, CH-156 | — | — | 6 |
| T2c | Practical access and low effort | CH-010, CH-022, CH-106, CH-110, CH-116, CH-159 | — | — | 6 |
| T2d | Credible routes | CH-010, CH-033, CH-110 | — | — | 3 |
| T3 | Clear guidance helps people choose and finish (8/8, 95 codes) | CH-002, CH-004, CH-005, CH-006, CH-019, CH-020, CH-022, CH-023, CH-030, CH-031, CH-041, CH-045, CH-049, CH-050, CH-051, CH-053, CH-054, CH-056, CH-069, CH-075, CH-076, CH-098, CH-101, CH-102, CH-104, CH-108, CH-111, CH-114, CH-115, CH-124, CH-128, CH-140, CH-142, CH-145, CH-146, CH-157, CH-158, CH-160, CH-165, CH-166, CH-169, CH-172, CH-173 | — | — | 43 |
| T3a | Decision support | CH-002, CH-004, CH-041, CH-049, CH-050, CH-051, CH-098, CH-102, CH-108, CH-146, CH-160 | — | — | 11 |
| T3b | Visible reasoning that fits their own judgement | CH-020, CH-053, CH-075, CH-076, CH-124, CH-142 | — | — | 6 |
| T3c | Decisions they can change | CH-005, CH-111, CH-115, CH-128, CH-165, CH-166, CH-169 | — | — | 7 |
| T3d | Follow-through tools: calendar, reminders, goals | CH-006, CH-019, CH-022, CH-023, CH-030, CH-045, CH-054, CH-069, CH-104, CH-140, CH-145 | — | — | 11 |
| T3e | Control and plain terms | CH-030, CH-031, CH-045, CH-056, CH-101, CH-114, CH-115, CH-157, CH-158, CH-172, CH-173 | — | — | 11 |
| T4 | Visible results and practical rewards bring people back (8/8, 37 codes) | CH-006, CH-007, CH-024, CH-025, CH-026, CH-029, CH-060, CH-063, CH-064, CH-105, CH-141, CH-161, CH-162, CH-163, CH-166 | — | — | 15 |
| T4a | Visible impact | CH-007, CH-026, CH-162, CH-163 | — | — | 4 |
| T4b | Believable calculations | CH-007, CH-060, CH-063, CH-162 | — | — | 4 |
| T4c | Confirmation that it's done | CH-006, CH-024, CH-166 | — | — | 3 |
| T4d | Proportionate rewards | CH-025, CH-029, CH-064, CH-105, CH-141, CH-161 | — | — | 6 |
| T5 | People join exchanges when they feel safe, useful and optional (7/8, 31 codes) | CH-009, CH-011, CH-026, CH-032, CH-044, CH-061, CH-062, CH-066, CH-078, CH-079, CH-082, CH-083, CH-095, CH-118, CH-131, CH-132, CH-133, CH-134, CH-167, CH-168, CH-172, CH-173 | — | — | 22 |
| T5a | Company and accountability | CH-011, CH-078, CH-083, CH-134 | — | — | 4 |
| T5b | Relevant listings and events | CH-009, CH-026, CH-062, CH-078, CH-082, CH-118 | — | — | 6 |
| T5c | Clear language and handover | CH-032, CH-066, CH-131, CH-133, CH-134, CH-167, CH-168 | — | — | 7 |
| T5d | Safety and control | CH-009, CH-032, CH-044, CH-079, CH-095, CH-131, CH-132, CH-133, CH-134, CH-168 | — | — | 10 |
| T5e | Only relevant notifications | CH-061, CH-172, CH-173 | — | — | 3 |

### 5.4 Codes outside the themes

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| OC-1 | Marketing-heavy design | — | — | — | 0 |
| OC-2 | Beginners | CH-171 | — | — | 1 |
| OC-3 | Fear of missing out on thrift finds | — | — | — | 0 |
| OC-4 | Limited emotional engagement | — | — | — | 0 |
| OC-5 | Reliable functioning | CH-055, CH-080 | — | — | 2 |
| OC-6 | Account without action | — | — | — | 0 |
| OC-7 | Limited use of platforms | — | — | — | 0 |
| OC-8 | Branding visibility | CH-068, CH-086, CH-147, CH-150, CH-152 | — | — | 5 |
| OC-9 | Multipurpose app | — | — | — | 0 |
| OC-10 | Entry-level users | CH-171 | — | — | 1 |
| OC-11 | Moderate usability | — | — | — | 0 |

### 5.5 Barriers

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| RB1 | Not knowing what to do with an item | CH-002, CH-003, CH-004, CH-005, CH-020, CH-050 | — | — | 6 |
| RB2 | Not thinking about it | CH-019, CH-045, CH-140, CH-171, CH-172 | — | — | 5 |
| RB3 | Intending but not doing it (the intention–behaviour gap) | CH-006, CH-023, CH-024, CH-130 | — | — | 4 |
| RB4 | Hassle | CH-010, CH-022, CH-110 | — | — | 3 |
| RB5 | Low motivation | CH-007, CH-025 | — | — | 2 |
| RB6 | Trust and community | CH-009 | — | — | 1 |
| RB7 | Not knowing what gets in the way (for the research) | CH-005, CH-111 | — | — | 2 |

### 5.6 Behaviour change techniques

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| BCT-01 | Recommendation with a reason | CH-002, CH-020 | — | — | 2 |
| BCT-02 | Price information (resale range) | CH-003, CH-020, CH-122 | — | — | 3 |
| BCT-03 | A choice of options, including Keep | CH-005, CH-021 | — | — | 2 |
| BCT-04 | Prompt (seasonal nudge) | CH-019, CH-172 | — | — | 2 |
| BCT-05 | Goal setting (weekly goal) | CH-019, CH-030, CH-045, CH-140 | — | — | 4 |
| BCT-06 | Commitment: impact counts only when done | CH-006 | — | — | 1 |
| BCT-07 | Action planning, with a reminder or calendar entry | CH-023, CH-104, CH-110, CH-145 | — | — | 4 |
| BCT-08 | Verification (QR check-in) | CH-024 | — | — | 1 |
| BCT-09 | Make it easier: one trip, nearest spot | CH-010, CH-022, CH-110 | — | — | 3 |
| BCT-10 | Specific, sourced feedback on impact | CH-007, CH-063, CH-162 | — | — | 3 |
| BCT-11 | Rewards tied to verified behaviour | CH-025, CH-029, CH-141, CH-161 | — | — | 4 |
| BCT-12 | Self-monitoring: badges, goals, history | CH-025, CH-163 | — | — | 2 |
| BCT-13 | Social opportunity: wishlists, Up for grabs | CH-009 | — | — | 1 |
| BCT-14 | Social support: swap events, sharing | CH-011, CH-026, CH-078 | — | — | 3 |
| BCT-15 | Reasons for rejecting advice, recorded | CH-005, CH-111 | — | — | 2 |

### 5.7 To-dos and decisions

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| TD-01 | Change the option later, without rescanning | CH-128 | — | — | 1 |
| TD-02 | One main button on the result; other hand-overs grouped | — | CH-110 | — | 1 |
| TD-03 | "Yes, donate it" / "Not quite right" | CH-101, CH-158 | — | — | 2 |
| TD-04 | Clear next step after choosing | CH-054, CH-103 | — | — | 2 |
| TD-05 | "Why" under the recommendation, larger | CH-053, CH-076 | — | — | 2 |
| TD-06 | "3 out of 4" on the stars | CH-053 | — | — | 1 |
| TD-07 | Clearer photo instructions; matching icons | CH-051, CH-098, CH-099 | — | — | 3 |
| TD-08 | Split the tear question into how many and how big | CH-108 | — | — | 1 |
| TD-09 | Keep what was typed when going back | — | CH-052 | — | 1 |
| TD-10 | Pick materials from a list | CH-050 | — | — | 1 |
| TD-11 | Nearest matching stop under the recommendation | CH-110 | — | — | 1 |
| TD-12 | Opening hours on each stop | — | CH-110 | — | 1 |
| TD-13 | Map uses real location | CH-116 | — | — | 1 |
| TD-14 | "How we calculated this", with source and comparison | CH-162 | CH-063 | — | 2 |
| TD-15 | Explain points | CH-064, CH-105, CH-161 | — | — | 3 |
| TD-16 | Text labels under the tab icons | CH-065, CH-088 | — | — | 2 |
| TD-17 | Pick-up code in My claims | CH-131 | — | — | 1 |
| TD-18 | Claims expire after 7 days | CH-131 | — | — | 1 |
| TD-19 | One-line explanations under the Community tabs | CH-066 | — | — | 1 |
| TD-20 | Up for grabs filters; size on Sort | CH-109, CH-118 | — | — | 2 |
| TD-21 | Goal of 1; "this season" | CH-140 | — | — | 1 |
| TD-22 | "Decide later" and "Keep: it means something to me" | CH-112, CH-113 | — | — | 2 |
| TD-23 | "What happens after drop-off" | — | — | — | 0 |
| TD-D1 | Decision: "It's always donate" | — | CH-075, CH-122 | — | 2 |
| TD-D2 | Decision: reminders on or off by default | CH-112 | CH-172 | — | 2 |
| TD-D3 | Decision: points without a QR code | CH-029 | — | — | 1 |
| TD-DF-chat | Deferred: chat | CH-134 | — | — | 1 |
| TD-DF-friends | Deferred: friends' listings | — | — | — | 0 |
| TD-DF-trips | Deferred: trips with friends | — | — | — | 0 |
| TD-ND | Not doing: direct meet-ups, ride credits, gift cards | — | — | — | 0 |

### 5.8 Review problems

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| RV-A1 | An unanswered damage question was treated as "No damage" and rated 4 out of 4 | CH-049 | — | — | 1 |
| RV-A2 | The app implies photos are assessed; they aren't | CH-075, CH-081, CH-142, CH-159, CH-171 | — | CH-087 | 6 |
| RV-A3 | Severe damage mixed with another kind could still be advised for donation | CH-096 | — | — | 1 |
| RV-A4 | Fixed, made-up distances shown as real | CH-058 | — | — | 1 |
| RV-A5 | Wishlist matching implies requirements were checked | CH-059 | — | — | 1 |
| RV-A6 | "Fashion causes about 10% of global emissions", with no source | CH-060 | — | — | 1 |
| RV-B1 | Reject was a dead end | CH-111 | — | — | 1 |
| RV-B2 | The chosen option can't be changed | CH-128 | — | — | 1 |
| RV-B3 | No price shown when Resell is chosen rather than recommended | — | — | — | 0 |
| RV-B4 | Rescanning creates duplicate records | CH-052 | — | — | 1 |
| RV-B5 | Choosing a hub lists the item publicly | CH-095 | — | — | 1 |
| RV-B6 | The owner isn't told about a claim | CH-061, CH-131 | — | — | 2 |
| RV-B7 | Finished items stay on Up for grabs | CH-062, CH-168 | — | — | 2 |
| RV-B8 | Claims on sample posts are kept only in memory | — | — | — | 0 |
| RV-B9 | "1 items" | — | — | — | 0 |
| RV-C1 | Map centred on a fixed point, not the user | CH-116 | — | — | 1 |
| RV-C2 | No opening hours | — | CH-110 | — | 1 |
| RV-C3 | Google Maps fails to load | — | CH-084 | — | 1 |
| RV-X1 | Records readable by other users | CH-038, CH-135 | — | — | 2 |
| RV-X2 | Points can be forged by tapping | CH-029 | — | — | 1 |
| RV-X3 | Front and back uploads overwrite each other | CH-057 | — | — | 1 |
| RV-X4 | The pronouns field isn't saved | — | — | — | 0 |
| RV-X5 | Old, unused screens left in the code | CH-001, CH-035, CH-092 | — | — | 3 |
| RV-X6 | Participant data in the repository | CH-048 | — | CH-094 | 2 |
| RV-X7 | AGENTS.md out of date | — | CH-107 | — | 1 |

### 5.9 Review recommendations

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| RV-R1 | Honest condition rating | CH-049 | — | — | 1 |
| RV-R2 | Damage rules | CH-049, CH-096 | — | — | 2 |
| RV-R3 | Editable decision (large) | CH-128 | — | — | 1 |
| RV-R4 | One action per button; consent before listing | CH-095, CH-169 | — | — | 2 |
| RV-R5 | Make the reason visible | CH-053, CH-076 | — | — | 2 |
| RV-R6 | Photo step | CH-051 | — | — | 1 |
| RV-R7 | Materials | CH-050 | — | — | 1 |
| RV-R8 | Show destinations | CH-110 | — | — | 1 |
| RV-R9 | Trip fits the person | CH-116 | — | — | 1 |
| RV-R10 | Say what the numbers mean | CH-063, CH-162 | — | — | 2 |
| RV-R11 | Explain points | CH-064, CH-105, CH-141 | — | — | 3 |
| RV-R12 | Navigation | CH-065, CH-117 | — | — | 2 |
| RV-R13 | Claim handover (large) | CH-032, CH-062, CH-131, CH-168 | — | — | 4 |
| RV-R14 | Plain labels | CH-066, CH-101 | — | — | 2 |
| RV-R15 | Up for grabs filters | CH-118 | — | — | 1 |
| RV-R16 | Goals | CH-019, CH-045, CH-140 | — | — | 3 |
| RV-R17 | Decide later, keepsake and keep wearing | CH-112, CH-113 | — | — | 2 |

### 5.10 Needs from plan section 10

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| S10-1 | Sign-in wording and show password | CH-067 | — | — | 1 |
| S10-2 | DreamStill branding | CH-068, CH-085, CH-086, CH-147, CH-150, CH-152, CH-153, CH-171 | — | — | 8 |
| S10-3 | Onboarding | CH-171 | — | — | 1 |
| S10-4 | Events | CH-078 | — | — | 1 |
| S10-5 | Care tips | CH-077, CH-078 | — | — | 2 |
| S10-6 | Store ratings | — | — | — | 0 |
| S10-7 | Referrals and FAQ | — | CH-085 | — | 1 |
| S10-8 | Portfolio and pick-up | — | — | — | 0 |
| S10-9 | Preparing textiles | — | — | — | 0 |

### 5.11 Proposed Changes

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| PC-01 | Nav bar on every page | CH-117 | — | — | 1 |
| PC-02 | Sort icon as a camera or arrows | — | — | — | 0 |
| PC-03 | Fix Google Maps | — | CH-116 | — | 1 |
| PC-04 | Maps use current location | CH-116 | — | — | 1 |
| PC-05 | Show/hide password | CH-067 | — | — | 1 |
| PC-06 | "Back" icon: a photo, not a document scan | CH-099 | — | — | 1 |
| PC-07 | Photo instructions at the top | CH-098 | — | — | 1 |
| PC-08 | Material dropdown | CH-050 | — | — | 1 |
| PC-09 | Damage in two steps | CH-108 | — | — | 1 |
| PC-10 | Scan now after the questions | CH-100 | — | — | 1 |
| PC-11 | Remove the "show me the map" button | CH-102 | — | — | 1 |
| PC-12 | "Yes, … it" / "Not quite right" | CH-101, CH-158 | — | — | 2 |
| PC-13 | Remove "Wanted by X nearby" | — | CH-058, CH-156 | — | 2 |
| PC-14 | Home, Sort another, See all items | CH-103 | — | — | 1 |
| PC-15 | Pop-up with location; save to bag | CH-110 | — | — | 1 |
| PC-16 | Follow-up after "Not quite right" | CH-111 | — | — | 1 |
| PC-17 | Distance and hours on drop-offs | — | CH-110 | — | 1 |
| PC-18 | Bag: items first, then plan; no map | CH-104 | — | — | 1 |
| PC-19 | "Add to your calendar" | CH-104 | — | — | 1 |
| PC-20 | My clothes: edit entries and names | CH-115, CH-128 | — | — | 2 |
| PC-21 | Done back to To do | CH-128 | — | — | 1 |
| PC-22 | Remove the "Rejected" category | CH-114 | — | — | 1 |
| PC-23 | AI description; Facebook Marketplace | — | — | — | 0 |
| PC-24 | Directions on Wanted listings | CH-106 | — | — | 1 |
| PC-25 | Lister's photo, name, profile and chat | CH-132, CH-133, CH-134 | — | — | 3 |
| PC-26 | All items from one profile; search; filters | CH-109, CH-118, CH-132 | — | — | 3 |
| PC-27 | Both people confirm a claim; 7-day expiry | CH-131 | — | — | 1 |
| PC-28 | Points only with a QR check-in | CH-029 | — | — | 1 |
| PC-29 | Points for Up for grabs | — | — | — | 0 |
| PC-30 | Clearer rewards explanation | CH-105 | — | — | 1 |
| PC-31 | Repair tutorials | — | — | — | 0 |

### 5.12 UI-flow comparison rows

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| UF-C2 |  | CH-078 | — | — | 1 |
| UF-C3 |  | CH-078 | — | — | 1 |
| UF-C4 |  | CH-132 | — | — | 1 |
| UF-C5 |  | CH-078 | — | — | 1 |
| UF-C6 |  | CH-078 | — | — | 1 |
| UF-C7 |  | CH-082 | — | — | 1 |
| UF-C8 |  | CH-082 | — | — | 1 |
| UF-C9 |  | CH-082 | — | — | 1 |
| UF-C10 |  | CH-082 | — | — | 1 |
| UF-C11 |  | CH-081 | — | — | 1 |
| UF-F1 |  | CH-088 | — | — | 1 |
| UF-F3 |  | CH-081 | — | — | 1 |
| UF-H6 |  | CH-077 | — | — | 1 |
| UF-H7 |  | CH-091 | — | — | 1 |
| UF-H8 |  | CH-081 | — | — | 1 |
| UF-N1 |  | CH-068 | — | — | 1 |
| UF-N2 |  | CH-069 | — | — | 1 |
| UF-N4 |  | CH-064 | — | — | 1 |
| UF-N5 |  | CH-049 | — | — | 1 |
| UF-N6 |  | CH-050 | — | — | 1 |
| UF-N7 |  | CH-051 | — | — | 1 |
| UF-N8 |  | CH-052 | — | — | 1 |
| UF-N9 |  | CH-053 | — | — | 1 |
| UF-N10 |  | CH-055 | — | — | 1 |
| UF-N11 |  | CH-054 | — | — | 1 |
| UF-N12 |  | CH-056, CH-146 | — | — | 2 |
| UF-N13 |  | CH-062 | — | — | 1 |
| UF-N14 |  | CH-067 | — | — | 1 |
| UF-N15 |  | CH-073 | — | — | 1 |
| UF-O1 |  | CH-065 | — | — | 1 |
| UF-O2 |  | CH-065 | — | — | 1 |
| UF-O3 |  | CH-053 | — | — | 1 |
| UF-O4 |  | CH-058, CH-066 | — | — | 2 |
| UF-O5 |  | CH-058 | — | — | 1 |
| UF-O6 |  | CH-061 | — | — | 1 |
| UF-O7 |  | CH-066 | — | — | 1 |
| UF-O9 |  | CH-075 | — | — | 1 |
| UF-O10 |  | CH-099 | — | — | 1 |
| UF-O14 |  | CH-060 | — | — | 1 |
| UF-O15 |  | CH-068 | — | — | 1 |
| UF-O16 |  | CH-072 | — | — | 1 |
| UF-R-1 |  | CH-076 | — | — | 1 |
| UF-R-2 |  | CH-081 | — | — | 1 |
| UF-R-3 |  | CH-076 | — | — | 1 |
| UF-R-5 |  | CH-076 | — | — | 1 |
| UF-S1 |  | CH-075, CH-100 | — | — | 2 |
| UF-S4 |  | CH-075 | — | — | 1 |
| UF-S5 |  | CH-075 | — | — | 1 |
| UF-S7 |  | CH-081, CH-142 | — | CH-087 | 3 |
| UF-U4 |  | CH-088 | — | — | 1 |
| UF-V1 |  | CH-074, CH-090 | — | — | 2 |
| UF-V5 |  | CH-091 | — | — | 1 |

### 5.13 Evidence corrections

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| EC-E1 | The app didn't detect P3's damage; P3 entered it, and photos weren't assessed | CH-075, CH-142 | — | — | 2 |
| EC-E2 | "Initially missed the small why" moved from P2 to P6 | CH-053 | — | — | 1 |
| EC-E3 | "The strongest theme" removed (affects TD-22) | CH-112, CH-113 | — | — | 2 |
| EC-E4 | Seasonal clear-out evidence rewritten (affects TD-21) | CH-140 | — | — | 1 |
| EC-E5 | "A little vague" credited to P4 only (affects TD-07) | CH-051 | — | — | 1 |
| EC-E6 | "Not doing" split into not doing and deferred | CH-134 | — | — | 1 |
| EC-E7 | P8's actual suggestion described; 7 days labelled a design choice (affects TD-18) | CH-131 | — | — | 1 |
| EC-E8 | Interviewer prompts noted for P1, P3 and P7 | CH-066 | — | — | 1 |
| EC-E9 | Context added to P5's question about the numbers (affects TD-14); closed by assumption | CH-063 | — | — | 1 |
| EC-E10 | The project user is P8 | CH-112, CH-131, CH-134 | — | — | 3 |

### 5.14 Participants

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| P1 | Participant | CH-076, CH-077, CH-078, CH-110, CH-171 | — | — | 5 |
| P2 | Participant | CH-055, CH-064, CH-131, CH-140 | — | — | 4 |
| P3 | Participant | CH-050, CH-051, CH-076, CH-109, CH-113, CH-118, CH-128, CH-132, CH-133, CH-134 | — | — | 10 |
| P4 | Participant | CH-051, CH-053, CH-061, CH-067, CH-078, CH-108, CH-110, CH-116, CH-172 | — | — | 9 |
| P5 | Participant | CH-063, CH-078, CH-101, CH-113, CH-131, CH-158, CH-162, CH-171 | — | — | 8 |
| P6 | Participant | CH-051, CH-052, CH-053, CH-054, CH-063, CH-065, CH-068, CH-076, CH-086, CH-113, CH-115, CH-128, CH-147, CH-150, CH-171 | — | — | 15 |
| P7 | Participant | CH-066, CH-067, CH-156, CH-171 | — | — | 4 |
| P8 | Participant | CH-077, CH-112, CH-131, CH-134, CH-156, CH-162, CH-171, CH-172 | — | — | 8 |

### 5.15 Figma wireframe screens

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| FW-NAV | Bottom tabs | CH-155, CH-157 | — | — | 2 |
| FW-01 | Home | CH-150, CH-155, CH-159 | — | — | 3 |
| FW-02 | Sort ("Add a garment", step 1 of 2) | CH-155, CH-160 | — | — | 2 |
| FW-03 | Result | CH-155, CH-156, CH-158 | — | — | 3 |
| FW-04 | Drop-off plan | CH-155, CH-161 | — | — | 2 |
| FW-05 | Check-in and follow-up | CH-155 | — | — | 1 |
| FW-06 | Impact | CH-155, CH-162 | — | — | 2 |
| FW-07 | Profile and rewards | CH-155 | — | — | 1 |
| FW-08 | Community | CH-155, CH-156 | — | — | 2 |
| FW-09 | My closet | CH-155, CH-157, CH-163 | — | — | 3 |
| FW-10 | Notification settings | CH-155, CH-172, CH-173 | — | — | 3 |
| FW-11 | Up for Grabs | CH-155 | — | — | 1 |
| FW-12 | Claim with a token | CH-155 | — | — | 1 |
| FW-13 | Onboarding step 1 (the write-up covers steps 1–3 together) | CH-155, CH-171 | — | — | 2 |
| FW-14 | Onboarding step 2 | CH-155, CH-171 | — | — | 2 |
| FW-15 | Onboarding step 3 | CH-155, CH-171, CH-172 | — | — | 3 |
| FW-VIS | Visual spec | CH-147, CH-155, CH-175 | — | — | 3 |

### 5.16 DreamStill website

| Code | Item | Supports | Partly | Works against | Total |
|---|---|---|---|---|---|
| DS-PAL | Palette | CH-147, CH-148, CH-151 | — | — | 3 |
| DS-UI | Cards and UI elements | CH-151, CH-152, CH-153 | — | CH-175 | 4 |
| DS-LANG | Language | CH-150, CH-151 | — | — | 2 |

### 5.17 Gaps

Defined codes that no change maps to:

OC-1, OC-3, OC-4, OC-6, OC-7, OC-9, OC-11, TD-23, TD-DF-friends, TD-DF-trips, TD-ND, RV-B3, RV-B8, RV-B9, RV-X4, S10-6, S10-8, S10-9, PC-02, PC-23, PC-29, PC-31

### 5.18 Changes per commit

| Commit | Date | Changes | Count |
|---|---|---|---|
| `dfe6e68` | 2026-10-29 | CH-001 | 1 |
| `d309749` | 2026-10-29 | CH-002 to CH-016 | 15 |
| `1251b6a` | 2026-10-29 | CH-017 | 1 |
| `33cb33e` | 2026-10-29 | CH-018 | 1 |
| `baa69ae` | 2026-10-29 | CH-019 to CH-028 | 10 |
| `afbf1ec` | 2026-11-05 | CH-029 to CH-040 | 12 |
| `f5c8bf0` | 2026-11-05 | CH-041 to CH-044 | 4 |
| `eb1297d` | 2026-11-08 | CH-045 to CH-046 | 2 |
| `2cc013b` | 2026-11-09 | CH-047 | 1 |
| `1a86006` | 2026-11-30 | CH-048 | 1 |
| `35134eb` | 2026-11-30 | CH-049 to CH-071 | 23 |
| `71f108a` | 2026-11-30 | CH-072 to CH-081 | 10 |
| `e9b38f4` | 2026-12-01 | CH-082 to CH-089 | 8 |
| `7f40761` | 2026-12-01 | CH-090 to CH-093 | 4 |
| `7b94586` | 2026-12-02 | CH-094 | 1 |
| `ea09a34` | 2026-12-03 | CH-095 to CH-127 | 33 |
| `737efcf` | 2026-12-03 | CH-128 to CH-145 | 18 |
| `63e99a3` | 2026-12-03 | CH-146 | 1 |
| `uncommitted` | 2026-12-03 | CH-147 to CH-179 | 33 |

---

## 6. Status of the to-dos, Proposed Changes and review items

### 6.1 To-dos

As of 4 December.

| Code | To-do | Status | Changes |
|---|---|---|---|
| TD-01 | Change the option later | **Done** (`737efcf`) | CH-128 |
| TD-02 | One main button; other hand-overs grouped | Partly | CH-110: one "Save to my bag" button, directions as a link. Hub and direct offer haven't been regrouped |
| TD-03 | "Yes, … it" / "Not quite right" | **Done** | CH-101; now "Go with Donate" / "I’ll keep it" (CH-158) |
| TD-04 | Clear next step | **Done** | CH-054, CH-103 |
| TD-05 | "Why" under the recommendation | **Done** | CH-053, CH-076 |
| TD-06 | "3 out of 4" | **Done** | CH-053 |
| TD-07 | Photo instructions; matching icons | **Done** | CH-051, CH-098, CH-099 |
| TD-08 | Split the tear question | **Done** | CH-108 |
| TD-09 | Keep what was typed | Partly | CH-052 |
| TD-10 | Materials from a list | **Done** | CH-050 |
| TD-11 | Nearest stop under the recommendation | **Done** | CH-110 |
| TD-12 | Opening hours | Partly | CH-110 says "Check hours before you go". There's no hours data |
| TD-13 | Real location | **Done** | CH-116 |
| TD-14 | "How we calculated this" | **Done** (uncommitted) | CH-063; CH-162 adds the everyday comparison ("≈ N showers") with its source |
| TD-15 | Explain points | **Done** | CH-064, CH-105 |
| TD-16 | Tab labels | **Done** | CH-065, CH-088 |
| TD-17 | Pick-up code | **Done** (`737efcf`) | CH-131 |
| TD-18 | 7-day claims | **Done** (`737efcf`) | CH-131 |
| TD-19 | Community tab explanations | **Done** | CH-066 |
| TD-20 | Filters; size on Sort | **Done** | CH-109, CH-118 |
| TD-21 | Goal of 1; "this season" | **Done** (`737efcf`) | CH-140, CH-141 |
| TD-22 | "Decide later" and keepsake | **Done**, without the reminder | CH-112, CH-113. The 30-day reminder waits on TD-D2 |
| TD-23 | "What happens after drop-off" | Not started | Needs sourced facts |
| TD-D1 | "It's always donate" | Partly | CH-075 says photos aren't assessed; CH-122 gives more items a resale price |
| TD-D2 | Reminders by default | Partly (uncommitted) | CH-172, CH-173: people choose how often Home prompts a clear-out (Seasonal by default, or Off). Nothing is sent by push or email, and "Decide later" (CH-112) still has no reminder |
| TD-D3 | Points without QR | Decided as 0 | CH-029 |
| TD-DF-chat | Chat (deferred) | **Built** (`737efcf`) | CH-134, with block and report |

**Totals:** 19 done, 5 partly done, 1 not started (TD-D2 moved from open to partly).

### 6.2 Proposed Changes

| Code | Status | Changes |
|---|---|---|
| PC-01 | **Done** | CH-117 |
| PC-02 | **Done** before this work | Already a camera |
| PC-03 | Not verified | CH-116 and CH-084 work around it; the map hasn't been checked on a phone |
| PC-04 | **Done** | CH-116 |
| PC-05 | **Done** | CH-067 |
| PC-06 | **Done** | CH-099 |
| PC-07 | **Done** | CH-098 |
| PC-08 | **Done** | CH-050 |
| PC-09 | **Done** | CH-108 |
| PC-10 | **Done** | CH-100 |
| PC-11 | **Done** | CH-102 |
| PC-12 | **Done** | CH-101, CH-158 |
| PC-13 | Partly; decision open | CH-058, CH-156. The line now reads "Needed by N sample organizations" (wireframe 3's wording, without "nearby"). P1 valued it (T2b) |
| PC-14 | **Done** | CH-103 |
| PC-15 | **Done** | CH-110 |
| PC-16 | **Done** | CH-111 |
| PC-17 | Partly | CH-110: distance yes, hours no |
| PC-18 | **Done** | CH-104 |
| PC-19 | **Done** | CH-104 |
| PC-20 | **Done** | CH-115, CH-128 |
| PC-21 | **Done** (`737efcf`) | CH-128, locked after a QR check-in |
| PC-22 | **Done** | CH-114 |
| PC-23 | On hold | At your request |
| PC-24 | **Done** | CH-106 |
| PC-25 | **Done** (`737efcf`) | CH-132, CH-133, CH-134 |
| PC-26 | **Done** | CH-109, CH-118, CH-132 |
| PC-27 | **Done** (`737efcf`) | CH-131 |
| PC-28 | **Done** | CH-029 |
| PC-29 | Not started | Handovers earn no points |
| PC-30 | **Done** | CH-105 |
| PC-31 | Not started | |

### 6.3 Review problems and recommendations

| Code | Status | Changes |
|---|---|---|
| RV-A1 | Fixed | CH-049 |
| RV-A2 | Fixed, made worse, fixed again (`737efcf`) | CH-075 and CH-081 fixed it; CH-087 added an "Analysis" step; CH-142 rewords it. The wireframes' "Snap a photo" wording was briefly used on Home on 4 December and replaced (CH-159, CH-171) |
| RV-A3 | Fixed | CH-096 |
| RV-A4 | Fixed | CH-058; real distances in CH-116 |
| RV-A5 | Fixed | CH-059 |
| RV-A6 | Fixed | CH-060 |
| RV-B1 | Fixed | CH-111 |
| RV-B2 | Fixed (`737efcf`) | CH-128 |
| RV-B3 | Open | |
| RV-B4 | Fixed | CH-052 |
| RV-B5 | Fixed | CH-095 |
| RV-B6 | Fixed (`737efcf`) | CH-061 removed the false promise; CH-131 tells the owner on Home |
| RV-B7 | Fixed | CH-062 |
| RV-B8 | Open | Claims on sample posts are still kept in memory |
| RV-B9 | Not traced | |
| RV-C1 | Fixed | CH-116 |
| RV-C2 | Partly | CH-110 |
| RV-C3 | Not verified | CH-084 |
| RV-X1 | Fixed, new rules untested | CH-038, CH-135 |
| RV-X2 | Fixed | CH-029 |
| RV-X3 | Fixed | CH-057 |
| RV-X4 | Not traced | |
| RV-X5 | Partly | CH-001, CH-035 removed code; CH-092 restyled screens that are still unused |
| RV-X6 | Fixed, then **reversed** | CH-048, then CH-094 |
| RV-X7 | Partly | CH-107. `AGENTS.md` still says no emulators are configured |
| RV-R1 to RV-R17 | | See section 5 |

### 6.4 Figma wireframe screens

As of 4 December. Full detail is in [figma-wireframe-features.md](../design/figma-wireframe-features.md).

| Code | Screen | Applied | Not applied, and why |
|---|---|---|---|
| FW-NAV | Tabs | "My closet" (CH-157) | Impact as a tab: needs a decision (it would replace My closet) |
| FW-01 | Home | "Takes about a minute", the start-screen headline (CH-150, CH-159) | "Snap a photo" (photos aren't assessed); goal per clear-out with "No goal" (decision) |
| FW-02 | Sort | "Step 1 of 2" (CH-160) | Damage chips with sizes (changes the inputs to the decision rules); +10 points per sort (contradicts QR-only points) |
| FW-03 | Result | "Go with Donate", "Needed by…" (CH-156, CH-158) | "Try something else" in place of "Not quite right" (that button opens the feedback form); "Needed nearby" (not sorted by distance) |
| FW-04 | Drop-off plan | "+50 pts for each item you check in" (CH-161) | Trip and walking times, hours, changing a stop, two days, door pickup, calendar choice: need directions and location data |
| FW-05 | Check-in | — | Wallet card and planned-day bonus: need a backend and a points decision |
| FW-06 | Impact | Shower comparison (CH-162) | Where items went, by store; CO₂ in the details (decision) |
| FW-07 | Profile and rewards | — | Friends leaderboard and more ways to earn: need a social graph and a points decision |
| FW-08 | Community | "Needed" (CH-156) | Tokens, "N going", Tips tab removal: decisions and data |
| FW-09 | My closet | Name, hangers freed (CH-157, CH-163); editing details was already there (CH-115) | Filters All / In my bag / Done / Kept (decision) |
| FW-10 | Notification settings | How often Home prompts (CH-172, CH-173) | Time of day, phone or email, per-type switches: need push (FCM) and email |
| FW-11 | Up for Grabs | Size filter was already there (CH-118) | Friends-only items, tokens |
| FW-12 | Claim | — | 48-hour hold (the app uses 7 days, TD-18) and pickup slots: decision and data |
| FW-13–15 | Onboarding | All three steps, nudge frequency (CH-171, CH-172) | The illustrations are placeholders |
| FW-VIS | Visual spec | Colours within a shade (CH-147); no card outlines (CH-175) | Inter font (a separate decision); the app keeps a light shadow where the wireframes have none |

---

## 7. Effects on the study and its data

1. **Participants used a build from 29 October to 9 November** (commits 1–9). Which commit is unconfirmed. The interviews describe that build, not this one. Report every change from CH-048 on as a design response, not a tested feature.
2. **Advice has changed since the study build.** These give different recommendations for the same inputs:
   - CH-049: an unanswered damage question no longer counts as no damage.
   - CH-096: severe mixed damage and severe shrinkage.
   - CH-122: about 90 new brands with estimated prices.
   Data collected before and after these changes isn't directly comparable.
3. **New study data fields:**
   - CH-052: scan history (`times_scanned`).
   - CH-070: "followed advice" can be blank.
   - CH-111 and CH-120: "not quite right" reasons and what people did instead.
   - CH-112 and CH-113: decide later and keepsake.
   - CH-128 to CH-130: the first answer and later changes.
4. **"Followed advice" now uses the first answer** (CH-130). On the export's test data: followed 3, didn't follow 5, no answer 4.
5. **Points:** QR check-ins only since CH-029. Handovers earn none (PC-29 open). A goal of 1 earns 25 points, not 100 (CH-141).
6. **Goals** can last a season (CH-140). Goals saved before have no period and count as a week.
7. **The Home clear-out prompt now shows on a schedule each person picks** (CH-172). Accounts that pick Monthly, Quarterly or Seasonal see it less often than the old weekly rule; Off hides it. The user document gains `nudgeFrequency`, `needsOnboarding` and `onboardedAt`. The export doesn't read them yet, so exposure to the prompt can't be compared between people from the export alone.
8. **New accounts see onboarding** (CH-171). Participants in the study build had none. It describes the app's plan and reminders before first use, which may change how people use them.
9. **Wording changed again:** "Go with Donate" / "I’ll keep it" (CH-158), "Needed" (CH-156), "My closet" (CH-157). The `chose` and `status` values aren't affected.
10. **Fewer impossible records** (CH-165 to CH-169): a done item can now only go back to To do, so `optionChanges` no longer holds a switch from a done item to another option. Claimed items can no longer be checked in from the bag.

---

## 8. Risks and open items

| Item | Changes | Why it matters | Next step |
|---|---|---|---|
| A pause after Scan now remains | CH-087, CH-142 | Reworded and shortened, but any delay can still suggest work is being done | Watch whether participants read it as analysis |
| Privacy Policy and Terms are DreamStill's unreviewed text | CH-085 | They describe a different product and date | Have them reviewed before release |
| Participant transcripts and coding are in the git history and on GitHub | CH-094 | Reverses CH-048; participants' words are personal data | Decide whether to remove them from history and the remote |
| Scraping-service key is still in git history | CH-097 | Anyone with the repository can use it | Revoke the key |
| Firestore rules are untested and undeployed | CH-135, CH-079, CH-083 | Claims, chat and profiles fail, or are too open, if the rules are wrong | Test with the emulator (needs Java), then deploy |
| Reports have no named reviewer | CH-134, CH-078 | Reports and pending posts are read only in the Firebase console | Name someone and a response time |
| Brand prices are estimates | CH-122 | They change advice | Check them against resale data |
| Handover relies on honesty | CH-131 | Either side can tap "done" | Accept for the study, or add a check |
| Public profiles don't update automatically | CH-132 | A changed name or photo stays old until saved again | Sync on profile save |
| Blocks apply per conversation | CH-134 | A blocked person can still claim the blocker's items | Decide whether blocks should cover claims |
| Home's Messages button isn't tested on Home | CH-134 | Home needs a signed-in user in tests | Add a signed-in test |
| Older screens are unused | CH-092, CH-175 | Extra code to maintain; they still have outlines and blurred shadows | Delete them or use them |
| Stages are enforced only in the app | CH-165 to CH-169 | `firestore.rules` doesn't check stages, so a modified client could still change a done or claimed item | Add stage checks to the rules (needs the emulator, so Java) |
| Onboarding depends on a second write after sign-up | CH-171 | If `markNeedsOnboarding` fails, the same session still shows onboarding (`justSignedUp`), but a later launch won't | Accept, or write the flag when the user document is first created |
| The prompt frequency isn't in the study export | CH-172 | Exposure to the Home prompt differs per person | Add `nudgeFrequency` to `export_study_data.py` |
| The site's figures disagree | CH-151 | 4,000+ garments, 2,500+ lbs and 500+ participants appear on different pages | Confirm with DreamStill before using any of them |
| Fonts differ from the website and wireframes | CH-147, CH-175 | Both use Inter; the app uses Alegreya | Decide whether to switch |
| Not checked on a phone | CH-147 to CH-178 | Colours, shadows, onboarding and the Settings sheet have only been seen in widget tests | Run on a device before the next session |
| The `.fig` export isn't tracked | CH-155 | `docs/design/wireframes/Sorty app screens.fig` is a large binary | Decide whether to commit it or keep only the write-up |
