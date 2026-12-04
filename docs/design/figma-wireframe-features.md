# Sorty wireframes: features and how they compare with the app

**Source.** `docs/design/wireframes/Sorty app screens.fig`, exported 2026-12-04. The file has one page, "Sorty wireframes (based on interview codes, RQ2 prototype feedback)". It holds 15 phone screens at 390×844, and under each one a **"Why it looks like this (interview codes)"** note that links each design choice to interview participants P4–P8.

**How this was read.** The `.fig` file was decoded directly: every text layer and note below is copied from the file. The "In the app now" column comes from searching the current code (branch `PICOGS402_NEW`). Treat it as a guide and check it before planning work.

**Status key:**

| Status | Meaning |
|---|---|
| ✅ Have | Already in the app, much as drawn |
| 🟡 Partly | Something similar exists, but it differs or is missing pieces |
| 🆕 New | Not in the app |
| ⚠️ Differs | The app does it another way on purpose; this needs a decision |

---

## Applied so far (2026-12-04)

These need no product decision and no new backend, so they're done:

| Change | Wireframe | Where |
|---|---|---|
| "Wanted" → **"Needed"** (Community tab and result card: "Needed by 2 sample organizations") | 3, 8 | `community.dart`, `demo_wishlists.dart` |
| "My clothes" → **"My closet"** (tab, Home shortcut, page title, messages) | 9 | `main_navigation.dart`, `home.dart`, `my_sorts.dart`, `sort_result.dart` |
| Accept button → **"Go with Donate"** ("I’ll keep it" for Keep). "Not quite right" stays, because it opens the feedback form rather than other options. | 3 | `sort_result.dart` |
| Home sort card: "Tell us about something you’re done with and we’ll suggest what to do with it. Takes about a minute." Not the wireframe’s "Snap a photo", because photos aren’t assessed (review A2). | 1 | `home.dart` |
| Sort screen: "Step 1 of 2" | 2 | `sort_clothes.dart` |
| Plan card: "+50 pts for each item you check in" | 4 | `clear_out_bag.dart` |
| Impact: water shown with a shower comparison ("≈ N showers", 65 L per shower, US EPA WaterSense; source added to the sources text) | 6 | `impact_service.dart`, `stats_screen.dart` |
| My closet: "N hangers freed up · from M items you sorted" at the top | 9 | `my_sorts.dart` |
| **3-step onboarding**, shown once right after sign-up (not on sign-in, and not to existing accounts). Skip on every step; "Start sorting" opens the Sort tab, Skip lands on Home. If the app closes mid-way, it shows again next launch (`needsOnboarding` on the user doc). | 13–15 | `welcome/onboarding.dart`, `main_navigation.dart`, `auth_service.dart`, `user_service.dart` |
| **Nudge frequency** (Seasonal · Quarterly · Monthly · Off; default Seasonal) chosen in onboarding step 3, changeable in Settings → "Clear-out reminders". Saved as `nudgeFrequency`. After "Not now" or a goal, the Home prompt stays away until the next month / quarter / season (and at least until a running goal ends). **Off** removes the prompt from Home, but a running goal still shows. Accounts with no saved choice keep the old 7-day rule. | 10, 15 | `app_user.dart`, `home.dart`, `settings_screen.dart`, `widgets/nudge_frequency_sheet.dart` |

**Why "Needed" and not "Needed nearby":** the Community tab doesn't use your location, and a test (`community_bag_test.dart`) deliberately stops it from saying "nearby". Add "nearby" once the list is really sorted by distance.

**Not done, because it isn't only a wording change:** the damage chips with sizes (screen 2). The app's damage question is a detailed form that feeds the decision model, so changing it changes recommendations.

Everything else in this document needs a decision (see "Where the wireframes differ") or new infrastructure (see "New features").

---

## Navigation

The wireframes' bottom tabs are **Home · Sort · Impact · Community · Profile**.

The app's tabs are Home · Sort · **My clothes** · Community · Profile.

