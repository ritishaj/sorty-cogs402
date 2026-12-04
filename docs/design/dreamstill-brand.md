# DreamStill brand in Sorty: palette, language, and the new Figma wireframes

Sources, read 2026-12-03:

- dreamstill.ca: `/`, `/about`, `/sorty`, and the stylesheet `assets/css/styles.css`
- Figma "Sorty app screens", frame `5-233`, "Sorty wireframes (based on interview codes, RQ2 prototype feedback)". An overview image is in [figma/wireframes-overview.png](wireframes/wireframes-overview.png).

---

## 1. Colour palette

The site defines its whole palette as CSS variables in `:root`. The app now uses those exact values. They live in [lib/theme/figma.dart](../../lib/theme/figma.dart), and [lib/theme/app_colors.dart](../../lib/theme/app_colors.dart) points its older names at the same values.

| Site variable | Hex | Site use (count of `var()` uses) | App token | App use |
|---|---|---|---|---|
| `--ink` | `#17342A` | All text (60) | `Figma.ink` | Headings and body text, dark buttons, snackbars |
| `--forest` | `#064D3B` | Buttons, dark sections (17) | `Figma.forest` | Primary colour: buttons, links, selected chips, nav. Replaces purple `#5D55D6`. |
| `--cream` | `#FFF9ED` | Page background (15) | `Figma.page` | Scaffold background behind white cards |
| `--paper` | `#F7F1E3` | Panels (6) | `Figma.paper` | Warm tiles on the page |
| `--lime` | `#D7EF70` | Eyebrows and highlights (12) | `Figma.lime` (+ `limeSoft` `#EDF8BF`) | Highlight badges, secondary button, selected tiles. Replaces lilac. |
| `--leaf` | `#739A33` | Accents | `Figma.leaf` | Borders, outlines, progress. Not used for text (3.3:1). |
| `--coral` | `#FF664F` | Call-to-action accents (14) | `Figma.coral` / `coralText` `#B23A26` | Accent, the Repair outcome, and the old "DreamStill orange" `#D4762C` |
| `--mint` | `#BFE7D4` | Cards | `Figma.mint` `#E2F4EC` | Pale tiles |
| `--sky` | `#A8D8E8` | Cards and gradient | `Figma.sky` `#D8EDF5` / `skyText` `#236C85` | Pale tiles, the Donate outcome |
| `--pink` | `#F7B6CF` | Cards and gradient | `Figma.pink` / `pinkSoft` / `pinkText` | Selected chips, pale tiles, the liked heart |
| `--gold` | `#F3CF4F` | Accents | `Figma.gold` / `goldSoft` / `goldText` `#7A6108` | Reminders and stars, the Recycle outcome. Replaces orange and peach. |
| `--lavender` | `#D9C8FF` | One accent | `lavenderSoft` / `lavenderText` `#6B4FBF` | The Keep outcome only |

### Rules

- **The pastels are backgrounds only.** The site's mint, sky, pink, gold and lime are too light for text. Each one has a darker `…Text` shade that reaches at least 4.5:1 on white, on the cream page, and on its own pale tile.
- **Text on lime is ink or forest, never white.** White on lime is about 1.2:1.
- **Decision colours** come from `Figma.decision()`:

  | Outcome | Colour | Token |
  |---|---|---|
  | Resell | Leaf green | `leafText` |
  | Donate | Sky blue | `skyText` |
  | Recycle | Gold | `goldText` |
  | Repair | Coral | `coralText` |
  | Keep | Lavender | `lavenderText` |

  White text on every one of these is above 5:1, so the result card still reads.
- **Leave these as they are:** the reseller brand colours (eBay, Poshmark and so on), the avatar skin and hair tones, and the error red `#B3261E`.
- [test/contrast_test.dart](../../test/contrast_test.dart) checks every text and background pair. Run it after any colour change.

### Not changed yet

- **Font.** The site uses **Inter** at heavy weights (800–950, tight letter-spacing) on headings. The app keeps Alegreya / Alegreya Sans, as in the earlier Figma. Moving to Inter is a separate decision: it changes the feel more than colour does, and the bundled fonts in `assets/` would need updating.
- **Site details.** The site has a faint 26px grid behind the page and pink and sky radial glows in the top corners. Both would suit the welcome screen, but they haven't been added.
- **Corner radius.** The site uses 34, 22 and 14px. The app uses 20 and 14px, which is close enough.

---

## 1b. Cards and UI elements

**Updated 4 December 2026: no outlines.** On 3 December the app copied the site's "sticker" look: everything outlined in dark ink, with a hard offset shadow. On 4 December that was replaced, at your request, by **spacing, a light blurred shadow and subtle background fills**. The site's colours, pill shapes, coral-dot eyebrows and lime highlights stay.

