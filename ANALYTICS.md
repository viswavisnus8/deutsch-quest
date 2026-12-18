# Deutsch Quest learning reports

## Current tracking (v3, 18 December 2026)
Owner dashboard: https://supabase.com/dashboard/project/hviadpxtibxpdwczgejh/editor

Read these private views in Supabase:
- quest_player_overview: unique players, signed-in players, guest browsers, lesson attempts, finishes, passes, perfect attempts, practice attempts, players finishing lessons.
- quest_player_daily: daily active players and sessions in Europe/Berlin time. Finishes recorded on a day are distinct attempts with a finish event that day; do not sum daily uniques to obtain all-time uniques.
- quest_player_levels: unique players and attempt/completion counts by level.
- quest_play_attempts: one row per player/round/mode, including its first and latest recorded play.

### What the numbers mean
Playing starts with an accepted answer, not a page view, word-tile click, account sign-in or loaded save. Finishing means all 15 questions answered; passing means the lesson qualified under the shared-hearts rules. Practice can finish but does not pass/unlock. An imperfect pass is distinct from a perfect result.
Restarting changes the round signature and counts as a new attempt. Resuming that round, revisiting results, duplicate delivery and the same signed-in round on another device do not inflate the attempt count. Completing the last answer records completion without requiring Next.
Signed-in accounts are verified by the existing Supabase session; the browser cannot submit another account ID as analytics identity. Guest identifiers are random first-party browser IDs saved in local storage. Guest activity links to the first account subsequently playing on that browser. Sign-out/account switching rotates the guest ID; account backlogs send only under that same account. Unique guests are browsers, not guaranteed people: shared browsers, cleared storage and guest use across devices limit this metric.
Pending activity survives reloads and closed tabs for up to 30 days, retries with backoff and uses event UUIDs for idempotency. This is still best-effort: DNT/GPC, blockers, unavailable browser storage and never reconnecting can prevent collection. No email/name/answer text/audio/fingerprint is collected. Counts are learning telemetry, not independently verified exam results.

### Historical records
quest_usage_overview, quest_usage_daily, quest_usage_by_level and quest_registered_history retain the earlier anonymous session totals and saved-progress snapshot. Do not add them to v3 or infer unique past people from them. Missing historical guest identity cannot be reconstructed. The two registered players with saved answers remain a separate historical snapshot.
Cloudflare visits filtered to /deutsch-quest are not players and should never be added to gameplay totals.

### Verification
Local test-tracking-v3.cjs covers last-answer finishes, deduped results, replay, practice, reload/offline recovery, matching-account retries and privacy opt-out. Database verify-v3.sql checks guest/account linking, cross-device attempt deduplication, repeated delivery, invalid levels and report permissions inside a rolled-back transaction. Synthetic tests are not retained in live statistics.