In the wireframes, **Impact has its own tab** ("Own tab, because impact page was hard to find", P8). **My closet** is reached from the Home "Clear-out bag" card ("See all my clothes and plan drop-off →"). ⚠️ Differs.

---

## 1. Home

**On screen:**
- "Sorty / by DreamStill" header and the line "Every garment deserves a next best life."
- **Sort card:** "Got something to sort? Snap a photo. Takes about a minute." with a big "Sort a garment" button.
- **Impact summary:** a progress bar, "3.2 kg sorted · 5,120 L water saved", and "See my impact →".
- **Goal (optional):** "Goal for this clear-out (optional)" with the chips *Just 1 · 3 items · 5 items · No goal*.
- **Clear-out bag:** "Clear-out bag: 2 items", with "See all my clothes and plan drop-off →".
- **Seasonal nudge:** "Spring is coming. Review your closet?" with "Swap event Sat 14 → add to calendar".

**Why (notes):**
- Sort button big and first (P4, P8: home should show goal, sorting, impact).
- Impact summary bar on home (P8).
- **Goal is optional and per session, not weekly** (P5, P6, P8).
- Seasonal reminder, not constant pings (P6, P7, P8).
- The bag has a label, since "clear-out bag" was not intuitive (P6).

| Feature | In the app now |
|---|---|
| Big sort card first | ✅ Home hero, "Sort my clothes!" |
| Impact summary on home | ✅ Home impact card |
| Goal per clear-out, optional (1 / 3 / 5 / none) | ⚠️ The app's goal is per **week or season**, with targets 1 / 3 / 5 / 10 |
| Labelled clear-out bag card linking to the closet and plan | 🟡 There's a "My bag" tile; the wording differs |
| Seasonal nudge with a calendar link to a swap event | ✅ Seasonal nudge and event calendar exist. Check they're combined like this. |

---

## 2. Sort ("Add a garment", step 1 of 2)

**On screen:**
- "Photo tips: lay it flat, use daylight, show the tag."
- Front and Back photo slots, each with "Camera | Camera roll".
- **Condition** chips: *New with tags · Gently used · Signs of wear*.
- **Any damage?** chips: *None · Small stain · Small tear (smaller than a coin) · Big hole*.
- "More details (optional) ▸", collapsed.
- "See my options" button, with "+10 pts when you finish sorting" under it.

**Why (notes):**
- Camera roll upload liked (P5).
- Photo tips, because standards were unclear (P6).
- Condition labels like ThredUp, which were really helpful (P4).
- Damage chips with clear sizes, not a free-text box (P4, P5).
- Extra details hidden and optional, otherwise "too much" (P7).
- Points shown, since photos are the biggest hurdle (P7).

| Feature | In the app now |
|---|---|
| Camera or camera roll per photo | ✅ |
| Photo tips | ✅ "For a good photo" card |
| Front and back slots | ✅ The app also has an optional brand-tag slot |
| ThredUp-style condition labels | 🟡 The app rates condition (shown as "3 out of 4 · Good"). Check whether it asks with these three labels. |
| Damage chips with sizes ("smaller than a coin") | 🟡 The app has a damage question and a damage-marking dialog; the size wording is new |
| Optional details collapsed | 🟡 Check the "Additional details" section |
| **+10 points for finishing a sort** | ⚠️ The app gives **no points for sorting**, only for check-ins (50), to stop farming. This also contradicts the wireframes' own note on screen 5 ("Points only for real check-ins", P4). Needs a decision. |
| "Step 1 of 2" progress | 🆕 |

---

## 3. Result

**On screen:**
- Item name as the title ("Blue denim jacket"), with "Gently used · No damage · **Edit item**".
- **Pick card:** "Sorty's pick: Donate", then the reason "Good condition and no big brand, so a thrift store is the best fit. Resale would earn little.", a chip "**Needed by 2 orgs near you**", and "See where to take it →".
- **Other options**, listed as tiers:
  - "Resell · about $8 to $15 (Best if you have time to list it)"
  - "Repair (Not needed here)"
  - "Recycle (For items with big damage)"
