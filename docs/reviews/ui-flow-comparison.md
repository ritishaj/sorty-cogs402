# Sorty: UI and flow differences between versions

Date: 2026-11-30. No app code was changed.

## How to use this

Each difference has an ID. Write **Yes**, **No** or **Change** in the Decision column, or reply with a list of IDs.

## What was compared

| Name here | Branch and commit | Last commit | Notes |
|---|---|---|---|
| **Current** | `PICOGS402_NEW` at `35134eb`, plus uncommitted edits | 2026-11-30 | Your working copy |
| **OLD** | `PI_COGS402_OLD` at `2cc013b` | 2026-11-09 | Current is OLD plus two commits |
| **DEV** | `develop` at `f4d5989` | 2026-08-02 | Runs on a separate "Sorty API", not Firebase |
| **MAIN** | `main` at `4241c4e` | 2026-05-09 | Firebase. `cursor/dev-environment-setup-46d0` has identical app code (`lib/`) |

**Method and limits**

- This comes from reading code. I didn't run any version, so I haven't judged how the screens look on a device.
- **Read closely:** every difference between OLD and Current; DEV's Sort, Community, Home and navigation; MAIN's analysis logic.
- **Skimmed (screen text, classes and links):** other DEV screens and the rest of MAIN.
- **Not compared:** the Hardy branches.
- DEV's AI results, chat, moderation and content come from its server. I didn't contact it, so I don't know if it works.

**Columns**

- **Needs:** `UI` = screen work only. `Logic` = app logic or Firebase work. `Server` = relies on something DEV gets from its API.
- **Flag:** a risk to consider before approving. "R" numbers refer to the [review and change plan](../planning/sorty-review-and-change-plan.md).

## Summary

1. **OLD is not a richer design.** It has the same screen files. Most differences are things added in Current.
2. **DEV has the most to borrow for Sort and Community:** a one-page photo-to-result flow, an animated result, shared tips and user-submitted events.
3. **MAIN has the busiest Community page,** but its content is typed into the code. The one button found opens a contact page.
4. **Don't copy MAIN's analysis.** It waits 1.5 seconds, then picks a result from damage markers. Nothing opens the marker tool, so a photo scan gets "Minor wear detected" and **Donate**.
5. **DEV can't be merged as a whole.** It removed Firebase. Treat it as a design reference and rebuild chosen pieces on Current.
6. **Neither older version has some Current features** that I found: the clear-out bag, QR check-in, claiming items, and editing between five options on the result.

## 1. OLD compared with Current

This covers the UI and flow differences, including uncommitted edits. "Keeping Current" is my suggestion unless noted.

### 1.1 Things only OLD has

| ID | OLD | Current | Flag | Decision |
|---|---|---|---|---|
| O1 | Tab bar shows icons only | Icons with labels, a highlight behind the selected tab and a top border | Plan R12 asks for labels | |
| O2 | Profile tab uses a gear icon | Person icon | Plan R12 | |
| O3 | Result heading "You did it!" | "Your result" | Plan R3: nothing is done yet | |
| O4 | Community tab "Wanted nearby", cards show distances such as "2.6 km away" | "Wanted", labelled "Sample", no distances | Distances are typed in, not measured | |
| O5 | "Wanted by 2 nearby" | "2 sample organizations want this type of item" | Same | |
| O6 | Wishlist sheet says "We'll tell people nearby…" | Says matching isn't used yet | OLD promises something the app doesn't do | |
| O7 | Line above My claims: "Things you've claimed and where to pick them up." | One help line under every tab | | |
| O8 | Sort intro: "…then we will make a decision for you" | Photo instructions | | |
| O9 | Details note: "Optional, but it helps the decision" | Says which details change the advice | OLD's line is inaccurate for material and item type | |
| O10 | Back photo box has its own "flip" icon | Both boxes use the add-photo icon | **Worth considering.** Plan R6 suggested one icon | |
| O11 | Home: "We will assess the condition of your old clothing…" | "Tell us about an item you're done with…" | The app doesn't assess photos | |
| O12 | Map card: "…facilities in your neighborhood" | "…spots in Vancouver" | | |
| O13 | Breakdown sits above the water and CO₂ figures on Your impact | Figures first, then "How we calculate this", then breakdown | | |
| O14 | Your impact states fashion causes about 10% of global emissions | Removed | No source | |
| O15 | White "Hello!" text on the start screen, no "Sorty by DreamStill" | Dark text and app name | Contrast | |
| O16 | Outline-only secondary buttons, flat cards, lighter purple and grey | Filled pink secondary buttons, shadows, darker colours | Contrast and visibility | |
| O17 | Black default pop-up messages | Rounded floating messages | | |

### 1.2 Things Current added that OLD lacks

