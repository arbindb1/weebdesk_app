---
name: aniarcade-flutter-ui
description: Use when building or restyling any Flutter screen or widget in this app - "Playful Manga-Arcade" look (warm rice-paper cream, 2px indigo-ink sticker outlines, crisp 3px offset shadows, pastel candy fills, ticket tiles, 3D-lip buttons), Fredoka + DM Sans type, custom pressables, and small-screen layout rules.
---

# AniArcade Flutter UI — Playful Manga-Arcade

Look: a sticker sheet / manga panel on warm rice paper. Cream page, cream
ticket-shaped tiles with thin indigo-ink outlines and crisp offset shadows,
soft pastel candy fills, rounded friendly type. Light only, no theme toggle.
Lighthearted and bright — never heavy, never corporate.

## Color tokens
Defined in `lib/app/theme/arcade_theme.dart` (`context.arcade`). No hex literals in widgets.

| Token | Hex | Name / use |
|---|---|---|
| `canvas` | `#FFF6E8` | rice paper — screen background |
| `surface` | `#FFFDF8` | cream — tiles, sheets, list cards |
| `ink` | `#231B3A` | indigo ink — text, outlines, shadows, button lips |
| `inkMuted` | `#675F80` | secondary text, inactive nav |
| `divider` | `#E9DDCB` | dotted rules, separators, disabled fills |
| `dailyDrop` | `#FFD25C` | lemon sherbet |
| `malClash` | `#74CBFF` | soda blue |
| `arena` | `#FF9E66` | tangerine |
| `redFlag` | `#FF7FA0` | strawberry milk |
| `tierList` | `#B09BFF` | ube |
| `blindRank` | `#86DDA8` | matcha |
| `chronoDrop` | `#FFB0D6` | sakura |
| `posterSnipe` | `#CDEA72` | yuzu |
| `aniGrid` | `#8DB8FF` | ramune |
| `characterWordle` | `#FFBC94` | peach |
| `connections` | `#FFB648` | mikan |
| `emojiPlot` | `#6FE3D2` | mint soda |

- Accents are **fills only** (ticket tiles, button faces, eyebrow pills, icon badges). Text and icons on any fill are `ink`. Never use an accent as text color on canvas — it fails contrast.
- One accent per screen from its `ArcadeMode`; the home grid is the exception.
- Never rely on color alone for right/wrong; add an icon or label.

## Type
- Display: **Fredoka** 600 (700 for `displayLarge/Medium`), sentence/title case, line height 1.05. Do not uppercase titles — Fredoka is wide; uppercase is for pills and eyebrows only.
- Body/numbers: **DM Sans** 400/500/700; `.tabular` for scores and timers.
- Bundled assets (`assets/fonts/`). `TextTheme` styles only, via `context.arcadeText`.
- Sizes: display 40/34/30, headline 28/26/21, titleLarge 18, body 15, small 12.

## Shape and depth
- Radius 18. Outline 2px ink (`t.borderWidth`). Shadow `t.hardShadow` (solid ink, 3px down-right, no blur).
- Reserve `t.offset` margin right/bottom so the shadow is not clipped.
- **Tiles are tickets**: `ArcadeTicketBorder` bites a half-moon notch out of each side when the tile is ≥72px tall; shorter tiles read as rounded badges.
- **Buttons have a 3D lip**: face sits `t.lipDepth` above a solid ink base and sinks onto it on press.
- Pills (`t.pillRadius`) for chips, eyebrows, nav items.
- Section headings: `ArcadeSectionTitle` (label + dotted perforation rule). Use `ArcadeDottedRule` for any separator line.
- Lists: one cream ticket with dotted/divider separators; leading icon in a small accent badge with an ink outline.
- 4pt grid, 16 gutter. Airy whitespace; one hero ticket leads each screen.

## Building blocks (`lib/core/ui/`)
`ArcadeTile` (ticket; cream, or `filled: true` + `accent`), `ArcadeButton` (3D lip, accent or cream face, light haptic on press-down), `ArcadeHeader` (accent pill eyebrow + Fredoka title), `ArcadeScreenHeader`, `ArcadeIconTile`, `ArcadeSectionTitle`, `ArcadeChipLabel` (ink pill, cream uppercase text), `ArcadeDottedRule`, `ArcadeTicketBorder`, `ArcadeNavBar` (floating cream pill, accent pill on active item), `ArcadeErrorCard` / `ArcadeErrorView` (every load/network error — never bare text + button), `ArcadeFooterMark`.

## Banned
- `Card`, `AppBar`, `SliverAppBar`, `ElevatedButton`, `FilledButton`, `OutlinedButton`, `BottomNavigationBar`.
- Blurred/elevation shadows, outlines thicker than 2px, gradients as decoration, default ripple/splash.
- Pure black (`#000`) or pure white surfaces — use `ink` and `surface`.
- Dark scrims over art: use a cream panel or cream fade with ink text.

## Pressables
Every tappable goes through `ArcadePressable`:
- Scale 0.96 on down (80ms), back on up (140ms, `Curves.easeOutBack`). Widgets that animate their own press (3D lip) pass `scaleOnPress: false` + `onPressedChanged`.
- `HapticFeedback.selectionClick()` on tap; `lightImpact()` on button press-down; `mediumImpact()` correct, `heavyImpact()` wrong.
- Min hit area 48x48; `Semantics(button: true, label: ...)`; keyboard activation.
- Disabled: 40% opacity (buttons: flat grey, already sunk), no scale, no haptic. Respect `MediaQuery.disableAnimationsOf`.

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