- Side-by-side buttons: "**Go with Donate**" and "**Try something else**".

**Why (notes):**
- Reason text bigger, since the "why" text was too small (P6).
- **Gentler words instead of accept/reject** (P5), buttons side by side (P6).
- Price estimate for resell (P6).
- "Wanted nearby" renamed and explained, since it was misread (P7, P8).
- "See where to take it" moved next to the wanted section (P4, P6).
- Options shown as tiers, fewer on the page (P6).
- Edit the item without rescanning (P6).

| Feature | In the app now |
|---|---|
| Recommendation card with reasons | ✅ ("Why this decision") |
| Bigger reason text | 🟡 Check the size |
| "Needed by N orgs near you" next to "See where to take it" | 🟡 The app can offer an item to orgs ("Reserved for …"), labelled "Wanted". Rename to **"Needed nearby"** and move it into the pick card. |
| Resell price range | 🟡 The app has price estimation; check it's shown on the Resell option |
| Each option has a one-line "when it fits" | 🟡 The app has options with descriptions; "Not needed here" style is new |
| "Go with X" / "Try something else" | ⚠️ The app uses Accept / Not quite right / Reject. Rename to match. |
| Edit item from the result | 🟡 The app can change the option later; editing item details is not confirmed |
| Item name as the title | 🆕 Items don't have user names yet (see screen 9) |

---

## 4. Drop-off plan

**On screen:**
- "Your drop-off plan", "Total about 35 min · walkable".
- Day chips: *Sat 14 · Sun 15 · **Split over 2 days***.
- Stops, each with a **Change** link:
  - "1 Value Village: 12 min walk · takes jackets · open till 6pm"
  - "2 Big Brothers pickup: **From your door** · Thu 10am to 2pm"
- A map with "pins match the stops above".
- "Add to calendar": *Google Calendar · Apple Calendar*.
- "Remind me the day of · On" and "**Invite a friend to come along**".
- Button: "Save my plan (+50 pts when you check in)".

**Why (notes):**
- Stops first, map after (P4).
- Trip time and a walkable route, since pins without a plan are hard to act on (P8).
- Change-location button, since it picked a default (P6).
- Split over days (P4); one trip only on ambitious days (P7).
- Google or Apple calendar choice (P5).
- Invite a friend (P8).
- Map should use the user's real location (P4, P8).

| Feature | In the app now |
|---|---|
| Stops listed before the map | ✅ The clear-out bag lists stops first |
| Pick a day | ✅ "Pick a day" |
| Day-of reminder | 🟡 There's a Home banner on the planned day; no phone notification |
| Total trip time and walking time per stop | 🆕 Needs routing (for example a directions API) |
| Opening hours and "takes jackets" per stop | 🆕 / 🟡 Depends on the location data |
| Change a stop | 🆕 |
| Split over 2 days | 🆕 |
| Charity pickup from your door | 🆕 |
| Choice of Google or Apple calendar | 🟡 The app adds to a calendar; the choice is new |
| Invite a friend along | 🆕 |
| Map on the same screen, using real location | 🟡 There's "Open the trip in Google Maps" and a separate Map tab |

---

## 5. Check-in and follow-up ("At the store")

**On screen:**
- "Opens straight from your reminder, no hunting for the QR."
- A QR code for the counter, and the chip "Check in = +50 pts".
- "**Add points card to Apple Wallet**".
- Notification preview: "Still in your bag: 2 items. Drop them off today for bonus points."
- "Missed your drop-off? Pick another day and keep your bonus." with a "Plan another day" button.

**Why (notes):**
- QR check-in was liked and quick (P5, P8).
- Points only for real check-ins (P4).
- Apple Wallet points card instead of scanning (P8).
- Nudge on the day, plus plan another day if missed (P5, P8).
- **Bonus points for going on the planned day** (P5).
- Notification that stands out, phone not email (P7, P8).

