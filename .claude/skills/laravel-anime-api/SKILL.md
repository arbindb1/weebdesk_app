---
name: laravel-anime-api
description: Use when building the Laravel backend for this app - nightly Jikan/AniList sync, Cloudflare R2 asset URLs, the rule-based Red Flag scoring engine, and JsonResource API responses.
---

# Laravel Anime API

External APIs feed the database. The app only ever reads from our database.
## Nightly sync
- Artisan commands: `anime:sync-jikan`, `anime:sync-anilist`.
- Schedule nightly with `->withoutOverlapping()->onOneServer()`.
- Chunk work into queued jobs; resume from a stored cursor.
- Idempotent `upsert` keyed on `mal_id` / `anilist_id`.
- Jikan v4 (REST): stay under 3 req/s and 60 req/min.
- AniList (GraphQL): read `X-RateLimit-Remaining`; assume as low as 30 req/min. Request only needed fields.
- 429: honor `Retry-After`. 429/5xx without it: exponential backoff with jitter (2s, 4s, 8s, 16s, 32s), then fail the job.
- Check GraphQL `errors` even on HTTP 200.
- A failed or partial run never deletes or blanks existing rows.
- Log counts: fetched, upserted, skipped, failed.
## R2 assets
```
audio/{id}_1s.mp3
audio/{id}_2s.mp3
audio/{id}_4s.mp3
frames/{id}.webp
silhouettes/{id}.png
```
- `{id}` is our internal ID, not a third-party one.
- Store keys, not full URLs; build URLs from `config('filesystems.disks.r2.url')`.
- Return `null` for a missing asset, never a guessed URL.
- Keys are cached immutably: version with a query string (`?v=`) on replacement.
- Daily puzzle responses must not leak the answer in titles or filenames.
- Credentials live in `.env` only.
## Red Flag engine (zero LLM)
- No model or AI API calls, at runtime or at request time.
- Data: characters have tags; each tag maps to weighted traits.
- Input: the user's picked character IDs. Sum weights per trait, then normalize.
- At least 25 hand-written archetypes, each with `id`, name, trait vector, description.
- Result = highest cosine similarity; tie-break by lowest `id`.
- Zero vector returns a defined fallback archetype.
- Deterministic: same input, same output. Weights live in config or seeders.
- Tests: every archetype is reachable; results are order-independent.
## API contract
- Every response goes through a `JsonResource` or `ResourceCollection`.
- List fields explicitly; never `parent::toArray()` or raw models.
- Stable keys and types; absent values are `null`, not omitted.
- Dates in ISO 8601. Version routes under `/api/v1`.
- Validate input with `FormRequest`.
- Eager load, and use `whenLoaded` for relations.
- Paginate every list.
## Controllers
- No `Http::` or third-party SDK calls in controllers, resources, or middleware.
- Missing data returns 404 or an empty list; never fetch it on demand.
- Public arcade endpoints need no auth; community writes do. Rate limit both.
## Tests
- `Http::fake()` plus `Http::preventStrayRequests()`.
- Assert exact JSON structure per endpoint.
