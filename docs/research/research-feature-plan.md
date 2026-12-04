# Sorty: what I built for my COGS 402 study, and why

Last updated: Nov 2, 2026

## Contents

1. [The short version](#the-short-version)
2. [What the app was like before](#1-what-the-app-was-like-before)
3. [What I built](#2-what-i-built)
4. [How it links to my research](#3-how-it-links-to-my-research)
5. [Where to find participant data](#4-where-to-find-participant-data)
6. [What's fake or simplified](#5-whats-fake-or-simplified)
7. [Ideas for later](#6-ideas-for-later)
8. [Running it](#7-running-it)

---

## The short version

Sorty helps people decide what to do with clothes they don't want anymore: **resell, donate, recycle or repair**.

For COGS 402 I turned it into a **demo prototype** that I walk participants through. It matches our Figma designs and saves what people choose to Firebase, so I can look at it afterwards.

### My research questions

- **RQ1:** What cognitive and behavioural barriers stop people from following through on sustainable clothing disposal after they've decided what to do with an item?
- **RQ2:** How can behaviour change techniques be built into the Sorty app to reduce those barriers?

### The big idea: the intention–behaviour gap

People often *mean* to donate or resell something, but the bag sits by the door for months. So the demo doesn't stop at "here's what to do with it". It also:

- helps people **plan and actually do** the drop-off
- tracks **whether they did it**
- asks **why** when they say no

---

## 1. What the app was like before

Before my changes, the version people could try was the DreamStill web demo at **[dreamstill.ca/demo](https://dreamstill.ca/demo)**.

### What the website does

- **Photo → AI answer.** You upload photos, and the AI gives **one** answer with an estimated value and a "Why this decision" note.
- **Accept or correct.** You can accept, or pick a different answer. Correcting is only used to **train the AI**. It never asks *why* you disagree.
- **Impact stats.** Shows kg diverted and CO₂e saved. These go up **as soon as you sort**, not when the item leaves your house.
- **Points and rewards** from local partners. Many parts were still "coming soon".
- **Community** tips and events, a chat assistant, resale sites, drop-off spots and guest mode.

*(I checked the impact behaviour myself. The rest comes from the website's wording.)*

### What was missing for my research

- **Only one option is shown.**
  → I can't tell if people would choose differently if they saw all the options.
- **Disagreeing never asks why.**
  → RQ1 is all about *why* people don't follow through.
- **The journey ends at the answer.**
  → Nothing tracks whether the item was actually dropped off. That gap is what I'm studying.
- **Impact counts when you sort, not when you act.**
  → People get credit for *planning* to donate, which hides the gap.
- **Impact numbers have no published source.**
  → Harder to trust (WRAP 2025: people already don't trust where clothes go).
- **Nobody asks for specific items.**
  → Nothing gives a piece of clothing a specific home.

The Flutter code in this repo was even further behind than the website. The scan was fake, Resell could never come up, and saying no erased the recommendation. I fixed those first.

---

## 2. What I built

The app has **5 tabs: Home · Sort · My clothes · Community · Profile**, all styled to match the Figma.

This section follows the order a participant uses the app.

### 2.1 Home

- **Clear-out nudge + goal.** A seasonal card asks, for example, *"Fall closet switch! Want to clear 5 things this week?"*
  - The message changes with the time of year: "Spring's here!" (Mar–May), "Moving season!" (Aug–Sep), and so on.
  - They can pick **3, 5 or 10**.
  - If they say yes, a progress bar shows *"2 of 5 things cleared"*. "Not now" shrinks it to a small *"No goal this week. Change your mind? Set a goal"* card, so they can still pick one later that week. Each answer is saved, so a "not now" followed by a yes shows up in the data.
- **Drop-off reminder.** On their planned day: *"Today's your drop-off day!"* If the day passes: *"Still in the bag"*.
- **Your impact:** *"3.2 kg kept out of landfill · 5 hangers freed up"*.
- **Points & rewards** card: points, badges and goals done, plus how far they are from the next coupon.
- **Coming up:** a DreamStill Clothing Swap with an "I'm interested" button, which adds it to their calendar.

### 2.2 Sorting an item (Sort tab)

1. **Add a photo of the front and the back.** Both are required before "Scan now" works, since damage is often on the back. Works on a phone and in a web browser. Both photos show on the item's page.
2. **Fill in the details:** item type, brand, materials (for example 60% cotton), and any damage with how bad it is.
3. **Tap "Scan now".** The real decision tree picks the best option and gives a condition rating out of 4 stars.

### 2.3 The result screen

- **The answer comes first, with one price and a reason:**
  - *"Resell: ~$25"*
  - *"Why? No damage. Patagonia usually sells well secondhand."*
- **All the options are shown:** Resell, Donate, Recycle and Repair, with Sorty's pick marked **Recommended**.
- **A fifth option: "Keep & wear it."** Nothing goes in the bag and no impact is counted, but it's saved, so I can see how often people keep things.
- Each option shows its impact (kg, CO₂, water).
- They can **accept the recommendation or choose another**. Both are saved.
- **"Wanted by N nearby":** local organizations that want this kind of item. Each one has its own **Offer** button: the item is reserved for that organization, "Get directions" opens Google Maps to them, and they become a stop in the clear-out bag (`offeredDirect: true`, `handoverHub` = the organization). Or they can **leave it at a hub** for any of them.
- A map of drop-off spots, and **share on socials** (tag @dreamstill).

### 2.4 Saying no

A short form pops up:

- **Why not?** They tap reasons, for example "it's worth more", "too sentimental" or "nowhere convenient".
- **What would you do instead?** Resell, donate, recycle, repair, keep it, or throw it out.
- **An optional note.**

The original recommendation is **kept**, so I can see what was rejected.

### 2.5 Accepting → the clear-out bag → drop-off

**Accepting means "I plan to do this", not "I did it".** The item goes into the **clear-out bag**.

- **One trip.** The bag groups items by where they need to go and shows them as **one trip** on a map: numbered stops, a line between them, and an "Open the trip in Google Maps" button.
- **Plan your drop-off.** They pick a day and time. **"Add a reminder"** puts the trip in Google Calendar.
- **Check in at each stop.** They **scan the QR code** there, or type the code.
- **Done without a code.** They can still mark items done themselves ("Done, no code"). This counts for impact but earns **no points**.
- **Impact only counts once an item is done.**

**In a session:** there are no real QR codes posted at the stops yet, so the participant types the stop's short code on the check-in screen. Each stop has a one-word code (list below). Only the researcher knows this, so participants can't give themselves points.

| Stop | Code |
|---|---|
| Hunter & Hare | `hunter` |
| Mintage Vintage | `mintage` |
| Front & Company | `front` |
| Turnabout Luxury Resale | `turnabout` |
| Value Village Vancouver | `valuevillage` |
| Salvation Army Thrift Store | `salvation` |
| BC SPCA Thrift Store | `spca` |
| DTES Women's Centre | `dtes` |
| FabCycle | `fabcycle` |
| H&M Garment Collecting | `hm` |
| UNIQLO RE.UNIQLO | `uniqlo` |
| Busy Bee Tailor | `busybee` |
| Main Street Mending Co. | `mending` |
| Vancouver Repair Café | `repaircafe` |
| Sew & Sew Alterations | `sewsew` |
| DreamStill pop-up (hub) | `popup` |
| Kits Community Centre front desk (hub) | `kits` |
| FabCycle drop-off bin (hub) | `fabcyclebin` |
| Kits Community Shelter (sample org) | `kitsshelter` |
| Riley Park Sewing Collective (sample org) | `rileypark` |
| Mount Pleasant Family Hub (sample org) | `familyhub` |

### 2.6 Points, badges and coupons

Points **only come from QR check-ins**. Scanning, accepting and "Done, no code" earn nothing.

| Action | Points |
|---|---|
| Check in with the QR code | +50 per item |
| Mark done without a code | 0 |
| Reach a weekly clear-out goal (counted in QR check-ins) | +100 |

- **Coupons.** Points can be swapped for sample **thrift-store coupons**, for example *$5 off at Front & Company* for 150 points. Each gives a code like `DEMO-7KQ2XM`.
- **Badges.** 9 to earn, for example First drop-off, Checked in, One-trip wonder, Goal getter, Fixer and Wear it longer.
- **Weekly goals.** Every goal they said yes to, marked completed, in progress or missed.

**Why it works this way:** points reward follow-through that's actually verified, so no one can farm them by tapping, and coupons send people back to secondhand shopping.

### 2.7 My clothes, Community and Profile

- **My clothes:** a photo grid of everything sorted. Filters: To do / Done / Rejected / Up for grabs. There's a shortcut to the clear-out bag at the top.
  - *Deleting:* any item can be deleted from its page, which removes its photos. Unfinished items are removed completely. Finished items keep a bare record (status, decision, check-in, `deleted: true`), so points and impact don't drop and the balance can't go negative. Claimed items can be deleted too; the pop-up warns that this cancels the pick-up.
- **Community:**
  - *Wanted nearby*: wishlists from sample organizations. **Only organizations have wishlists.**
  - *Up for grabs*: clothes participants have listed, with real photos. The first claim wins.
  - *My claims*: a third tab listing what you've claimed and where to pick it up, with a **Cancel** button that puts the item back up for grabs (saved as `claimCancelledAt`).
- **Profile:** name, photo, profile type (individual or organization), location, impact, points & badges, invite friends, settings.

### 2.8 Impact numbers and their sources

| What | How it's worked out | Source |
|---|---|---|
| kg kept out of landfill | Average weight for the item type (T-shirt 0.21 kg, jeans 0.568 kg…) | EU JRC, *IMPRO-Textiles*, Beton et al., 2014 |
| CO₂ saved | 5.25 kg per kg reused | WRAP, *Valuing Our Clothes*, 2017, p. 39 |
| Water saved | ~1,600 L per kg reused | Same WRAP report |
| Hangers freed | 1 per finished item (not shoes or accessories) | My own simple measure |

Resell, Donate and Repair count as "reuse". Recycle only counts weight, because WRAP gives no number for recycling.

---

## 3. How it links to my research

Each feature is grouped by the barrier it targets (RQ1), with the behaviour change technique behind it (RQ2).

### Not knowing what to do

- **Real recommendation + condition stars + reason**
  - *Barrier:* people don't know which option suits their item (**capability**, COM-B, Michie 2011)
  - *Technique:* clear instructions, with the reason explained
- **"Resell: ~$25"**
  - *Barrier:* money motivates some people, but they don't know what an item is worth (Joung & Park-Poaps 2011)
  - *Technique:* show a concrete reward
- **All options + "Keep & wear it"**
  - *Barrier:* being told what to do can feel pushy, and some people aren't ready to let go
  - *Technique:* offer a choice. It also lets me measure `followedRecommendation`.

### Not thinking about it in the first place

- **Seasonal nudge + weekly goal**
  - *Barrier:* clear-outs only happen at natural moments (WRAP 2025; Zhu et al. 2024)
  - *Technique:* a **prompt** at the right time (Fogg 2009), plus **goal setting** and progress feedback

### Meaning to do it, but not doing it (the intention–behaviour gap)

- **Accept = to-do, impact only counted when done**
  - *Barrier:* people mean to act and don't (Zhang 2020)
  - *Technique:* a small commitment, plus feedback on what they *actually* did
- **Pick a day + reminder**
  - *Barrier:* the "bag by the door" problem (WRAP 2025)
  - *Technique:* **action planning** (when and where), plus a **reminder**
- **QR check-in**
  - *Barrier:* self-reported "I did it" may not be true
  - *Technique:* verifies the behaviour, so impact isn't over-counted

### It's a hassle

- **Clear-out bag + one-trip map + drop-off map**
  - *Barrier:* convenience is the biggest barrier (Laitala 2014). Several places feel like several errands.
  - *Technique:* make it easier (Fogg). Many trips become one.

### Staying motivated

- **Specific impact with sources, plus hangers freed**
  - *Barrier:* vague "save the planet" messages don't motivate, and people distrust where clothes go (WRAP 2025)
  - *Technique:* specific, believable feedback people can picture (Jiang & Macintyre 2025)
- **Points for follow-through, thrift-store coupons**
  - *Barrier:* some people need an extra reason to act
  - *Technique:* **rewards tied to the target behaviour**. Only verified check-ins earn points.
- **Badges + completed goals**
  - *Barrier:* people lose track of what they've done
  - *Technique:* **self-monitoring** and progress feedback

### Trust and community

- **Org wishlists ("Wanted by 2 nearby") + Up for grabs**
  - *Barrier:* people want to know their clothes will actually be used
  - *Technique:* social **opportunity** (COM-B). Gives an item a specific home, which fits the charity motive.
- **Swap event + share to socials**
  - *Barrier:* acting alone feels less rewarding
  - *Technique:* social support, plus real-world help alongside the app (Schoeppe et al. 2016)

### Finding the barriers (RQ1 directly)

- **Reject reasons + "what would you do instead"**
  - This tells me *which* barriers stop people, so the right technique can be picked.

---

## 4. Where to find participant data

Go to **Firebase Console → project `sorty-ec203` → Firestore Database**.

### `sorts`: one document per item sorted

| Field | What it tells me |
|---|---|
| `recommendedDecision` | What Sorty suggested |
| `recommendationReason` | The reason shown |
| `chosenDecision` | What they picked |
| `followedRecommendation` | true / false |
| `status` | suggested → accepted → completed, or rejected / kept |
| `acceptedAt`, `completedAt`, `rejectedAt` | When each step happened (follow-through time) |
| `plannedDropoffAt`, `plannedStop` | Day they picked, and which stop |
| `completedVia` | `qr` (checked in) or `self-report` |
| `checkInLocation` | Where they checked in |
| `rejectReasons`, `rejectInstead`, `rejectionFeedback` | Why they said no |
| `wishlistChoice`, `offeredTo`, `handoverHub` | Offered to an organization? Where? |
| `listed`, `claimedBy` | Put up for grabs? Claimed by? |
| `itemType`, `brand`, `materials`, `conditionScore`, `resaleLow`, `resaleHigh` | About the item |

### `users`: one document per participant

| Field | What it tells me |
|---|---|
| `profileType`, `location` | Individual or organization; where they are |
| `wishlist` | What an organization wants |
| `clearOutGoal` | Current weekly goal, yes or "not now" |
| `clearOutGoalHistory` | Every answer to the nudge |
| `interestedEvents` | Swap events they tapped "I'm interested" on |
| `redemptions` | Coupons claimed (store, points, code, time) |

Points, badges and completed goals aren't stored. The app works them out from these fields, so they always match what people actually did.

---

## 5. What's fake or simplified

These are fine for a walkthrough, but I should mention them in the write-up.

### Sample data

- Organizations, wishlists and drop-off spots are made up or approximate. They aren't real partners.
- The swap event is made up. It's always "next Saturday" at Mount Pleasant Community Centre.
- Coupons are fake (`DEMO-` codes). **I'll tell participants not to use them.**
- QR codes aren't posted at real shops. Participants type the stop's short code instead.

### Not verified

- "Done, no code" is honour system. `completedVia` shows which items were checked in and which were self-reported.
- Self-reports earn no points, so points can't be farmed. The QR code itself is easy to share or photograph, though, so someone could check in from home.

### Simplified

- Reminders go through Google Calendar, not phone notifications, because the demo runs in a web browser.
- The trip map starts from downtown Vancouver. Google Maps uses their real location once they open the trip there.
- The price is a simple rule (brand × condition), not market data.
- Kids' clothing and shoes aren't in the weight data, so the app guesses 0.5 kg.
- Counting repair as reuse is my own assumption, not WRAP's.

### Study setup

- It uses the **real Firebase database**, so I need to note which accounts were my test accounts.
- Security rules are basic. That's fine for a small supervised study, not for a public release.
- With 10–20 participants, results are **patterns and quotes**, not statistics.

---

## 6. Ideas for later

The detailed technical version, with difficulty scores and phases, is in [full-roadmap.md](../planning/full-roadmap.md).

### Easy

- "What's in the way?" question on to-do items that sit too long. This catches barriers *after* accepting, which is RQ1 again.
- Replace the fun sign-up questions with "what motivates you?" (money / environment / helping people).

### Medium

- Download participant data as a spreadsheet.
- Start the trip from the participant's real location.
- Real phone notifications instead of the calendar reminder.
- Test versions: points vs no points, or specific vs vague impact messages.

### Hard (needs real partners)

- Real QR codes posted at partner shops.
- Real wishlist matching with real organizations, plus "where did my item go?"
- Swipe-to-swap marketplace. This only works with lots of users.

---

## 7. Running it

In the terminal, from the project folder:

```bash
flutter pub get
flutter run -d chrome
```

- Press `R` in the terminal to restart the app if something looks broken.
- `flutter test` runs the checks. All 43 should pass.
- If the map is blank, the Google Maps key needs **Maps JavaScript API** turned on in Google Cloud.

### Where things live in the code

| Part | File |
|---|---|
| Decision tree, price, reasons | `lib/services/decision_service.dart` |
| Impact maths and sources | `lib/services/impact_service.dart` |
| Points, badges, coupons | `lib/services/rewards_service.dart` |
| Trip planning | `lib/services/trip_service.dart` |
| Saving and reading sorts | `lib/services/sort_service.dart`, `lib/models/sort_record.dart` |
| Home | `lib/screens/home.dart` |
| Sort and result screens | `lib/screens/sort_clothes.dart`, `lib/screens/sort_result.dart` |
| Clear-out bag | `lib/screens/clear_out_bag.dart` |
| QR check-in and codes | `lib/screens/qr_check_in.dart` |
| Points & rewards | `lib/screens/rewards_screen.dart` |
| Reject form | `lib/widgets/reject_reason_sheet.dart` |
| My clothes, Community | `lib/screens/my_sorts.dart`, `lib/screens/community.dart` |
| Sample data | `lib/data/` |
| Tests | `test/` |