| Feature | In the app now |
|---|---|
| QR check-in, +50 points | ✅ `QrCheckInScreen`, 50 points |
| Opens straight from the reminder | 🆕 Needs push notifications |
| Apple Wallet points card | 🆕 Needs signed Wallet passes, which means a backend |
| Day-of phone notification | 🆕 Needs push notifications (FCM) |
| Missed it → plan another day, keep the bonus | 🟡 Home has a missed-day prompt; "keep your bonus" is new |
| Bonus for going on the planned day (+20, see screen 7) | 🆕 |

---

## 9. My closet

**On screen:**
- "**12 hangers freed up**, from 14 items you sorted".
- Filter chips: *All · In my bag · Done · Kept*.
- Item rows: photo, name, option and place (for example "Donate · Value Village", "Kept · has a story", "Resell · about $12", "Donated Sat 14"), and a status pill (*In bag · Kept · Listed · Done*).
- "Tap an item to **name it**, edit it, or change its option".

**Why (notes):**
- A place to see every item and where it is, since the clear-out bag was not intuitive (P6).
- Hangers freed up was a liked number (P4, P5).
- **Naming items makes letting go easier** (P5).
- Edit an item instead of rescanning (P6).
- Likes seeing what she has done (P4).

| Feature | In the app now |
|---|---|
| List of every sorted item with status | ✅ `MySortsScreen` ("My clothes") |
| Hangers-freed headline | 🟡 Hangers appear on Impact and Profile, not at the top of the closet |
| Filters *All / In my bag / Done / Kept* | ⚠️ The app has *All / To do / Done / Up for grabs* |
| Option and place on each row, status pill | 🟡 Similar; check the wording |
| Name an item | 🆕 |
| Edit item details | 🟡 Changing the option exists (`ChangeOptionSheet`); editing details is not confirmed |
| Keepsake ("has a story") | ✅ Keepsake choice exists |
| Title "My closet" | 🆕 Rename from "My clothes" |

---

## 6. Impact

**On screen:**
- "Your impact: based on drop-offs you checked in".
- Big number: "3.2 kg kept out of landfill / About 12 hangers freed up".
- Tiles: "5,120 L water saved **≈ 30 showers**" and "12 hangers freed up".
- "How we calculate this ▸: numbers, formulas and sources, in plain words."
- "**Where your items went**: Value Village 4 items / Big Brothers 2 items".
- "By item": the item list, for example "Blue denim jacket · Donated".

**Why (notes):**
- Impact numbers first, item list after (P4).
- Own tab, because the impact page was hard to find (P8).
- Landfill, water and hangers up top; **CO2 hidden in details** (P4, P5, P6).
- **Comparisons**, so kg and litres are easy to picture (P5, P8).
- Fine print and sources liked; keep them (P4, P8).
- Store-specific numbers to build trust (P5).
- Numbers only count real drop-offs, so they feel real (P8).

| Feature | In the app now |
|---|---|
| Landfill, hangers and water figures | ✅ `StatsScreen` |
| "How we calculate this" with sources | ✅ |
| Counts only real drop-offs | ✅ |
| CO2 moved into the details | ⚠️ The app shows CO2e as one of the four main tiles |
| Everyday comparisons ("≈ 30 showers") | 🆕 |
| Where your items went, by store | 🆕 |
| By-item list | 🆕 / 🟡 |
| Its own tab | ⚠️ See Navigation |

---

## 7. Profile and rewards ("Points")

**On screen:**
- "850 pts", with a progress bar and "150 more for $10 off $30 at a partner store".
- **How you earn points:**

  | Action | Points |
  |---|---|
  | Sort an item | +10 |
  | Check in at drop-off | +50 |
  | Go on your planned day | +20 bonus |
  | Share and tag @dreamstill | +20 |

- "Add points card to Apple Wallet".
- "Friends (optional)": a leaderboard "1 Alex 160 / 2 You 120 / 3 Sam 90", with "Invite friends + Share my reward".
- Footer: "Rewards: thrift + big brands · Notifications: personalize →".

