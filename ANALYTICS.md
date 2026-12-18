# Deutsch Quest usage statistics

Cloudflare Web Analytics uses the existing viswavisnus.com site token. In Cloudflare, open Web Analytics, choose viswavisnus.com, and filter the page path to /deutsch-quest/. This counts visits/page views; it does not report custom gameplay events.

Play counts are in the existing Deutsch Quest Supabase project. Open Table Editor and select:

- quest_usage_overview: total play sessions, lesson starts and perfect lesson completions.
- quest_usage_daily: daily counts in Europe/Berlin time.
- quest_usage_by_level: sessions starting and completing each lesson by day.
- quest_registered_history: existing registered player profiles, players with saved answers and saved perfect-lesson results, including saves from before analytics was installed. This is a snapshot of signed-in saves, not earlier guest visits or a complete event history.

Direct owner dashboard: https://supabase.com/dashboard/project/hviadpxtibxpdwczgejh/editor/17802?schema=public

These reports are not publicly readable. No new subscription or external workflow is required.

## Meaning of the counts

A play session starts with the first real interaction with an answer, word tile, Check or Next button. Opening the page, signing in, previewing a city map and restoring old progress do not count as playing. Each lesson start and perfect completion is counted once per page session. Guests and signed-in players use the same anonymous counting path. The session ID exists only in memory; reloading or using another device starts a different session. Therefore these are play sessions, not exact unique people.

Only random event/session IDs, event kind, lesson number and a server timestamp are stored. The collector sends no email, username, account ID, answer text or saved-progress payload. Network providers necessarily receive technical request information under their policies. The reports do not expose individual player histories or identities.

DNT and Global Privacy Control disable both game trackers. Ad blockers, privacy preferences and offline use may reduce counts. Collection starts when deployed; earlier visits/play are not reconstructed. The activity queue is memory-only. After three failed attempts it pauses, retains the pending events and resumes on reconnection or page visibility/lifecycle changes. Telemetry never blocks gameplay or cloud saving.

Migration cloud/010_activity.sql creates owner-only reports and a narrow anonymous write function. cloud/011_verify_activity.sql tests idempotency, field validation and reporting permissions using rolled-back synthetic records. It does not alter player profiles or progress.

cloud/012_registered_history.sql provides the separate historical snapshot. On 11 December 2026 it showed one registered player profile, one player with saved answers and one perfect lesson result. Anonymous visitors who never signed in cannot be reconstructed from these records.

Installation checks passed: both tracker loaders and the Cloudflare beacon were present on the live game; the public play RPC correctly rejected a deliberately invalid payload without adding a fake session. The first requested phone play had not reached the reporting endpoint at the time of checking. A fresh, versioned game link was requested to distinguish a cached page from privacy/browser blocking; do not treat that test as a verified recorded session until a real row appears.

Test: node test-activity.cjs. Rebuilds must preserve analytics.js and activity.js in index.html; use add-analytics.cjs after build-frankfurt.cjs if regenerating the entrypoint.
## Activity repair — 18 December 2026

The collector now accepts every supported level in the private canonical question bank (currently 34). `lesson_finishes` counts finished attempts, including practice and imperfect results; perfect completions remain a separate counter. Legacy perfect events count once as finishes. Minimal explicit gameplay signals cover practice even when progress saving is paused. DNT/GPC exclusions and owner-only reports remain unchanged; no identities or answers are added to analytics.

The registered snapshot now distinguishes saved completed lessons from saved perfect lessons (12 completed / 11 perfect at repair time). Earlier unrecorded guest sessions cannot be reconstructed. Tests used rollback-only synthetic events, and the existing 30 recorded play sessions were preserved. See the local ACTIVITY-REPAIR.md for verification and limits.
