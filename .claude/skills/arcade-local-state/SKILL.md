---
name: arcade-local-state
description: Use when reading or writing arcade progress, streaks, high scores, or passport unlocks on-device, or when playing the 1s/2s/4s opening-theme clips with just_audio.
---

# Arcade Local State

No login, no backend. Hive is the only store.
## Schema
One JSON string in a `Box<String>`, key `arcade_state`.

```json
{
  "schemaVersion": 1,
  "dailyDrop": {
    "dateKey": "2026-11-29", "puzzleId": "123", "guesses": [],
    "clipStage": 0, "status": "playing",
    "streak": 0, "bestStreak": 0, "lastWinDateKey": null
  },
  "malClash": { "highScore": 0 },
  "arena": { "championId": null, "decidedAt": null },
  "redFlag": { "archetypeId": null, "diagnosedAt": null },
  "passport": { "unlocked": false, "unlockedAt": null }
}
```
- `status`: `playing` | `won` | `lost`. `clipStage`: 0, 1, 2 -> 1s, 2s, 4s.
- `guest_uuid` stays where it is (`GuestIdentityService`).
## Rules
- All access goes through one repository; widgets never touch Hive.
- Immutable models with `fromJson`/`toJson`; missing fields get defaults.
- Version bump = one pure `vN -> vN+1` migration plus a test.
- v1 migration imports the existing `StreakModel` streak; do not reset users.
- Corrupt JSON: fall back to defaults, keep the raw string under a backup key.
- Never overwrite a state whose `schemaVersion` is newer than the app knows.
## Daily reset
- `dateKey` = device **local** date, `yyyy-MM-dd`. No UTC conversion.
- Check on launch, on resume, and before every guess.
- New day: clear puzzle progress, keep streaks and other sections.
- Yesterday = `DateTime(y, m, d - 1)`, not `subtract(Duration(days: 1))` (DST).
- Win: streak +1 if last win was yesterday, else 1. Loss or missed day: 0.
- A `dateKey` earlier than the stored one (clock rollback) grants nothing.
- Inject the clock so tests can control it.
## Audio (`just_audio`)
- Replaces `audioplayers`: swap the dependency, do not ship both.
- One `AudioPlayer` per clip (1s, 2s, 4s), loaded when the puzzle opens.
- Enable play only after that clip's `setUrl`/`setFilePath` completes.
- Prefer a cached local file; stream only on cache miss.
- Replay: `pause()`, `seek(Duration.zero)`, `play()`.
- Only one clip audible: pause the others first.
- Do not await `play()` before updating UI; it completes when playback ends.
- Clip length comes from the file; no `Timer`-based cut-off.
- Load error: show retry; never consume a guess.
- Pause when the app is backgrounded.
## Dispose
- A Riverpod `autoDispose` provider owns the players.
- `ref.onDispose`: cancel stream subscriptions, then `dispose()` every player.
- Guard async loads that finish after disposal.
## Tests
- Midnight rollover, DST day, clock rollback, migration, corrupt JSON.
- Player sits behind an interface; assert every instance is disposed.
