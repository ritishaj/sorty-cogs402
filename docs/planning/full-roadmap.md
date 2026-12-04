# Sorty: full technical roadmap (wishlist matching + COGS 402 findings)

> This is the detailed developer version. For a plain-language summary of what was built for the study and how it links to the research, see [research-feature-plan.md](../research/research-feature-plan.md).

> **Current scope (Oct 29, 2026): user-testing demo.** We're building a walkthrough prototype that matches the Figma frames in `docs/design/figma/`, with basic backend features only. The full roadmap below is kept as the design proposal for DreamStill.
>
> **In the demo:**
> - Figma restyle with 4 tabs: Home, Sort, Community, Profile.
> - Real decision tree with a rules-based price range (brand × condition).
> - Sort inputs: item type, materials (%), brand and damage chips.
> - Each sort is saved with `recommendedDecision`, `status`, `rejectReason` and `wishlistChoice`.
> - Reject-reason chips.
> - Pinned Vancouver map.
> - Share to socials (tag @dreamstill).
> - Profile type (individual or organization).
> - Mock wishlist matching ("Wanted by N nearby") and a community board, using hardcoded data. **Only organizations have wishlists** (decided Oct 29, 2026); an organization's own wishlist is saved to its profile. Individuals sort, offer and claim items, but don't post wishlists.
>
> **Not in the demo:** security rules, notifications, A/B variants, route planning, drop-off check-in, real matching and claims, moderation.

## Context
You shared two documents: the Wishlist & Community Matching proposal and your COGS 402 notes and literature review. You asked how the proposed features fit the current Flutter repo, for a phased development plan showing where each change goes, a difficulty score per feature, and what each one changes for the user and how it ties to your research.

Everything below comes from reading the code. The app hasn't been built or run here yet (the last build attempt stopped on the full disk), so these are static-reading findings. Effort numbers are my estimates for one developer who knows Flutter and Firebase. Treat them as ±50%.

## 1. Repo reality check (read this before planning the study)
Several things your lit review credits Sorty with (§7.3: rewards, self-monitoring, community) appear to come from DreamStill's web demo. In this Flutter repo they are placeholders.

| Area | What the code actually does | File |
|---|---|---|
| Sort tab analysis | Fake. `_runAnalysis()` waits 1.5 s, then scores only by how many damage markers you placed. The score is never 4, so **Resell is unreachable**. With no markers you always get "Donate". | `lib/screens/sort_clothes.dart:69-111` |
| Real decision tree | Exists, but it is **dead code**. `ResultScreen` is never navigated to. Its `getEstimatedPrice()` returns 0, so Resell is unreachable there too. | `lib/screens/result_screen.dart:25-329` |
| Survey data | Every field is saved as `'Not provided'` | `sort_clothes.dart:181` |
| Reject | Live flow saves `decision: 'Rejected'` and **overwrites what the app recommended**. No reason is captured. The reason dialog only exists in the dead ResultScreen. | `sort_clothes.dart:184`, `result_screen.dart:709-827` |
| Points, streak, challenges | Hardcoded (`_totalPoints = 1350`). Tapping the streak badge increments it. | `lib/screens/challenges.dart:15-56,171-175` |
| Community, home stats | Static lists, including fake events, tips, "2.4k members" and "1,247 sorted" | `community.dart:14-108`, `home.dart:308-312` |
| Admin console | Writes `admin_events/challenges/facts/metrics`, but **no user screen reads them** | `lib/screens/admin_console.dart` |
| Drop-off | 17 hardcoded Vancouver places with no coordinates. "Directions" opens a Google search. Nothing records whether an item actually left the house. | `lib/screens/map.dart:23-49`, `my_bundles.dart` |
| Onboarding questions | Ice-cream flavour and favourite thrift store | `lib/screens/profile_setup.dart:128-129` |
| Notifications, QR, analytics, A/B tests | None in `pubspec.yaml` | — |
| Security rules | Any signed-in user can read and write every document, including other users' emails and photos | `firestore.rules`, `storage.rules` |
| Minor bug | A no-damage item scores 5, but My Bundles has no label for 5 and shows "Pending Assessment" | `my_bundles.dart:443-456` |

**Why this matters for the study:** participants using the Sort tab today never see Resell or a price. That makes the "money-motivated vs environmentally motivated user" question untestable. Rejected items also lose the recommendation, so you can't analyse which recommendations people reject.

Reusable pieces already in place:
- The decision-tree logic in `result_screen.dart` (to be extracted)
- `SortService.updateSortData()` / `addRejectionFeedback()` (`lib/services/sort_service.dart:88,422`)
- `geolocator`, `geocoding` and `permission_handler` are already dependencies
- The admin console's CRUD pattern (can host hubs and moderation)
- Firebase emulator support (`main.dart` `USE_FIREBASE_EMULATORS`, `firebase.json`)