| Element | Now | Token / widget |
|---|---|---|
| Cards that stand on the page (white or pastel) | Rounded fill, **no outline**, light two-layer shadow (ink at 8% blurred 18px down 6px, plus ink at 4% blurred 3px) | `Figma.surface(color)` (replaces `Figma.sticker`); `softCardDecoration()`, `SoftCard`; `Figma.lift` / `softShadow` |
| Small tiles inside a card | Flat tinted fill, no outline, no shadow | `Figma.card(color)` |
| Tappable cards (settings and profile rows) | Sink 1px and the shadow shrinks while pressed; still under reduced motion | `PressableCard`, `LinkCard`; `Figma.liftSmall` |
| Buttons | Pills with no outline. Primary forest, secondary lime | `Figma.pill`, `primaryButton()`, `Figma.secondaryButton` |
| Outlined buttons | White with a thin quiet edge, or a light shadow | `Figma.fieldSide` |
| Chips | Unselected: white with a thin quiet edge. Selected: lime fill, **no edge** | `Figma.chipSide(selected)`, theme `chipTheme` |
| Text fields | White, thin quiet edge, 16px corners; forest 2.5px when focused | `softInput()`, theme `inputDecorationTheme`, `Figma.fieldSide` |
| Bottom bar | White, with a soft shadow above it instead of an ink top line. Active tab: lime pill, no outline | `main_navigation.dart` |
| Result option tiles | Unselected: white card with a light shadow. Selected: flat lime fill and a filled radio. The size never changes | `sort_result.dart` |
| Status pill, tags | Fill only | `StatusPill`, `TagChip` |
| Home hero | Forest gradient, pink corner circle, soft shadow, no outline | `_SortHero` |
| Info boxes (spot address, info pills, chat rows, message bubbles, badges, closet option tiles, photo slots) | Subtle fill (`Figma.field`) or a small shadow instead of an outline | various |

**Why controls keep an edge.** WCAG 1.4.11 asks for a 3:1 boundary on controls such as fields and unselected chips. A white field on the cream page is only about 1.05:1, so they keep a 1px edge in `Figma.edge` (`#7F8D85`): at least 3:1 on white, the page, paper, pale lime and mint. [test/contrast_test.dart](../../test/contrast_test.dart) checks this. Cards aren't controls, so they need no edge.

**Spacing.** With no outlines, gaps do the separating: stacked link rows (Settings, Profile) went from 10 to 12px, the Rewards badge grid from 10 to 12px; cards keep 14–16px between them and 14–16px inside.

**Kept on purpose:** the ring around profile photos and avatars, the white ring on unread badges, the hairline under the section tabs, and the error red on invalid fields.

Not changed:

- **Older screens** that aren't in the main tabs (`challenges`, `avatar_setup`, `contact_page`, `chatbot`, `profile.dart`, `online_resellers`, `my_bundles`, `events_list`) still have their own borders and blurred shadows. Update them if they come back into use.
- **Uppercase button text.** The site's buttons are uppercase. The app's button labels stay in sentence case, which reads better at phone sizes.

---

## 2. Language

### Tone

The site is warm and human, framed around joy and care, and backed by plain numbers. Sentences are short.

> "sustainability is not just a technical goal — it's a cultural and emotional journey."

The research finding the site leads with is: **"confusion, not apathy, drives most textile disposal."** Copy should make the right choice obvious, not lecture.

### Phrases to reuse

| Phrase | Where it's used now / could go |
|---|---|
| **"Every garment deserves a next best life."** | *Applied* to the start screen headline. It is also the Figma home screen headline. |
| **"Sort better, waste less."** | *Applied* to the start screen footer line |
| "next best life" (instead of "second life") | *Applied* to the home hero chip, the community intro and the share text |
| "Sorty makes the responsible choice the easy choice." | Our Story, store listing |
| "in seconds, in plain English" | Sort screen subtitle, onboarding |
| "plain-English reasons… auditable, never a black box" | The result screen's "Why" section, and the decision framework link |
| "Ready to give your closet a next life?" | An empty state in My clothes |
| "Find local circular options near you" | The map header |
| Three pillars: "We build tech · We build community · We educate" | Our Story |

### Vocabulary

- Say **garment** or **clothes**, **closet**, **pathway**, **drop-off**, **diverted from landfill**, **CO₂e avoided**, **circular**.
- Outcomes are always given in this order: **resell, donate, repair, recycle**. The site leads with Repair before Recycle; the app's chips use Resell, Donate, Recycle, Repair, Keep. Consider matching the site.
- Events: **swaps, repair nights, styling sessions, mending**.

### Numbers on the site, to check before reuse

The site's figures don't agree across pages:

| Page | Figures |
|---|---|
| Homepage | 4,000+ garments diverted, 50+ events, 2,000+ people |
| `/sorty` | 2,500+ lbs diverted through 40+ events |
| `/about` | 500+ new community participants (summer 2025) |

The Canadian figures are sourced on the site to ECCC 2016 and Textile Exchange 2021: 1.3M tonnes of textiles bought a year, 1.1M tonnes disposed, and only 18% reused or recycled. Confirm with DreamStill before putting any of these in the app.

---

## 3. The Figma wireframes

The full write-up is in **[figma-wireframe-features.md](figma-wireframe-features.md)**. It was decoded from `docs/design/wireframes/Sorty app screens.fig` and covers all 15 screens, every "why it looks like this" interview note, and a comparison with the current app for each screen. It replaces the earlier notes here, which were guessed from Figma's small public thumbnail.

In short:

- **The wireframes use the same palette** as this document (ink `#1E3A2E`, lime `#DDEE7A`, cream `#FDF8EC`, sky `#ADD8E6`), set in **Inter** and flat, with no shadows.
- **The biggest new features:**
  - notification settings
  - a 3-step onboarding
  - tokens for Up for Grabs
  - pickup time slots
  - friends (friends-only items, opt-in leaderboard)
  - an Apple Wallet points card
  - a smarter drop-off plan (trip time, split over days, change a stop)
  - naming and editing items
- **Decisions needed where the wireframes differ from the app:**
  - points for sorting (+10, against 0 now)
  - claim window (48 hours, against 7 days)
  - per-clear-out goal, against weekly or seasonal
  - an Impact tab in place of My clothes
  - Community tabs
  - Accept / Reject wording