**Why (notes):**
- Show what each action earns (P5, P7).
- A reachable reward: "$10 off $30 was a pretty good one" (P5).
- Bigger-brand rewards would motivate more (P7).
- **Points, not badges** (P8).
- Leaderboard with friends, **opt-in only** (P5, P8).
- Wallet card to keep track (P8).

| Feature | In the app now |
|---|---|
| Points balance and progress to the next reward | ✅ `RewardsScreen`, Home "Points & rewards" |
| A list of what earns points | 🟡 There's help text; the app's earning rules differ: check-in 50, goal reached 100 (25 for a goal of 1), nothing for sorting or sharing |
| Planned-day bonus, share-and-tag bonus | 🆕 |
| Apple Wallet card | 🆕 (see screen 5) |
| Opt-in friends leaderboard | 🆕 Needs friends, which the app doesn't have |
| Big-brand rewards | Content and partnerships, not code |
| Link to notification settings | 🆕 (see screen 10) |

---

## 8. Community

**On screen:**
- Tabs: *Needed nearby · Events · Up for Grabs*.
- Sort and filter chips: "Sorted: closest first ▾", *Size*, *Clothing only*.
- Org card: "Big Brothers Vancouver · 1.2 km. Needs: men's jackets, sizes M to XL", with an "Offer an item" button.
- Claimed org card, shown differently: "Chapel Thrift · 2.4 km. Claimed. Waiting for drop-off."
- Event: "Spring Swap · Sat 14 · 10 going", with "Add to calendar · Why go: meet people with shared style".
- "Up for Grabs · friends only: Claim with a token. A chat opens after to pick a time. Hub pickup also available."

**Why (notes):**
- "Wanted nearby" renamed **"Needed nearby"** because it was read the wrong way (P7).
- Sorted by distance (P4).
- Events inside Community, easy to add to calendar (P4, P7).
- Claimed items look different, so it's clear (P5).
- Up for Grabs with friends, and a chat after claiming (P8).
- Hub pickup feels safer than meeting a stranger (P4, P8).
- Size and clothing-only filters (P5).

| Feature | In the app now |
|---|---|
| Community tabs | ⚠️ The app has *Hub · Items · Tips · Events*. The wireframes have no Tips tab and put org needs first. |
| Org needs ("Needs: men's jackets, M–XL") and Offer an item | 🟡 There's a "Wanted" label and offering to orgs from the result screen. Rename to "Needed nearby" and make it browsable here. |
| Sorted closest first | 🟡 Location exists (`LocationService`); check the sort order |
| Size and clothing-only filters | 🆕 / 🟡 The app has an item-type filter |
| Events with add to calendar, "N going", "why go" | 🟡 Events and calendar exist; "N going" and "why go" are new |
| Claimed items styled differently | ✅ / 🟡 |
| Chat after claiming, hub pickup | ✅ Chat and hub handover exist |
| Friends-only items | 🆕 Needs friends |

---

## 10. Notification settings

**On screen:**
- "Notifications: you choose how and when Sorty nudges you."
- How often: *Seasonal · Quarterly · Monthly · Off*.
- Best time of day: *Morning · Afternoon · Evening · Any time*.
- How: *Phone notification · Email*.
- Switches for each type:
  - Day-of drop-off reminder
  - Missed it? Plan another day
  - New items wanted near me
  - Events and swaps
  - Friends activity
- Preview: "Spring is here. Want to review your closet this weekend?"

**Why (notes):**
- Reminders felt necessary, but too many would bug her (P5, P7).
- Seasonal or quarterly, not weekly (P6, P7, P8).
- Any time of day was useful (P8).
- Phone over email (P8).
- Day-of nudge, and plan another day if missed (P5, P8).

| Feature | In the app now |
|---|---|
| The whole screen | 🆕 There are no notification settings. The preferences could be saved to the profile first; actually sending notifications needs push (FCM) and an email service. |

---

## 11. Up for Grabs

