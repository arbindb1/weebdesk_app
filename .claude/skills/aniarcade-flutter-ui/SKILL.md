---
name: aniarcade-flutter-ui
description: Use when building or restyling any Flutter screen or widget in this app - dark-arcade editorial theme, per-mode accents, typography, custom pressable tiles, and small-screen layout rules.
---

# AniArcade Flutter UI

Look: arcade cabinet meets magazine spread. Dark only, no theme toggle.
## Color tokens
Define in `lib/app/theme/arcade_theme.dart`. No hex literals in widgets.

| Token | Hex | Use |
|---|---|---|
| `ink` | `#0B0B12` | screen background |
| `inkRaised` | `#15151F` | tiles, sheets |
| `paper` | `#F4F1E8` | primary text |
| `paperMuted` | `#A5A2B3` | secondary text |
| `dailyDrop` | `#C6FF3D` | lime |
| `malClash` | `#00E5FF` | cyan |
| `arena` | `#FF8A1F` | orange |
| `redFlag` | `#FF3B5C` | red |
| `tierList` | `#A970FF` | violet |

- One accent per screen, taken from its `ArcadeMode`. Never mix mode accents (the mode picker is the exception).
- Text on an accent fill is `ink`.
- Never rely on color alone for right/wrong; add an icon or label.
## Type
- Display: Barlow Condensed 800, uppercase, line height 0.95.
- Body and numbers: Space Grotesk 400/500/700; tabular figures for scores and timers.
- Bundle font files as assets. No runtime font fetching.
- Scale: 48 hero, 32 title, 20 heading, 15 body, 12 label. Use `TextTheme` styles only.
## Shape and layout
- 4pt spacing grid; 16 screen gutter.
- Corner radius 6. Depth comes from 1.5px borders and flat offset blocks, not blurred shadows.
- Left-align headlines; let one oversized element lead each screen.
## Banned
- `Card`, `AppBar`, `SliverAppBar`, `ElevatedButton`, `FilledButton`, `OutlinedButton`.
- Default ripple/splash as press feedback.
- Use instead: `ArcadeHeader`, `ArcadeTile`, `ArcadeButton` in `lib/core/ui/`.
- Existing screens still use stock widgets: replace them when you touch that screen.
## Pressables
Every tappable tile or button goes through one shared pressable:
- Scale to 0.96 on tap down (80ms), back on up/cancel (140ms, `Curves.easeOutBack`).
- `HapticFeedback.selectionClick()` on tap; `mediumImpact()` on correct, `heavyImpact()` on wrong.
- Minimum hit area 48x48.
- Wrap in `Semantics(button: true, label: ...)`; support keyboard/focus activation.
- Disabled: 40% opacity, no scale, no haptic.
- Respect `MediaQuery.disableAnimationsOf(context)`.
## Responsive
- Every screen body sits in `SafeArea`.
- Design at 390x844. Must not overflow at 360x640 or 320x568.
- Size with `LayoutBuilder`, `Flexible`, `AspectRatio`; no fixed screen-height values.
- Scroll when height is short; keep the primary action reachable.
- `FittedBox` or `maxLines` + ellipsis for long anime titles.
- Must survive text scale 1.3.
## Done check
- Widget test each new screen at 390x844 and 320x568 with no overflow exceptions.
- `flutter analyze` is clean.
