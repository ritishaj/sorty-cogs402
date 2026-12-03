# PICOGS402_NEW compared with main

Compared on 2026-12-01: `main` at `4241c4e` with `PICOGS402_NEW` at `71f108a`. The working tree is clean.

## How the two branches relate

- `main` is an **ancestor** of this branch. This branch is **12 commits ahead and 0 behind**, so merging it into `main` would be a fast-forward with no conflicts.
- 86 files changed: about 9,900 lines added and 6,200 removed.
- Both branches use **Firebase** (Auth, Firestore, Storage). This branch did not adopt the REST API from `develop`.
- New packages: `share_plus` and `mobile_scanner` (for QR check-in).

| Commit | What it did |
|---|---|
| dfe6e68, d309749 | Rebuilt the app from the Figma designs |
| 1251b6a, baa69ae, 33cb33e | Research plan, clear-out journey, points and rewards |
| afbf1ec | Study build: claims tab, direct offers, delete, QR-only points, locked-down rules |
| f5c8bf0 | Front and back photos, session log, `.env` support |
| eb1297d | Goal can be picked after “Not now”, and web caching was turned off |
| 2cc013b, 1a86006 | Docs cleanup and `.gitignore` |
| 35134eb | Small changes to functionality and wording |
| 71f108a | Modern UI style from `develop`: cards, animations, Tips and Events |

## Look and feel

| | main | This branch |
|---|---|---|
| Fonts | Poppins | Alegreya and Alegreya Sans (`Figma` theme) |
| Colours | DreamStill orange, pastel cards, gradient hero | Lavender and ink from the Figma file, with a colour for each decision |
| Cards | Pastel tinted tiles | White cards with an outline and soft shadow, plus tinted icon badges (`soft_ui.dart`) |
| Motion | Hardly any | Gentle reveal on screens, star rating fills in. Both turn off when the phone asks for reduced motion |
| Accessibility | Not tested | Semantics labels, 48 px tap targets, works at 320 px wide, contrast tested |

## Navigation

| | main | This branch |
|---|---|---|
| Tabs | Home · Community · **Sort** (raised centre button) · **Ask** (chatbot) · Profile | Home · Sort · **My clothes** · Community · Profile |
| Tab state | Screens rebuilt on switch | `IndexedStack`, so each tab keeps its place |

The chatbot tab is gone. `chatbot.dart` and several other old screens are still in the code, but nothing opens them: `challenges`, `events_list`, `my_bundles`, `online_resellers`, `price_estimation`, `sort_history`, `ml_connect`, `contact_page` and `profile`.

## Screen by screen

### Sort
- **main:** one photo or a 30-second video. You tap the photo to mark damage, and an optional brand field sits below. A fake 1.5-second “Analyzing…” spinner runs, then the result appears **on the same screen**. The decision comes only from the **number of damage types marked**: none or 1 = Donate, 2 = Repair, 3 or more = Recycle. With no marks it still adds “Minor wear detected”. **Resell can never come up**, because the score never reaches 4. The price shown is a fixed band, $15–$40. Buttons: Accept / Not Right, Sell Online, Find Nearby Locations, Add to My Bundles.
- **This branch:** three square photo slots, **Front (required), Back (required) and Brand tag (optional)**. Below them are cards for damage (required, with a “No damage” option), brand, item type and material, each saying whether it changes the advice. “Scan now” opens a **separate result screen**. The decision comes from a rules-based tree (`decision_service.dart`) that uses damage, brand and condition. Resale value is a range based on price.

### Result
- **main:** “Your Result” / “We recommend you”, an estimated value, Accept / Not Right with a feedback form, and links to the map, resale platforms and bundles.
- **This branch:**
  - A coloured “Sorty recommends” card with stars, “score out of 4” and an estimated resale value.
  - A “Why this decision” card with bullet reasons, a list of what you told us, and a note about what the photo was used for.
  - **Five options:** Resell, Donate, Recycle, Repair and Keep & wear it.
  - Accept or Reject, with a reason sheet when you reject.
  - Choose a drop-off hub or leave it at a hub (Up for grabs), add to the clear-out bag, and a map link.

