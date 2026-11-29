---
name: passport-card-exporter
description: Use when rendering, saving, or sharing the 9:16 Otaku Passport card (or any shareable PNG) - off-screen RepaintBoundary capture, gal gallery save, and share_plus sheet.
---

# Passport Card Exporter

Output: PNG, exactly 1080x1920 (9:16).

## Card widget
- Fixed logical size 360x640; capture at `pixelRatio: 3.0`.
- Pure and data-driven: takes `PassportStats`, no providers, no async work inside.
- Isolate from the device: wrap in its own `MediaQuery` (`TextScaler.noScaling`), `Directionality`, `Theme`.
- Watermark: app URL centered at the bottom, from a single constant. Never hardcode it twice. If the URL is unknown, ask; do not invent a domain.
- Keep key content out of the top and bottom ~80 logical px (story UI overlaps). The watermark sits just above the bottom band.
- Any on-screen preview is the same widget scaled with `FittedBox`.

## Off-screen rendering
- Mount in an `OverlayEntry` positioned outside the viewport (`left: -10000`), holding `RepaintBoundary(key: ...)`.
- Do not use `Offstage` or `Visibility(visible: false)`: they never paint, so capture fails.
- `precacheImage` every image and have fonts loaded before capture.
- Await `WidgetsBinding.instance.endOfFrame` before capturing.
- Remove the overlay entry in `finally`.

## Pipeline
1. `boundary.toImage(pixelRatio: 3.0)` -> `ui.Image`
2. `image.toByteData(format: ui.ImageByteFormat.png)` -> `Uint8List`
3. `image.dispose()` in `finally`
4. Save or share the same bytes.

Keep this in one service under `lib/core/sharing/`, separate from widgets.
It replaces the `screenshot`-package path in `share_card_wrapper.dart`.

## Save (1 tap)
- `Gal.hasAccess()` -> `Gal.requestAccess()` if needed -> `Gal.putImageBytes(bytes, name: ...)`.
- Catch `GalException`; show a specific message for access denied and no space.
- iOS: `NSPhotoLibraryAddUsageDescription` in `Info.plist`.
- Android <= 29: follow the `gal` README manifest setup.

## Share
- Write bytes to a temp file named `otaku_passport_<yyyymmdd>.png`.
- `SharePlus.instance.share(ShareParams(files: [XFile(path, mimeType: 'image/png')]))`.
- Pass `sharePositionOrigin` (required on iPad).
- This opens the OS share sheet. It cannot deep-link into IG Story or TikTok, so label the button "Share", not "Post to Story".
- A dismissed sheet is not an error.

## UX rules
- Two actions: Save and Share.
- Disable both while exporting to block double taps; show progress.
- Haptic + short confirmation on successful save.
- No auth prompt: export is available to guests.

## Tests
- Decoded PNG is 1080x1920.
- Card renders with a long display name and zero streak without overflow.
- Gallery and share calls sit behind an interface so tests can fake them.