**On screen:**
- "**You have 2 tokens.** Give an item away = +1 token. Claim an item = 1 token."
- Filters: *Tops · Bottoms · Outerwear · Shoes* and *Size: M · Within 2 km · Friends only*.
- "Sorted: closest first".
- Items: "Green cardigan, M · 0.8 km · from Alex (friend)" with "Claim · 1 token". Already-claimed items show "Claimed".

**Why (notes):**
- Filters for clothing type, size, distance and friends only (P5, P8).
- Sorted by distance (P4).
- Friends-only listing option, since friends are trusted (P8).
- Claimed items look different (P5).
- **Token-based, since it makes more sense than pairing** (P7).

| Feature | In the app now |
|---|---|
| Browse items others are giving away | ✅ "Up for grabs" items in Community |
| **Tokens** (+1 for giving, −1 for claiming) | 🆕 A new economy, separate from points |
| Filters for type, size, distance, friends | 🟡 Type exists; size, distance and friends are new |
| Size on each item | 🆕 Size isn't asked for when sorting |
| Claimed state | ✅ |

---

## 12. Claim with a token

**On screen:**
- Item: "Green cardigan, Size M · 0.8 km · from Alex (friend)".
- "Use 1 token. You have 2 tokens. After this you will have 1."
- Pickup: *Hub pickup (safer) · Meet Alex*.
- Pickup time: *Sat 10am · Sat 2pm · Sun 11am*.
- Rules: "Claim within **48 hours** or your token comes back and the item is open again. A chat opens after you claim. Show your claim code at pickup."
- Button: "Claim with 1 token".

**Why (notes):**
- Token to claim, so it's clear who gets it (P7).
- Unredeemed claims were a problem, so a 48-hour limit (P8).
- Chat opens after claiming (P8).
- Claim code to prove it at pickup, since that was unclear (P5).
- Hub pickup preferred over meeting someone (P4, P8).

| Feature | In the app now |
|---|---|
| Hub pickup, claim code, chat after claiming | ✅ `ClaimService` handover, chat |
| Claim expiry | ⚠️ The app allows **7 days** (`ClaimService.claimDays`); the wireframes say **48 hours** |
| Pay with a token | 🆕 (see screen 11) |
| Choose a pickup time slot when claiming | 🆕 |
| Meet the giver instead of a hub | 🆕 / 🟡 Check whether meeting directly is allowed |

---

## 13–15. Onboarding (3 steps)

**On screen:**
- Every step has "Sorty by DreamStill", a **Skip** link, an illustration placeholder, step dots and a button.
- **Step 1:** "Snap it. Sorty finds its next best life." / "Sorty is for anyone who wants to clear out slowly, not in one big day." / Next
- **Step 2:** "Get a plan you can actually follow." / "Stops, trip time and a calendar reminder, all in one place." / Next
- **Step 3:** "Make it yours." / "Pick when we nudge you. You can change this anytime." / *Seasonal · Quarterly · Monthly · Off* / **Start sorting**

**Why (notes):**
- 3-step onboarding to get familiar with the app (P7).
- "Sorty is for someone who…" framing, so users see themselves (P5).
- Branding shown from the start (P6).
- Slow decluttering, not one big day (P5).
- Set nudges right away so they feel personal (P5, P6, P7, P8).
- Can change later in Notifications (P8).

| Feature | In the app now |
|---|---|
| 3-step intro with Skip | ✅ Done: after sign-up, first run only (see "Applied so far") |
| Choosing nudge frequency during onboarding | ✅ Done: drives the Home clear-out prompt; no push or email yet |
| "Clear out slowly" framing | ✅ Done (step 1 copy) |

---

## Summary

### New features (not in the app)