### Home
- **main:** a “Ready to sort your clothes?” gradient hero with Start Sorting, Quick Actions (Explore Map, My Impact, Events, History), Sustainability Tips, a Sorty Community card and a “Did you know?” fact.
- **This branch:** a greeting and sort prompt, shortcuts (Map, My clothes, My bag, Rewards), a tappable care-tip banner, the three most recent items with “See all”, and a weekly clear-out goal card.

### My clothes (new tab)
Every sorted item with its status, a detail page, delete, and marking an item done. Replaces main's unreachable `sort_history` and `my_bundles`.

### Clear-out bag, QR check-in and Rewards (new)
- **Clear-out bag:** groups accepted items by drop-off spot, with a trip plan (`trip_service.dart`).
- **QR check-in:** scan the code at a drop-off spot (`mobile_scanner`).
- **Rewards:** points come **only** from QR check-ins and weekly goals reached with them. Also badges, weekly goals and demo coupons (labelled as not redeemable).

### Community
- **main:** a hardcoded page with a fake “2.4k Members” badge, made-up events (Clothing Swap Party at Riverside Park and others), Local Initiatives and Community Tips. None of it is stored data.
- **This branch:** tabs for **Items · Tips · Events**.
  - **Items:** real listed items, *Up for grabs*, which one other person can claim. Wishlists and offers.
  - **Tips and Events:** participants post them to Firestore. A new post stays **pending** until someone approves it in the Firebase console. Events have “Add to calendar”.

### Map
- **main:** decision-filtered drop-off points.
- **This branch:** demo locations with filters, plus the trip from the bag drawn as **straight lines** between stops. Road routes were not built.

### Profile and settings
- **main:** “Guest User” fallback, impact numbers and an **Admin Console** (manage events, challenges, facts).
- **This branch:** the Admin Console is **removed**. Profile and stats now use real sort data (`impact_service.dart`). Settings still links to Your impact, Our Story, Get Help and Terms & Policies.

### Sign-in
Mostly the same flow. This branch adds show password and DreamStill branding on the start screen.

## Data and security

| | main | This branch |
|---|---|---|
| Firestore rules | Any signed-in user can read and write **everything** | Your own data only; listed items readable by all; claims restricted to the claim fields; tips and events must pass review. **Tips/events rules are not deployed yet** |
| Storage rules | Any signed-in user can write anywhere | You can write only to your own `sorts/{uid}/` folder and your own profile image |
| Sort records | Basic | `SortRecord` model: front and back photos, status, claims, completion method, check-in location |
| Study tooling | None | `study/` scripts to create participants, export data and keep a session log |

## Tests

- **main:** only the Flutter template counter test, which fails against the app.
- **This branch:** 160 tests covering sort flow, decisions, impact, rewards, clear-out, community and bag, navigation, layout, accessibility and contrast. All of them pass.

## Things on main this branch dropped

| Dropped | Notes |
|---|---|
| “Ask” chatbot tab | Keyword-matched canned replies, not AI. Code is still in the repo but unused |
| Video capture | Front and back photos replaced it |
| Tapping the photo to mark damage | Replaced by the damage checklist |
| Admin Console | Tips and events are approved in the Firebase console instead |
| Raised centre Sort button | Listed as F1 in `ui-flow-comparison.md` if you want it back |
| Sell Online / resale platform list | Not linked from the result screen |
| Guest mode label | Profile assumes a signed-in participant |

## Before merging into main

1. Deploy `firestore.rules`. Without it, Tips and Events won't load, and main's open rules may have expired.
2. Choose who approves tips and events.
3. Decide whether to delete the unused old screens listed under Navigation.
4. `android/app/` and `docs/` are gitignored, so this file and the other docs won't be committed.
