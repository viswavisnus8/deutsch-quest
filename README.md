# Deutsch Quest — Berlin release, 11 December 2026

Live: https://viswavisnus.com/deutsch-quest/
Repository: https://github.com/viswavisnus8/deutsch-quest

Levels 1–4 retain their original questions, artwork and passing requirements (10/15/20/25). Levels 5–10 add Brandenburg Gate, Fernsehturm, Museum Island, Reichstag, East Side Gallery and a Berlin city review, with 15 questions each. The bank has 170 questions, including the alternate Level 1 set.

Perfect landmark lessons illuminate the shared illustrated city map. The Berlin review completes the city. Frankfurt is a future destination; more lessons will be added soon. The map is schematic. Ticket prices and visiting notices are practice scenarios, not current visitor guidance.

Google sign-in and Supabase owner-only cloud progress are enabled. The existing progress format and original question IDs remain unchanged. The additive cloud/006_berlin.sql migration was applied; no player records were reset. The server recalculates correctness, checks earlier completion and retains later rounds omitted by older clients.

Validation: node test-game.cjs covers 170 unique questions, unchanged first four chapters, round lengths, original save position, Berlin gate, full journey and recalculated correctness. node test-cloud.cjs covers simulated save/resume, conflicts and offline retries. Live SQL checks passed for ten scores, private references, gates and older-client retention. Live browser restored the existing Question 6 and showed ten lesson options. At 390 × 760 there was no horizontal overflow and Next remained visible. Real second-device completion of the new Berlin lessons has not been tested.

Build with add-berlin.cjs, build-berlin.cjs and build-berlin-migration.cjs. Publish named assets before index.html. Keep legacy game.js for cached clients. Do not publish local test fixtures or credentials.