| # | Feature | Screens | What it needs |
|---|---|---|---|
| 1 | **Notification settings** (frequency, time of day, phone or email, switches per type) | 10, 15 | Saving preferences is simple. Sending needs push (FCM) and email. |
| 2 | ~~**3-step onboarding** that ends with picking a nudge frequency~~ ✅ done | 13–15 | UI only |
| 3 | **Tokens** for Up for Grabs (give +1, claim −1) | 8, 11, 12 | Data model and rules |
| 4 | **Pickup time slots** when claiming | 12 | Data model |
| 5 | **Friends**: friends-only items, opt-in leaderboard, "from Alex (friend)", invite a friend along | 4, 7, 8, 11 | A social graph, which the app doesn't have |
| 6 | **Apple Wallet points card** | 5, 7 | Signed passes, so a backend |
| 7 | **Smarter drop-off plan**: trip time, walking time, opening hours, change a stop, split over two days, charity door pickup | 4 | Directions API and richer location data |
| 8 | **Choice of Google or Apple calendar** | 4 | Small |
| 9 | **Name an item**, and **edit item details** without rescanning | 3, 9 | Small to medium |
| 10 | **Impact comparisons** ("≈ 30 showers") and **where your items went, by store** | 6 | Small |
| 11 | **More ways to earn points**: +10 per sort, +20 planned-day bonus, +20 share and tag | 2, 5, 7 | Rules change; see the decisions below |
| 12 | **Size** on items and a size filter | 8, 11 | Add size to the sort form |
| 13 | **Event details**: "N going", "why go" | 8 | Small |

### Where the wireframes differ from the app (decisions needed)

| Topic | Wireframes | App today | Note |
|---|---|---|---|
| Points for sorting | +10 per sort | 0; only check-ins earn | The wireframes contradict their own note "Points only for real check-ins" (P4) |
| Claim window | 48 hours | 7 days | P8: unredeemed claims were a problem |
| Clear-out goal | Per clear-out: 1 / 3 / 5 / none | Per week or season: 1 / 3 / 5 / 10 | P5, P6, P8 |
| Tabs | Home, Sort, **Impact**, Community, Profile | Home, Sort, **My clothes**, Community, Profile | P8 couldn't find Impact |
| Community tabs | Needed nearby, Events, Up for Grabs | Hub, Items, Tips, Events | Tips isn't in the wireframes |
| Result buttons | "Go with Donate" / "Try something else" | Accept / Not quite right / Reject | P5 wanted gentler words |
| Closet filters | All, In my bag, Done, Kept | All, To do, Done, Up for grabs | |
| CO2 | Hidden in the details | One of four main tiles | P4, P5, P6 |

### Renames and wording, which are quick to apply

| From | To |
|---|---|
| "Wanted" | **"Needed nearby"** (P7, P8 misread it) |
| "My clothes" | **"My closet"** |
| Accept / Reject | **"Go with X" / "Try something else"** |

- Add "Takes about a minute" to the sort card.
- Use "+50 pts when you check in" on the save-plan button.
- Each option on the result gets a one-line "when it fits".

### Visual spec in the file

| What | In the wireframes | In the app now |
|---|---|---|
| Font | **Inter** throughout: Bold 24 for titles, Semi Bold 13–15 for labels, Regular 11–12 for body | Alegreya / Alegreya Sans |
| Text | `#1E3A2E` | Site's `#17342A` |
| Secondary text | `#5B6B62` | `Figma.muted` `#56685F` |
| Lime | `#DDEE7A`; pale lime `#EAF0C8` / `#F1F5C8` | Site's `#D7EF70` |
| Page | Cream `#FDF8EC` | Site's `#FFF9ED` |
| Info cards | Sky `#ADD8E6` | |
| Quiet outlines | Beige `#D9D2BC` | |
| Corners | 16px on cards and chips (24–28 on the phone frame) | |
| Outlines | 1px, and 1.5px on selected chips | |
| Shadows | None | Light blurred shadow under cards, no outlines (`Figma.lift`) |

The wireframe colours are within a shade of the DreamStill colours the app now uses. Two things differ. The wireframes use **Inter**, the website's font, while the app still uses Alegreya. The wireframes use 1px outlines and no shadows. Since 4 December the app has no card outlines and uses a light blurred shadow instead (`Figma.lift`, see dreamstill-brand.md section 1b). To match the wireframes exactly, set `Figma.lift` to an empty list.