| ID | Addition |
|---|---|
| N1 | "Sorty" title on Home |
| N2 | Clear-out bag card near the top of Home when it has items |
| N3 | Home section headings, a larger Sort card, round icon backgrounds, impact shown as three figures |
| N4 | Points explanation on Home and in the clear-out bag |
| N5 | "No damage" option; a damage answer is required before scanning |
| N6 | Material picker |
| N7 | Clearer camera and photo error messages |
| N8 | Rescanning updates the same record instead of creating another |
| N9 | Result says photos aren't assessed; shows "3 out of 4"; larger reason text |
| N10 | Retry banner if an item, photo or choice doesn't save |
| N11 | "Back to Home" after accepting |
| N12 | Longer explanations for impact estimates, wishlist matches and repair terms |
| N13 | Finished items leave Up for grabs |
| N14 | Show/hide password and clearer sign-in errors |
| N15 | Profile section headings and arrows on rows; larger tap area on the profile picture |

## 2. Sort: photos and details

| ID | Current | DEV (unless marked) | Needs | Flag | Decision |
|---|---|---|---|---|---|
| S1 | Two photo boxes, then a large "Add the front / back" or "Scan now" button | Three equal square slots in one row: Front, Back, Brand tag, each marked Required or Optional | UI, plus Logic to save a tag photo | Removes the duplicate add button (plan R6) | |
| S2 | Title "Let's get to it" with instructions | "Sort Your Clothes" with a one-line subtitle | UI | DEV's subtitle says "our AI does the rest". Keep Current's photo tips | |
| S3 | Button text changes by step | Greyed-out button that says what's missing | UI | Current still needs the damage answer in that text | |
| S4 | Details listed on the open page | Brand and Damage in separate cards, with hints | UI | | |
| S5 | Item type, brand, materials, damage with severity | Brand and damage only | UI | DEV gives every damage the same severity. Item type drives Current's matches and impact | |
| S6 | Required answer with "No damage" and severity | Optional chips; adds "Broken zipper" | Logic for the new type | **Don't make damage optional** (plan R1) | |
| S7 | Opens a separate result screen | While scanning, the front photo shows with a moving scan line and changing captions | UI | Captions such as "Examining fabric…" and "Checking for damage…" would be false, since Current doesn't read photos | |
| S8 | No automatic scrolling | Page scrolls to the scan, then to the result; the phone vibrates | UI | | |
| S9 | Result is a new screen | Result appears below the form; "New sort" clears it | UI + Logic | Changing an input hides the old result. Makes a long page | |
| S10 | Photos only | MAIN: a 30-second video option | Logic | Nothing analyses the video | |

## 3. Sort: result and next steps

