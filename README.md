# Deutsch Quest — Frankfurt release, 11 December 2026

Live: https://viswavisnus.com/deutsch-quest/
Repository: https://github.com/viswavisnus8/deutsch-quest

## Playable journey

Levels 1–4: Lantern Station, Skybridge, Garden of Echoes, Clockwork Tower (10/15/20/25 questions).
Levels 5–10: Brandenburg Gate, Fernsehturm, Museum Island, Reichstag, East Side Gallery and Berlin review.
Levels 11–16: Römer & Römerberg, Eiserner Steg, MAIN TOWER, Alte Oper, Palmengarten and Frankfurt review.
Every city lesson has 15 questions; perfect completion unlocks the next. The bank has 260 questions including the alternate Level 1 set. The 170 reviewed earlier questions are preserved exactly in the Frankfurt release.

The city maps share the established navy/mint/gold theme. Each perfect landmark lesson illuminates its building. Completing either city review opens the completed city map. City maps can be previewed without changing scores. Positions are schematic. Visiting notices and prices in exercises are practice scenarios, not current visitor advice.

Landmark references: https://www.visitfrankfurt.travel/en/experience/attractions/top-10 and https://www.visitfrankfurt.travel/en/experience/discover . Illustrations and question wording are original.

## Progress and validation

Google sign-in and owner-only Supabase cloud saves remain enabled. Version-2 saves and original answer keys are retained. Migration cloud/008_frankfurt.sql adds private reference answers and extends canonical validation to 16 chapters without rewriting player records. Apply migrations in numerical order; do not rerun the older Berlin validator after Frankfurt.

- node test-game.cjs: 260 unique IDs, first 170 unchanged, 16 round sizes, old Question-6 save and Frankfurt partial-round resume, Berlin-to-Frankfurt gate, full Frankfurt completion, recalculated wrong answers, complete gap feedback and landmark bindings. Full proof/round fixture is below the cloud payload limit.
- node test-cloud.cjs: simulated save/resume, conflicts and offline retries.
- cloud/009_verify_frankfurt.sql passed in the real database: private references, all 16 scores, Berlin completion gate, old Question-6 position, older clients retaining Frankfurt rounds and forged correctness rejected. Synthetic fixtures only; no player rows changed by these checks.
- Live browser: 16 lessons displayed, signed-in player restored, Frankfurt map with five labels rendered, no console errors. At 390 × 760 the map and Back button fit without horizontal overflow; the lesson Next button remained visible.

A full new-city completion on two real devices has not been exercised. The existing sign-in/save implementation was preserved, and new-level serialization and server validation passed.

## Build and release

Run node build-frankfurt.cjs then node build-frankfurt-migration.cjs and node test-game.cjs. The builder reads index-base-berlin.html as a stable base; it does not append duplicate scripts when rebuilt. Publish new named frontend assets before replacing index.html with index-frankfurt.html. Keep legacy scripts for cached clients. Do not publish local test fixtures or credentials.