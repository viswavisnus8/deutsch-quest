# Deutsch Quest usage statistics

Cloudflare Web Analytics uses the existing viswavisnus.com site token. In Cloudflare, open Web Analytics, choose viswavisnus.com, and filter the page path to /deutsch-quest/. This counts visits/page views; it does not report custom gameplay events.

Play counts are in the existing Deutsch Quest Supabase project. Open Table Editor and select:

- quest_usage_overview: total play sessions, lesson starts and perfect lesson completions.
- quest_usage_daily: daily counts in Europe/Berlin time.
- quest_usage_by_level: sessions starting and completing each lesson by day.

Direct owner dashboard: https://supabase.com/dashboard/project/hviadpxtibxpdwczgejh/editor

These reports are not publicly readable. No new subscription or external workflow is required.

## Meaning of the counts

A play session starts with the first real interaction with an answer, word tile, Check or Next button. Opening the page, signing in, previewing a city map and restoring old progress do not count as playing. Each lesson start and perfect completion is counted once per page session. Guests and signed-in players use the same anonymous counting path. The session ID exists only in memory; reloading or using another device starts a different session. Therefore these are play sessions, not exact unique people.

Only random event/session IDs, event kind, lesson number and a server timestamp are stored. The collector sends no email, username, account ID, answer text or saved-progress payload. Network providers necessarily receive technical request information under their policies. The reports do not expose individual player histories or identities.

DNT and Global Privacy Control disable both game trackers. Ad blockers, privacy preferences and offline use may reduce counts. Collection starts when deployed; earlier visits/play are not reconstructed. The activity queue is memory-only and bounded to three network attempts per event; telemetry never blocks gameplay or cloud saving.

Migration cloud/010_activity.sql creates owner-only reports and a narrow anonymous write function. cloud/011_verify_activity.sql tests idempotency, field validation and reporting permissions using rolled-back synthetic records. It does not alter player profiles or progress.

Test: node test-activity.cjs. Rebuilds must preserve analytics.js and activity.js in index.html; use add-analytics.cjs after build-frankfurt.cjs if regenerating the entrypoint.