## 2. Difficulty scoring
**Difficulty scale:**
- 1 = under 1 day, UI or field only
- 2 = 1–3 days, one screen plus simple Firestore
- 3 = 3–7 days, several screens, schema and rules
- 4 = 1–2 weeks, new infrastructure, native permissions or a backend
- 5 = multi-week, or depends on real-world operations, partners or moderation

**Research impact** (1–5) is how directly the feature tests or addresses a barrier named in your notes.

| ID | Feature | Diff. | Effort | Impact | Depends on |
|---|---|---|---|---|---|
| F1 | Move the decision tree into `DecisionService`, use it in the Sort tab, unit-test it | 3 | 3–4 d | 5 | — |
| F2 | Price estimate: rules-based range now (brand × condition), API later (D3, key moved off-device) | 2 | 1–2 d | 4 | F1 |
| F3 | Sort lifecycle fields: `recommendedDecision`, `status`, timestamps | 1 | 0.5–1 d | 5 | — |
| F4 | Experiment variant per user, plus minimal timing log. Full tap analytics is D3. | 2 | 1–2 d | 4 | F3 |
| F5 | Firestore/Storage rules hardening, plus emulator rules tests | 3 | 2–3 d | enabler | — |
| F6 | Show admin events/challenges/facts to users; replace fake stats with real counts | 2 | 2 d | 3 | F5 |
| F7 | Points and streak computed from real sort data | 2 | 1–2 d | 3 | F3 |
| R1 | Reject-reason chips plus optional text (professor's action item #1) | 1 | 0.5 d | 5 | F3 |
| R2 | Local notifications: drop-off-plan reminder and seasonal (spring clean / move-out) | 3 | 3–4 d | 4 | R3 |
| R2b | Location-triggered "at home" reminders | 5 | — | 2 | defer; propose conceptually |
| R3 | Goal plus action plan on Accept ("I'll drop off Saturday") | 2 | 2 d | 5 | F3 |
| R4 | Drop-off route suggestion (your Design 2) vs plain map (Design 1) | 3 | 4–6 d | 4 | F3, location coordinates |
| R5 | Confirm drop-off by self-report plus geofence check | 2 | 1–2 d | 5 | F3, R4 data |
| R5b | QR check-in at partner location for points | 4 | 4–6 d + partners | 4 | R5, partners print codes |
| R6 | Reward variants: feedback-only vs feedback + points | 2 | 1–2 d | 4 | F4, F7 |
| R7 | Motivation screener replacing the fun questions | 1 | 0.5–1 d | 4 | — |
| R8 | Motivation-tailored result (value first vs kg/CO₂ first) | 2 | 1–2 d | 4 | R7, F2 |
| R9 | Framing: directive ("Donate") vs choice (ranked options) | 2 | 1–2 d | 4 | F1, F4 |
| R10 | Impact feedback: specific (kg, water) vs vague ("saved the planet", today's copy) | 1–2 | 1 d | 4 | F4, cited factors |
| R11 | Visually separate the "best option" from "partner location" | 1 | 0.5 d | 3 | — |
| W1 | Profile types plus structured wishlists (category, size, condition, fibre) | 3 | 4–6 d | 4 | F5 |
| W2 | Match on upload ("Wanted by 2 nearby"): client-side query plus coarse distance | 3 (4 with Cloud Functions) | 3–5 d | 5 | W1, F1, item attributes |
| W3 | Community board: listings plus first-claim-wins transaction | 4 | 7–10 d | 4 | W2, W7 |
| W4 | Handover at partner hub or DreamStill event (claim code) | 3 software / 5 operations | 3–4 d | 4 | W3, hubs |
| W5 | 7-day fallback (lazy expiry plus local reminder back to the map) | 1 | 1 d | 3 | W3, R2 |
| W6 | "Where it went": in-app outcome (D2); push to donor is D4 | 2 | 2 d | 5 | W4 |
| W7 | Safety: report/block, admin moderation tab, approximate location only | 3 | 4–5 d | required | W3 |
| W8 | Swipe-to-swap marketplace | 5 | 3–5 wk | 3 | W3 plus critical mass |

## 3. Phased plan and where each change goes

**Phase 0: Foundation (about 1.5–2 weeks).** F1, F2, F3, F5 (ownership rules).
- New `lib/services/decision_service.dart`: a pure function taking `SortData` and returning decision, score and price, lifted from `result_screen.dart:36-329`. Fix: no-damage items score 4 to match the 4-star UI.
- `sort_clothes.dart`: replace `_runAnalysis` with `DecisionService`. In `_saveDecision`, keep `recommendedDecision` and add `status: suggested|accepted|rejected|planned|dropped_off`.
- Delete `result_screen.dart`, or reduce it to a shared `widgets/result_card.dart`.
- `lib/models/sort_data.dart`: add the new fields.
- `firestore.rules`: owners read and write their own `users` and `sorts`; `admin_*` readable by everyone, writable by admins only.
- Replace `test/widget_test.dart` with `test/decision_service_test.dart` covering every branch.

**Phase 1: Study slice (about 1.5–2 weeks).** R1, R3, R2, R7, R11, F4. This is the minimum needed to test your research questions in the real app.
- New `lib/widgets/reject_reason_sheet.dart`. Example reasons: "worth more / I'd sell it", "too damaged", "sentimental", "nowhere convenient", "don't trust where it goes", "other".
- New `lib/screens/dropoff_plan.dart`, opened on Accept: choose a day, store `plannedDropoffAt`.
- New `lib/services/notification_service.dart`: `flutter_local_notifications` and `timezone`. Add notification permission strings in `Info.plist` and `AndroidManifest`.
- `profile_setup.dart`: replace lines 128-129 with the motivation screener. `AppUser` and `UserService.saveUserProfile` gain `motivation` and `variants`.
- New `lib/services/experiment_service.dart`: assign a variant on first login, stored on the user doc.

**Phase 2: Close the loop and run the A/B variants (about 2–3 weeks).** R4, R5, R6, R8, R9, R10, F6, F7.
- New `locations` Firestore collection with coordinates. Seed it from `map.dart`'s list using `geocoding`, and manage it from a new admin console tab.
- `my_bundles.dart`: "Plan a trip" orders the nearest stops and opens a Google Maps multi-stop URL (`maps/dir/?api=1&waypoints=`, so no Directions API cost).
- New `lib/services/dropoff_service.dart`: confirm drop-off within about 150 m of a location using `geolocator.distanceBetween`.
- `challenges.dart`, `home.dart`, `community.dart`: read real data and admin content. Show or hide points based on the variant.
- Result card: variant-driven ordering and framing (R8–R10).

**Phase 3: Wishlist and community matching (about 6–8 weeks, after the study).** W1–W7.
- New models: `wishlist.dart`, `listing.dart`, `hub.dart`.
- New services: `wishlist_service.dart`, `listing_service.dart`, `match_service.dart`.
- New screens: `wishlist_setup.dart` (one form per profile type), `community_board.dart`, `listing_detail.dart`.
- Admin console tabs to add: Hubs, Listings moderation, Verify organisations.
- `firestore.rules`: public-read listings with no personal data; claims done as a transaction.
- Store a coarse geohash (5 characters, about 5 km) rather than addresses.
- The sort flow gains two optional chips (item type, size), shown only when the user picks "Offer to someone who wants it".

**Phase 4 (optional).** W8, the swap marketplace, as a swipe view over Phase 3 listings. Only worth it once there are enough listings.

**Totals:** Phases 0–2 come to about 5–7 weeks for one developer, and Phase 3 to another 6–8.

**Timeline check:** your COGS timeline puts write-up at weeks 10–13. Only Phase 0 plus the Phase 1 slice could realistically feed in-app testing. Show the wishlist screens to participants as Figma or wizard-of-oz walkthrough screens, which is what your wishlist doc already suggests. The full feature then becomes the design proposal for DreamStill.

## 4. How the app changes, and what your research says it helps

| Journey step | Today | After | Barrier addressed (sources as cited in your notes) |
|---|---|---|---|
| Get a recommendation | Fake analysis; Resell and price never appear | Real decision tree and price range; optionally ranked choices | Psychological capability (COM-B, Michie 2011). Money motive needs a resale value (Joung & Park-Poaps 2011). Choice vs directive hypothesis. |
| Disagree | "Rejected" overwrites the recommendation; no reason | Reason chips; the recommendation is kept | Directly answers RQ1 (which barriers stop follow-through). Ground truth for the ML model. |
| Next step | Static list or "near me" search, then done | Plan a day, get a multi-stop route, get reminded | Convenience is the deciding factor (Laitala 2014; WRAP 2025). Fogg's missing **prompt**. Action planning (Patterson 2022). Implicit, context-based cues (Zhu 2024). |
| Follow-through | Unknown; kg-diverted can't be measured | `planned` → `dropped_off` with a geofence or QR check | Intention–behaviour gap (Zhang 2020: under 10% actually used the platform). Prevents point farming and overcounting. |
| Motivation | Fake points; vague "saved the planet" | Real points or feedback-only by variant; specific impact; message matched to motive | Crowding-out debate (Deci 1999 vs Hsu 2022). Rewards must connect to the goal (Aguiar-Castillo 2019). Specific vs vague feedback hypothesis. |
| Trust | AI recommendation and partner locations mixed together | Clearly labelled; "where it went" outcome | Ethical nudging (Lembcke 2019). WRAP 2025: uncertainty and mistrust about destination, so traceability helps. |
| Community | Static mock content | Admin-driven events, then a wishlist board with hub handover | Social and physical **opportunity** (Michie 2011). Apps plus real-world support (Schoeppe 2016). Businesses and systems, not just consumers (White 2025). Giving a specific home matches the charity motive (Joung & Park-Poaps 2011). |

## 5. Risks to keep in the write-up
- **The wishlist adds effort.** Your research says convenience wins, so drop-at-a-hub must remain the default path. Never block the normal scan → map flow.
- **Cold start.** "Wanted by 2 nearby" needs real wishlists. Seed with DreamStill partners first. The current fake "156 users" stat should go before testing, so participants aren't misled.
- **Sample size.** With n = 10–20 in a think-aloud study, treat variant differences as qualitative or directional, not correlational.
- **App Store rules for user-generated content.** User listings require report, block and moderation (Apple guideline 1.2). That is why W7 is mandatory.
- **Offline dependencies.** QR codes, hubs and partner verification need partner operations. Software alone won't deliver them.
- **Firestore security.** Rules must be tightened (F5) before any public listing exists.

## Open decisions (defaults assumed above)
1. **Study build:** in-app slice (Phases 0–1) vs a Figma walkthrough. The default is the in-app slice plus Figma screens for the wishlist.
2. **Firebase Blaze plan / Cloud Functions:** the default is no Functions. Everything above works client-side at study scale.
3. **Who owns partner and hub relationships, and the App Store release** (your notes leave this to DreamStill).

## Scope of approval
Approving this plan authorises **Phase 0 only**. Each later phase gets its own confirmation.

## Verification
- `flutter analyze`.
- `flutter test`: `decision_service_test.dart` covers every tree branch, including Resell becoming reachable.
- `firebase emulators:start`, then `flutter run --dart-define=USE_FIREBASE_EMULATORS=true --dart-define=EMULATOR_HOST=localhost`.
- Run a sort → accept → plan → confirm flow, and a reject-with-reason flow. Check the `sorts` documents in the Emulator UI on port 4000: `recommendedDecision`, `status`, `rejectReason`.
- Rules tests: one user cannot read another user's `sorts` or `users` document.
- Notifications: schedule a 1-minute test reminder on the iOS Simulator or a real device.
- Local setup note: run `pod install` with `LANG=en_US.UTF-8`; the deployment target is now iOS 15.

## Impact estimates in the demo (added Oct 29, 2026)
Implemented in `lib/services/impact_service.dart`.

**When impact counts:** on the result screen the participant sees all four options, with Sorty's pick marked "Recommended". They can accept it or choose another (saved as `chosenDecision` and `followedRecommendation`). Accepting makes the item a **to-do**. Impact counts only once they confirm the step that finishes their option (status `completed`):
- Donate or Recycle: "I dropped it off"
- Resell: "I sold it"
- Repair: "I repaired it"
- Offered to an organization: "I handed it over"

Completion is self-reported in the demo; the full version would verify it with a geofence or QR check-in. Impact uses the option the participant chose, not the recommendation.

| Figure | How it's calculated | Source |
|---|---|---|
| kg diverted | Average weight for the item type: T-shirt 0.21, sweater 0.575, jacket/coat 0.70, pants/jeans 0.568, dress/skirt 0.755 (mean of dress 1.125 and skirt 0.385), activewear 0.475, accessory 0.121 kg | EU JRC, *Environmental Improvement Potential of Textiles (IMPRO-Textiles)*, Beton et al., 2014, Annex 1 |
| CO₂e saved | kg × 5.25 (Resell, Donate, Repair only) | WRAP, *Valuing Our Clothes: the cost of UK fashion*, 2017, p. 39: donating 4 t saved 21 t CO₂e |
| Water saved | kg × 1,600 L (Resell, Donate, Repair only) | Same WRAP case study: 6,399 m³ water saved per 4 t |

**Limits to report in the write-up:**
- WRAP gives no per-kg saving for recycling, so recycled items count toward weight only.
- Kids' clothing and shoes aren't covered by IMPRO-Textiles; they use Sorty's own 0.5 kg estimate.
- Repair gets the re-use factor, on the assumption that it avoids buying a replacement. This is our assumption, not WRAP's.
- Completion is self-reported (honour system), so the figures are estimates of reported diversion, not verified diversion.
