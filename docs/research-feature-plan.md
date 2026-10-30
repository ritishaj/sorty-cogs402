# Sorty: what I built for my COGS 402 study, and why

*Last updated: Oct 29, 2026*

## The short version

Sorty is an app that helps people decide what to do with clothes they don't want anymore: **resell, donate, recycle or repair**. For COGS 402 I turned it into a **demo prototype** that I can walk participants through. It looks like our Figma designs, and it saves what people choose to Firebase, so I can look at it afterwards.

My research questions:

- **RQ1:** What cognitive and behavioural barriers stop people from following through on sustainable clothing disposal after they've decided what to do with an item?
- **RQ2:** How can behaviour change techniques be built into the Sorty app to reduce those barriers?

The big idea from my lit review is the **intention–behaviour gap**. People often *mean* to donate or resell something, but the bag sits in their closet for months. So the demo doesn't stop at "here's what to do with it". It also tracks whether people actually *did* it, and asks why when they say no.

---

## 1. What the app was like before (the DreamStill website version)

Before my changes, the version of Sorty people could try was the DreamStill web demo at **[dreamstill.ca/demo](https://dreamstill.ca/demo)**. This is what it does:

- **Photo → AI answer.** You upload front and back photos, and optionally a brand and any damage. "Analyze with AI" then gives **one** answer (resell, donate, repair or recycle), with an estimated value and a "Why this decision" note.
- **Accept or correct.** You can tap **Accept**, or pick a different answer under "What should it be?". The point of this step is to **train the AI** ("Your answer helps our AI learn"). It doesn't ask *why* you disagree.
- **Impact stats.** Your profile shows garments sorted, kg diverted and CO₂e saved, labelled "Based on DreamStill" estimates. These go up **as soon as you sort an item**, not when it actually leaves your house.
- **Challenges, points and rewards.** You earn points and claim rewards from local partners (members only). Many of these sections were still "coming soon" when I looked.
- **Community.** Users share clothing-care tips and submit events like clothing swaps and repair cafés, which are reviewed before posting.
- **A chat assistant** ("Ask Sorty"), a list of resale sites, and nearby drop-off spots.
- **Guest mode**, and you can install it on your phone like an app.

*(I checked the impact behaviour myself. The rest comes from the website's wording, so small details might be off.)*

### What was missing for my research

| On the website | Why that's a problem for my study |
|---|---|
| You only see **one** recommended option | I can't tell if people would have chosen differently if they'd seen all the options |
| Disagreeing = correcting the AI, with **no reason asked** | RQ1 is about *why* people don't follow through, and the website never asks |
| The journey **ends at the answer** | Nothing tracks whether the item actually got dropped off, sold or repaired. That's the intention–behaviour gap I'm studying. |
| Impact counts **when you sort**, not when you act | People get credit for *planning* to donate, which hides the gap |
| Impact is labelled "Based on DreamStill", with no published source | It's harder for people to trust the numbers (WRAP 2025: people already don't trust where clothes go) |
| The community is tips and events, but **nobody asks for specific items** | Nothing gives a piece of clothing a specific home |

Also, the Flutter code in this repo (the app version) was even further behind than the website. The scan was fake, Resell could never come up, and saying no erased the recommendation. So I had to fix those things first.

---

## 2. What I built (done)

### The app now has 5 tabs
**Home · Sort · My clothes · Community · Profile.** All of them are restyled to match the Figma.

### Sorting a piece of clothing
1. **Add a photo** of the item. This works on a phone and in a web browser.
2. **Fill in the details:** the item type (T-shirt, jeans, jacket…), the brand, what it's made of (for example 60% cotton), and any damage, with how bad it is.
3. **Tap "Scan now".** The app uses the **real decision tree** to pick the best option, gives the item a condition rating out of 4 stars, and, if it's worth reselling, shows an **estimated resale price range** based on the brand and condition.

### The result screen
- The AI's answer comes first with **one simple price and a reason**, for example **"Resell: ~$25"** and *"Why? No damage. Patagonia usually sells well secondhand."*
- Shows **all four options** (Resell, Donate, Recycle, Repair), with Sorty's pick marked **"Recommended"**, plus a fifth: **"Keep & wear it"**. Keeping it puts nothing in the bag and counts no impact, but it's saved, so I can see how often people choose to keep.
- Each option shows how much impact it would have (kg kept out of landfill, CO₂ and water saved).
- The participant can **accept the recommendation or pick a different option**. The app saves both.
- **"Wanted by N nearby":** if a local organization (like a shelter or a sewing collective) wants this kind of item, it shows up here. The participant can offer the item to them and pick a hub to drop it at.
- A **map** of Vancouver drop-off spots, and a button to **share on socials** (tagging @dreamstill).

### Accept means "I plan to do this", not "I did it"
- **Accepting** puts the item on the participant's **to-do list** (in the My clothes tab).
- The item only counts as **done** when they tap the matching button:
  - Donate or Recycle: "I dropped it off"
  - Resell: "I sold it"
  - Repair: "I repaired it"
  - Offered to an organization: "I handed it over"
- **Impact (kg, CO₂, water) only counts once the item is done.** Before, you got credit just for scanning.

### The clear-out journey (5 features, added Oct 29, 2026)

| # | Feature | What the participant sees | Research behind it |
|---|---|---|---|
| 1 | **Clear-out nudge + goal** | On Home, a seasonal card ("Fall closet switch!" now, "Spring's here!" in spring, "Moving season!" in Aug–Sep). It asks: "Want to clear 5 things this week?" They can pick 3, 5 or 10. If they say yes, a progress bar shows "2 of 5 things cleared". | Clear-outs happen at natural moments, and small goals help (WRAP, 2025; Zhu et al., 2024) |
| 2 | **Scan result** | "Resell: ~$25" with a one-line reason, plus a "Keep & wear it" option | Make the decision easy, and allow for different motives (Fogg, 2009; Joung & Park-Poaps, 2011) |
| 3 | **Clear-out bag** | Every accepted item waits in "the bag". The app groups the items by where they need to go and shows **one trip** on a map, with numbered stops, a line between them and an "Open the trip in Google Maps" button. | Convenience is the biggest barrier (Laitala, 2014) |
| 4 | **Plan your drop-off** | Pick a day and time. "Add a reminder" puts the trip in Google Calendar, and Home shows "Today's your drop-off day!" on that day. If the day passes, Home says "Still in the bag" instead. At each stop they **check in by scanning the QR code** (or typing the code). | The "bag by the door" problem (WRAP, 2025) |
| 5 | **Your impact** | On Home: "3.2 kg kept out of landfill · 5 hangers freed up", plus an upcoming **DreamStill Clothing Swap** card with an "I'm interested" button | Feedback and feeling good; app + real-world support (Jiang & Macintyre, 2025; Schoeppe et al., 2016) |

### Points, badges and coupons

On Home and Profile there's now a **Points & rewards** page.
- **Points come only from finishing things, never from scanning or accepting:**
  - +50 per item checked in with the QR code
  - +20 per item marked done without a code
  - +100 for reaching a weekly clear-out goal
- **Coupons:** points can be swapped for sample **thrift-store coupons**, for example "$5 off at Front & Company" for 150 points. Each one gives a code like `DEMO-7KQ2XM`.
- **Badges:** 9 to earn, for example "First drop-off", "Checked in", "One-trip wonder" (2 stops in a day), "Goal getter", "Fixer" (repair something) and "Wear it longer" (choose Keep).
- **Weekly goals:** every goal they said yes to, with whether they completed it.

**Why it's built this way:** rewards only help when they're tied to the actual goal (Aguiar-Castillo, 2019). So points come from follow-through, not from using the app, and verified check-ins earn more than self-reports. The coupons are for thrift stores, so the reward loops back into buying secondhand. Points can also crowd out people's own motivation (Deci, 1999 vs Hsu, 2022), and that's worth asking participants about.

**Running the QR check-in in a session:** open **Profile → Settings → Check-in QR codes** on a second device (or print them). The participant then scans the code for the stop they're "at".

### Rejecting asks why
If the participant says no, a short form pops up:
- **Why not?** They tap one or more reasons (for example "it's worth more", "too sentimental", "nowhere convenient to take it").
- **What would you do instead?** Resell, donate, recycle, repair, keep it, or throw it out.
- **An optional note.**

The original recommendation is **kept**, so I can see what they rejected.

### My clothes tab
A photo grid of everything the participant has sorted. They can filter it by **To do / Done / Rejected / Up for grabs**. Tapping an item shows its details, and lets them mark it done or list it as "up for grabs".

### Community tab
- **Wanted nearby:** wishlists from local organizations. These are sample organizations, not real ones. **Only organizations can have wishlists**, not regular people. If you sign up as an organization, you can edit your own wishlist.
- **Up for grabs:** clothes that participants have listed, with their real photos. Organizations can claim them, and the first claim wins.

### Profile
Name, photo, **profile type** (individual or a kind of organization), location, an **impact summary** (only finished items count), invite friends, and settings.

### Impact numbers with real sources
I didn't want made-up "you saved the planet!" numbers, so the impact numbers use published data:

| What | How | Source |
|---|---|---|
| kg kept out of landfill | Average weight of that type of clothing (T-shirt 0.21 kg, jeans 0.568 kg, jacket 0.70 kg, etc.) | EU JRC, *IMPRO-Textiles*, Beton et al., 2014, Annex 1 |
| CO₂ saved | 5.25 kg CO₂ per kg of clothing reused | WRAP, *Valuing Our Clothes*, 2017, p. 39 (donating 4 t of clothes saved 21 t CO₂e) |
| Water saved | about 1,600 L per kg reused | Same WRAP report (6,399 m³ of water saved per 4 t) |

Resell, Donate and Repair all count as "reuse". Recycle only counts the weight, because WRAP doesn't give a number for recycling.

---

## 3. How each part links to my research

| What I built | Barrier it targets (RQ1) | Behaviour change idea behind it (RQ2) |
|---|---|---|
| Real recommendation and condition stars | People don't know which option is right for their item (**capability** in COM-B, Michie 2011) | Giving clear information on what to do |
| Resale price range | Money is a big motivator for some people (Joung & Park-Poaps 2011), but they don't know what their item is worth | Showing a concrete reward |
| Showing all 4 options instead of one order | Being told what to do can feel pushy, and people may ignore it | Lets me compare whether people follow the recommendation or pick something else (`followedRecommendation`) |
| "Accept" puts it on a to-do list | Intention–behaviour gap: people mean to act and don't (Zhang 2020) | A small commitment, and a visible list that reminds you (self-monitoring) |
| "I dropped it off" button, and impact only counted after that | The gap again. I can see *how many* accepted items actually get done | Feedback on what you actually did, not on what you said you'd do |
| Reject reasons and "what would you do instead" | **This directly answers RQ1.** It tells me which barriers stop people | Finding the barrier first, so the right technique can be chosen |
| Specific impact numbers with sources | Vague messages ("help the planet") don't motivate. People also don't trust where clothes go (WRAP 2025) | Specific feedback about environmental consequences, from a trustworthy source |
| Drop-off map | Convenience is the biggest deciding factor (Laitala 2014; WRAP 2025) | Makes the next step easier (Fogg: lower the effort) |
| Org wishlists ("Wanted by 2 nearby") and Up for grabs | People want to know their clothes will actually be used | Social **opportunity** (COM-B). Gives the item a specific home, which fits the charity motive |
| Share to socials | People are influenced by what others around them do | Social support and social proof |
| Seasonal nudge + weekly goal | People don't think about clearing out until something prompts them | A **prompt** at the right moment (Fogg) plus **goal setting** and progress feedback |
| "Keep & wear it" option | Some people aren't ready to let go, and forcing a choice can backfire | Respects their choice, and wearing clothes longer is the most sustainable option |
| Clear-out bag + one-trip map | Several drop-off places feel like several errands | Makes the behaviour easier by turning many trips into one |
| Pick a day + reminder | Bags sit by the door for months (the intention–behaviour gap) | **Action planning** (when and where) plus a **reminder** |
| QR check-in | Self-reported "I did it" may not be true | Verifies the behaviour, so impact isn't over-counted |
| Points for follow-through, coupons for thrift stores | Some people need an extra reason to act, but rewards can feel shallow | **Rewards tied to the target behaviour** (Aguiar-Castillo 2019). Verified check-ins earn more. Coupons keep people in secondhand shopping. |
| Badges and completed goals | People lose track of what they've already done | **Self-monitoring** and feedback on progress |
| Hangers freed + swap event | Abstract kg numbers don't feel personal, and people like a real-world community | Feedback people can picture, plus a social, real-world next step |

### What I can look at after each session
Everything is saved in Firebase. Go to **Firebase Console → project `sorty-ec203` → Firestore Database**.

In the **`sorts`** collection, each document is one piece of clothing a participant sorted:

| Field | What it tells me |
|---|---|
| `recommendedDecision` | What Sorty suggested |
| `chosenDecision` | What the participant picked |
| `followedRecommendation` | true or false |
| `status` | suggested → accepted (to-do) → completed, or rejected |
| `acceptedAt`, `completedAt`, `rejectedAt` | When each step happened. The gap between accepting and completing is the follow-through time. |
| `rejectReasons`, `rejectInstead`, `rejectionFeedback` | Why they said no, what they'd do instead, and their note |
| `wishlistChoice`, `offeredTo`, `handoverHub` | Whether they offered the item to an organization, and where they'd drop it |
| `listed`, `claimedBy` | Whether it was put up for grabs, and who claimed it |
| `itemType`, `brand`, `materials`, `conditionScore`, `resaleLow`/`resaleHigh`, `recommendationReason` | Details about the item itself, and the reason Sorty showed |
| `status: kept` | They chose "Keep & wear it" |
| `plannedDropoffAt`, `plannedStop` | The day they picked, and which stop on the trip |
| `completedVia` | `qr` (checked in at the spot) or `self-report` (tapped "done" without a code) |
| `checkInLocation` | Where they checked in |

In the **`users`** collection: `profileType`, `location` and `wishlist` (organizations only). Also:
- `clearOutGoal`: the current weekly goal and whether they said yes or "not now".
- `clearOutGoalHistory`: every answer to the nudge.
- `interestedEvents`: swap events they tapped "I'm interested" on.
- `redemptions`: each coupon they claimed (store, points, code, time).

Points, badges and completed goals aren't stored. The app works them out from the fields above, so they always match what people actually did.

---

## 4. What's fake or simplified in the demo

These things are fine for a walkthrough, but I should mention them in the write-up:

- **Organizations, wishlists and drop-off spots are sample data.** The organizations aren't real partners, and the map pins are approximate.
- **"Done, no code" is honour system.** QR check-ins are *verified*, and self-reports aren't. `completedVia` tells me which is which.
- **QR codes are demo codes.** Partners don't actually have them posted. I show them from a second screen.
- **Reminders go through Google Calendar**, not real phone notifications, because the demo runs in a web browser. Home also shows an in-app reminder on the day.
- **The trip starts from downtown Vancouver**, not the participant's real location. Google Maps does start from their real location when they open the trip there.
- **The swap event is made up.** It's always "next Saturday" at Mount Pleasant Community Centre.
- **Hangers freed** is simply one per finished item (shoes and accessories don't count).
- **Coupons are fake.** The stores aren't partners, and the codes say `DEMO-`. I should tell participants this so nobody tries to use one.
- **Self-reported items still earn points (20)**, so someone could tap "done" to farm points. The QR bonus makes checking in worth more, and `completedVia` shows which was which.
- **The price range is a simple rule** (brand × condition), not real market data.
- **Kids' clothing and shoes** aren't in the weight data, so the app guesses 0.5 kg.
- **Counting repair as reuse** is my own assumption, not WRAP's.
- **It uses the real Firebase database**, so test data and participant data end up in the same place. I need to note which accounts were mine.
- **Security rules are basic.** Fine for a small supervised study, but not for a public release.
- With **10–20 participants**, I should treat results as patterns and quotes (qualitative), not statistics.

---

## 5. Ideas for later (not built)

Ranked roughly from easiest to hardest. The detailed technical version, with difficulty scores, time estimates and phases, is in [full-roadmap.md](full-roadmap.md).

| Idea | Why it'd help | Difficulty |
|---|---|---|
| "What's in the way?" question on to-do items that sit too long | Catches barriers *after* accepting, which is RQ1 again | Easy |
| Replace the fun sign-up questions with "what motivates you?" (money / environment / helping people) | Could show each person the message that fits them | Easy |
| Download participant data as a spreadsheet | Easier analysis than reading Firebase directly | Easy–medium |
| Real phone notifications (instead of the calendar reminder) | Fogg says behaviour needs a **prompt** | Medium |
| Test versions: points vs no points, or specific vs vague impact messages | Tests whether rewards help or "crowd out" real motivation (Deci 1999 vs Hsu 2022) | Medium |
| Start the trip from the participant's real location | More realistic route | Easy–medium |
| Real QR codes posted at partner shops | Makes check-in work outside the study | Hard (needs partner shops) |
| Real wishlist matching with real organizations, plus "where did my item go?" | Trust and traceability | Hard (needs partners and moderation) |
| Swipe-to-swap marketplace | Fun, but only works with lots of users | Very hard |

---

## 6. How to run it

In the terminal, from the project folder:

```bash
flutter pub get
flutter run -d chrome
```

- Press `R` in the terminal to restart the app if something looks broken after a change.
- `flutter test` runs the checks for the decision tree and impact maths. All 25 should pass.
- If the map is blank on web, the Google Maps key needs **Maps JavaScript API** turned on in Google Cloud.

<details>
<summary>Where things live in the code (for whoever picks this up next)</summary>

| Part | File |
|---|---|
| Decision tree and price range | `lib/services/decision_service.dart` |
| Impact maths and sources | `lib/services/impact_service.dart` |
| Saving and reading sorts | `lib/services/sort_service.dart`, `lib/models/sort_record.dart` |
| Sort screen | `lib/screens/sort_clothes.dart` |
| Result screen | `lib/screens/sort_result.dart` |
| Reject form | `lib/widgets/reject_reason_sheet.dart` |
| My clothes tab | `lib/screens/my_sorts.dart` |
| Community tab | `lib/screens/community.dart` |
| Sample organizations and listings | `lib/data/demo_wishlists.dart` |
| Drop-off map | `lib/screens/map.dart`, `lib/data/demo_locations.dart` |
| Colours and fonts from Figma | `lib/theme/figma.dart` |
| Tests | `test/decision_service_test.dart`, `test/impact_service_test.dart` |

</details>
