---
name: aniarcade-flutter-ui
description: Use when building or restyling any Flutter screen or widget in this app - light, playful neo-brutalist theme (cream canvas, chunky ink outlines, hard offset shadows, bright fills), typography, custom pressable tiles, and small-screen layout rules.
---

# AniArcade Flutter UI

Look: light-hearted neo-brutalist quiz app. Cream page, white cards with thick
black outlines and solid black offset shadows, bright candy fills, bold
uppercase headings. Light only, no theme toggle.

## Color tokens
Defined in `lib/app/theme/arcade_theme.dart` (`context.arcade`). No hex literals in widgets.

| Token | Hex | Use |
|---|---|---|
| `canvas` | `#FBF8EF` | screen background |
| `surface` | `#FFFFFF` | tiles, sheets, list cards |
| `ink` | `#141414` | all text, outlines, hard shadows |
| `inkMuted` | `#5E5E66` | secondary text, eyebrows, inactive nav |
| `divider` | `#D5D8DD` | section rules, list separators |
| `dailyDrop` | `#FFD93D` | sunny yellow (also active-nav pill) |
| `malClash` | `#5BC8F7` | sky blue |
| `arena` | `#FF8442` | orange |
| `redFlag` | `#FF6B7A` | coral |
| `tierList` | `#B69CFF` | lavender |

- Accents are **fills only** (hero cards, primary buttons, icon squares, pills). Text and icons on any fill are `ink`. Never use an accent as text color on canvas — it fails contrast.
- One accent per screen from its `ArcadeMode`; the home grid is the exception.
- Never rely on color alone for right/wrong; add an icon or label.

## Type
- Display: Barlow Condensed 800, uppercase, line height 0.95.
- Body/numbers: Space Grotesk 400/500/700; tabular figures for scores and timers.
- Bundled font assets only. `TextTheme` styles only.

## Shape and depth
- Radius 16. Outline `t.outline` (3px ink). Shadow `t.hardShadow` (solid ink, 6px down-right, no blur).
- Reserve `t.offset` margin right/bottom so the shadow is not clipped.
- Section headings: `ArcadeSectionTitle` ("QUICK PLAY" + thin divider rule).
- Tags: `ArcadeChipLabel` (ink block, white uppercase text).
- Lists: one white outlined card with `divider` separators between rows; leading icon in a small rounded accent square with an ink outline.
- 4pt grid, 16 gutter. Generous whitespace; let one hero card lead each screen.

## Building blocks (`lib/core/ui/`)
`ArcadeTile` (white, or `filled: true` + `accent`), `ArcadeButton` (accent fill, ink text, hard shadow), `ArcadeHeader`, `ArcadeScreenHeader`, `ArcadeIconTile`, `ArcadeSectionTitle`, `ArcadeChipLabel`, `ArcadeNavBar` (ink top rule, yellow pill on active item, uppercase labels), `ArcadeErrorCard` / `ArcadeErrorView` (every load/network error — never bare text + button), `ArcadeFooterMark`.

## Banned
- `Card`, `AppBar`, `SliverAppBar`, `ElevatedButton`, `FilledButton`, `OutlinedButton`, `BottomNavigationBar`.
- Blurred/elevation shadows, gradients as decoration, default ripple/splash.
- Dark scrims over art: use a white panel or white fade with ink text.

## Pressables
Every tappable goes through `ArcadePressable`:
- Scale 0.96 on down (80ms), back on up (140ms, `Curves.easeOutBack`).
- `HapticFeedback.selectionClick()` on tap; `mediumImpact()` correct, `heavyImpact()` wrong.
- Min hit area 48x48; `Semantics(button: true, label: ...)`; keyboard activation.
- Disabled: 40% opacity, no scale, no haptic. Respect `MediaQuery.disableAnimationsOf`.

## Responsive
- `SafeArea` on every body. Design 390x844; no overflow at 360x640 or 320x568; survive text scale 1.3.
- `LayoutBuilder`/`Flexible`/`AspectRatio`; no fixed screen heights. Scroll when short.
- `FittedBox` or `maxLines` + ellipsis for long titles.

## Done check
- Widget test each new screen at 390x844 and 320x568 with no overflow.
- `flutter analyze` clean.

## Game feel (`lib/core/fx/`)
- Every right/wrong/big moment goes through `ArcadeFx`, never raw `HapticFeedback`:
  `ArcadeFx.hit(context, label: '+1')` (yellow flash), `.miss(...)` (shake + red flash),
  `.celebrate(...)` (confetti). Labels are short and playful ("Nope!", "Nailed it!").
- Across an `await` that may replace the view, resolve first: `final fx = ArcadeFx.of(context);`.
- `ArcadeFxScope` wraps the shell body in `app_router.dart`; without it only haptics fire.
- Streak counters show `ComboFlame` (appears at 2, heats up at 5 and 10).