| ID | Current | DEV (unless marked) | Needs | Flag | Decision |
|---|---|---|---|---|---|
| R-1 | Item card, small "Sorty says" label, reason below | Large coloured card: icon, "We recommend", decision in big white text, stars | UI | Supports plan R5. Check text contrast | |
| R-2 | No animation | Card springs in, stars pop one by one, confetti, price counts up | UI (adds the `confetti` package) | Confetti may feel like completion (plan R3). Respect reduced-motion settings | |
| R-3 | One reason paragraph | "Why this decision" as a bulleted list | UI; Logic to split reasons | | |
| R-4 | Item type and condition score | Chips for category, brand, colours and damage with location | UI for brand and damage; Server for the rest | Don't show colours or locations the app can't detect | |
| R-5 | Resale range as small text | Estimated value pill on the result card | UI | Needs "estimate" and its basis (plan R3) | |
| R-6 | Sell advice as text | "Sell Online" card opening a list of resale sites | UI | The resale screen already exists in Current but nothing opens it. Check its links | |
| R-7 | Map link at the bottom ("See where you can take your clothes") | Card "Find Nearby Locations", subtitle names the decision | UI | Plan R8 asks to show a nearby stop under the advice | |
| R-8 | Large stacked Accept and Reject buttons | Accept and "Not Right" side by side, replaced by a confirmation line | UI | A shorter label is useful. DEV's confirmation shows even if saving fails, so keep N10 | |
| R-9 | Reject opens a reasons sheet; five options to choose from | "What should it be?": four options or "Not sure" | UI | Simpler, but drops Keep and reasons. DEV doesn't continue into the chosen option. See plan R3 | |
| R-10 | Not shown | MAIN: "Add to My Bundles" button | UI + Logic | The clear-out bag already does this job | |
| R-11 | Not shown | MAIN: upcycling suggestion before accepting Recycle, linking to an outside site (found only in a result screen that **can't be opened**) | Logic | Check the outside site first | |

**Current has, DEV's result lacks:** switching between five options, Keep, wishlist matches and direct offers, hub drop-off, listing, impact preview, marking done, sharing, and save retry. Borrowing DEV's visuals shouldn't remove these.

## 4. Community

No branch's app code that I searched has the words "Community Hub". If you mean a different screen from those below, send a screenshot.

### 4.1 DEV

| ID | Current | DEV | Needs | Flag | Decision |
|---|---|---|---|---|---|
| C1 | One scrolling page, three buttons: Wanted, Up for grabs, My claims | Top bar with underlined tabs: **Tips** and **Events** | UI | These could sit beside Current's three tabs. Five is crowded, so consider two levels | |
| C2 | No tips | Tip feed: initial avatar, name, date, text; pull to refresh; empty and error states | Logic: storage and rules | | |
| C3 | No posting of tips | "Share a tip" floating button and sheet: text up to 1,000 characters (at least 10), optional photo | Logic | DEV relies on server moderation. You'd need review, reporting and deletion. A short text is rejected with no message | |
| C4 | No profiles | Tap a name to see city, occupation, join date, tip count and social links | Logic | Privacy: Current lets users read only their own profile | |
| C5 | One DreamStill event, on Home | Event list: date tile, title, place, description; tap to open the link | UI for the list; Logic for real data | Plan section 10 lists events as a need with no to-do (P1, P4, P5) | |
| C6 | No event submission | "Submit event" sheet: title, description, place, link, date and time; "reviewed before publishing" | Logic: review queue | Someone must do the reviewing | |

### 4.2 MAIN

| ID | MAIN feature | Needs | Flag | Decision |
|---|---|---|---|---|
| C7 | Header: "Community. Connect, share & make an impact together" | UI | | |
| C8 | "Upcoming Events" cards with "Free" tags and "See all" | UI + real data | Four events typed into the code, with fixed dates | |
| C9 | "Community Tips" cards with author, like count and Share | UI + real data | Names and counts are made up. I found no working like or share | |
| C10 | "Local Initiatives" cards (recycling, repair workshops, donation drives) | UI + verified data | Claims such as "12 locations" are unverified | |
| C11 | "Join the Movement" banner: 2.4k members, 180+ events, 5 tons saved, "Get Involved" | UI | **The figures are typed in. Don't show them as real** | |

**Current has, neither older version has:** wanted-item matching, Up for grabs listings, claiming with hub pick-up, My claims and organization wishlists.

## 5. Navigation and flow

**Tabs**

| Version | Tabs, left to right |
|---|---|
| Current | Home · Sort · My clothes · Community · Profile |
| OLD | Same, without labels |
| DEV and MAIN | Home · Community · **Sort** (raised camera button) · Ask · Profile |

**Main sorting flow**

| Version | Steps |
|---|---|
| Current | Photos and details → result screen → choose or reject → hand-over choice → clear-out bag → planned day → QR, code or self-report → impact and points |
| DEV | Photos → AI scan on the same page → result → map or resale links → Accept or Not right → history |
| MAIN | Photo → automatic timed "analysis" → result → resale, map or bundles → Accept or Not Right |

| ID | Difference | Needs | Flag | Decision |
|---|---|---|---|---|
| F1 | DEV/MAIN: raised, centred camera button for Sort | UI | Makes the main action obvious. Means reordering tabs | |
| F2 | DEV: selected tab icon grows with a bounce | UI | Current already highlights the tab | |
| F3 | DEV/MAIN: "Ask" assistant tab with suggested questions and photo attach; DEV streams replies | Server or Logic | A chat screen exists in Current but can't be opened. Its replies and any keys need review. A sixth tab won't fit well | |
| F4 | Current has a My clothes tab; DEV uses Sort History from Home and Profile | | Suggest keeping My clothes | |

## 6. Home

| ID | Current | DEV (unless marked) | Needs | Flag | Decision |
|---|---|---|---|---|---|
| H1 | App name and avatar | "Hi, [name] 👋", a short line and a points pill. MAIN greets by time of day | UI | Keep the app name (N1) | |
| H2 | No facts | "Did you know?" banner with source and year; tap for another. MAIN has a fixed list and tip cards (wash cold, air dry, repair first) | UI + sourced content | **Every fact needs a source.** MAIN's have none in the code. Plan section 10 lists care tips | |
| H3 | Impact: three figures once something is done | Three figures always shown (sorted, kg diverted, CO₂e), counting up, with loading placeholders | UI | Say they're estimates | |
| H4 | Large cards for Sort and the map | Row of four shortcuts: Sort, Map, History, Challenges. MAIN has "Quick Actions" | UI | A challenges screen exists in Current but can't be opened | |
| H5 | "Invite friends" row on Profile | Invite card on Home | UI | | |
| H6 | No recent items | "Recent sorts": three latest, with "See all" | UI | Current has the data | |
| H7 | No pull to refresh or placeholders | Both | UI | | |
| H8 | No community figures | MAIN: "1,247 Clothes Sorted, 892 Items Diverted, 156 Users" | UI | **Typed-in numbers. Don't copy** | |

**Current has, DEV's Home lacks:** the bag card, drop-off reminder, goals and nudge, rewards progress and the next event.

## 7. History and item pages

| ID | Current | DEV (unless marked) | Needs | Flag | Decision |
|---|---|---|---|---|---|
| D-1 | Item page with delete and next steps | Front, back and tag photos; large decision card; status banner; "Why this decision"; Details table | UI | | |
| D-2 | Items can be deleted | Item locks after accept or reject | Logic | **Conflicts with plan R3**, which asks for changing an option later | |
| D-3 | My clothes list | History cards with thumbnail, coloured decision label, price and date | UI | | |
| D-4 | Clear-out bag groups items into stops | "My Bundles" groups by decision, with a map link per group (DEV: **can't be opened**; MAIN: linked from Sort) | UI + Logic | Could be a grouping view in My clothes | |

## 8. Map

Current already has a map with pins, filter chips (All, Resell, Donate, Recycle, Repair) and a list with directions buttons, so filters aren't a difference.

| ID | Current | DEV | Needs | Flag | Decision |
|---|---|---|---|---|---|
| M2 | Fixed sample places, not sorted by distance | Places from its server, sorted by distance, with type badges; tap opens Google Maps | Server or Logic | Needs your location and real, checked places (plan R8) | |
| M3 | Doesn't use your location | Message when location is off: "Showing downtown Vancouver" | Logic | Fits plan R8 | |

## 9. Sign-in, profile and rewards

| ID | Current | DEV (unless marked) | Needs | Flag | Decision |
|---|---|---|---|---|---|
| P1 | Illustrated start screen | Purple start screen with three feature points, "Get Started" and "Continue as guest" | UI; Logic for guests | The feature points help explain the app. MAIN's guest support wasn't checked | |
| P2 | Existing sign-up | City, account type, terms checkbox, 10-character password | Logic | Business account types show "coming soon" | |
| P3 | No guest card | "You're exploring as a guest" upgrade card; challenges locked for guests | Logic | | |
| P4 | List of profile rows | Identity card with points, impact section, menu tiles, edit sheet with occupation and social links | UI + Logic | Social links raise the C4 privacy issue | |
| P5 | Points, coupons, badges, goals | "Challenges & Rewards" tabs: join, progress bar, claim | Server or Logic | Overlaps with goals. DEV's claim message promises an email | |
| P6 | No avatar builder | MAIN: "My Avatar" character setup | UI | The screen exists in Current | |
| P7 | No social links on Profile | MAIN: website, Instagram, TikTok, LinkedIn | UI | Check the links | |

## 10. Visual style and motion

| ID | Current | DEV (MAIN shares the palette and Poppins font) | Flag | Decision |
|---|---|---|---|---|
| V1 | Serif headings with a sans body, based on the Figma designs | Poppins throughout | Changing this affects every screen | |
| V2 | Lavender, pink, peach, cream | Bright purple with strong green, blue, yellow and orange for decisions; gradients | Contrast needs rechecking | |
| V3 | White pages, tinted cards | Off-white pages, white cards, soft shadows | | |
| V4 | Light only | DEV only: dark mode with a sun/moon switch | Current's colours are fixed in many places | |
| V5 | Loading spinners | DEV only: placeholder blocks, staggered entrances, counting numbers | | |
| V6 | No web extras | DEV only: install prompt and a phone frame on desktop | Current's project notes say the web build fails | |

## 11. Already in Current but can't be opened

I found no way into these from Current's screens: **Chatbot, Challenges, Events list, My Bundles, Online resellers, Sort history, Contact page.** Having the file may save work. Each one still needs checking for old data, styling and claims before it's reconnected.

## 12. Suggested shortlist

This is my recommendation, based on code and the review plan, not on testing.

| Priority | IDs | Why |
|---|---|---|
| **Take first** (mostly screen work) | S1, S3, R-1, R-3, R-7 | Clearer photo step and result. Supports plan R5, R6 and R8 |
| **Good next** | H6, H7, D-1, D-3, C5 | Useful, and mostly uses data or patterns you already have |
| **Decide on scope** | C2–C4, C6, F1, F3, P5, M2, M3 | Need moderation, privacy, location, server or navigation decisions |
| **Adapt carefully** | R-2, S7, H2, R-6, R-9 | Need honest wording, sources or a fix to the flow |
| **Don't copy** | MAIN's timed analysis, C11, H8, D-2, optional damage in S6, AI claims | Misleading, or goes against the review plan |

If you're still running participant testing, note which build each person saw. Interview findings don't cover newly added features.
