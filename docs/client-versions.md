# Client pins (EU)

| Flavor | Product | Version/build | Interface |
| --- | --- | --- | --- |
| Retail | wow | 12.1.7.71586 | 120107 |
| Classic Era | wow_classic_era | 1.15.9.71313 | 11509 |
| Burning Crusade Anniversary | wow_anniversary | 2.5.6.71321 | 20506 |
| Mists of Pandaria Classic | wow_classic | 5.5.4.71317 | 50504 |
| Forever | wowf | 1.60.1.71542 | 16001 |

Source: Blizzard's version service, the `eu` row of
`https://eu.version.battle.net/<product>/versions`. Exact URLs are preserved
in [client-versions.json](../tools/client-versions.json). Version metadata
remains reachable independently of game-server availability.
The EU version feed was checked for Retail on 2026-12-12, for Forever on
2026-12-16 and for the other three flavors on 2026-12-07.
The [Retail UI export comparison for 71368 to 71401](https://github.com/Gethe/wow-ui-source/compare/c6528f674dcc25b5fa914bc957059c89ee4e99de...80b603e11a77e36327fa890584004bc3eb3a6f6c)
changes only `version.txt`.

Forever uses `wowf`; the older `wow_classic_beta` channel reports
1.60.1.70532 and is not the current pin. PTR/beta builds of other products
are excluded. Client build numbers are documented pins; WoW uses the
Interface number in the TOC to assess addon-version compatibility. A new
build with the same Interface number does not require another Interface tag.

## QuestieDB 1.1.16

Next! uses [QuestieDB v1.1.16](https://github.com/Questie/QuestieDB/releases/tag/v1.1.16)
as its compatibility reference. Install the matching database separately for
Classic Era, TBC, Mists or Forever. Retail uses the native quest log.
Next! requests [Contract 1](https://github.com/Questie/QuestieDB/blob/v1.1.16/docs/api.md)
through `GetLibQuestieDB(1, addonName)` and falls back to
`LibQuestieDB.RequireContract(1)` when the getter is absent.
The checksum-pinned regression fixtures remain on v1.0.9.

### Offline checks for [#137](https://github.com/simonjacknine/next/issues/137)

All four release archives passed size, SHA-256, ZIP integrity and interface
checks. The Lua 5.1 tests loaded each package with `deDE` and verified both
provider paths, quest objectives, NPC names and spawns, and item drops.

On Forever, quest 91903 now resolves to Marcy Baker for Alliance and Dokimi
for Horde at both pickup and turn-in. In a simulation of build 71542, the
Master button, action-bar macro and Target Picker selected the same nearby
enemy for each objective of quests 92745 and 93314. Completed objectives
dropped out after combat. The same checks passed after a simulated `/reload`.

**Live Forever check pending.** In **Feedback → Copy diagnostics → Full report**,
record the client build and the Next! and QuestieDB versions. Check for
`QuestieDB=active` and `QuestieDB.version=1.1.16`. With one eligible quest enemy
nearby, use Master, clear the target and select the quest in the Picker.
Confirm that both select the same enemy before and after `/reload`.

## Next! 1.9.16 preview compatibility checks

On 2026-12-19 the EU feeds confirmed Retail `12.1.7.71586` ([#128](https://github.com/simonjacknine/next/issues/128)) and Forever `1.60.1.71542` ([#124](https://github.com/simonjacknine/next/issues/124)). The [Retail UI export from 71535 to 71586](https://github.com/Gethe/wow-ui-source/compare/f5e304d258bb6a007385cfef58bee922beb4cd3c...1b7e7107d1f403ecbffa334516e711861f8eb15e) changed only `version.txt`. The interface numbers and CurseForge game versions are unchanged.

The packaged addon passed simulated action-bar Master and Target Picker checks on both builds at login and after restoring saved state in a fresh Lua session. A live client check is still needed. With a quest mob nearby, use the action-bar macro and the corresponding picker row before and after `/reload`. Confirm that both target the mob, the macro stays in its slot and no blocked-action warning appears.

## Next! 1.9.13 compatibility checks

### [#116 · Forever EU](https://github.com/simonjacknine/next/issues/116)

The [EU live feed](https://eu.version.battle.net/wowf/versions) reported
`1.60.1.71427` on 2026-12-16. The [UI export comparison from 71346 to 71427](https://github.com/Gethe/wow-ui-source/compare/733304ddcbc8d5253be566457fd2e95f59985d76...28a0b3411eda620d36866662e04400b8d27cdd2f)
changed only `version.txt`. Interface `16001` and the CurseForge game version
`1.60.1` remain unchanged. The local package built from Next! 1.9.12 with
the updated references matched all 70 files in the published 1.9.12 ZIP.
All five interface checks passed.

### [#119 · QuestieDB](https://github.com/simonjacknine/next/issues/119)

The [1.1.15 update](https://github.com/Questie/QuestieDB/compare/v1.1.14...v1.1.15)
retains contracts 1 through 6. The Vanilla, TBC, Mists and Forever archives
passed release size, SHA-256, ZIP integrity and interface checks. The Lua 5.1
harness loaded each package in German and resolved the same provider through
both the named getter and the legacy global.

The simulation used the released Next! 1.9.9 and 1.9.12 packages and the
1.9.13 release build with the standalone Forever database. Diagnostics reported `QuestieDB=active` and
`QuestieDB.version=1.1.15`. For [quest 92745](https://github.com/Questie/QuestieDB/commit/e73084c28f8c9220099510ec9a8e48207b81d8a4)
(*The State of the Mines*), the quest log, Questie tracker row, action slot
and nearby units were simulated. Results matched on login and on a fresh
Lua session with saved settings and the existing macro.

| Simulated quest state | Questie row and expanded Picker | Master with one nearby unit |
| --- | --- | --- |
| Both objectives open | Koboldbuddler (1236) and Minenarbeiter der Flusspfoten (1426) | 1236 |
| First objective completed during combat, then combat ended | Minenarbeiter der Flusspfoten (1426) | 1426 |

The stored macro stayed unchanged during simulated combat.

### Pending in WoW Forever EU 71427

1. Record the client build, Next! version and active database version. Check
   for a single provider. The [Questie 12.20.0 bundle](https://github.com/Questie/Questie/releases/tag/bundle/v12.20.0%2Bv1.1.14)
   includes 1.1.14. Confirm 1.1.15 is actually loaded for #119.
2. With Next! 1.9.9 and a targetable quest active, use the native action-bar
   macro and check the quest row in the Picker. Repeat after `/reload`.
   Enter and leave combat and record any blocked actions or Lua errors.
3. Check both objectives of 92745 in the tracker and Picker. Record any
   substitute corrected quest by ID. Test Master separately with a valid
   nearby NPC and record the actual target.

## Previous verification with QuestieDB 1.1.14

For [#113](https://github.com/simonjacknine/next/issues/113), all four archives
(Vanilla, TBC, Mists and Forever) matched their release sizes, SHA-256 digests
and interface metadata and passed ZIP integrity checks. The Lua 5.1 harness
loaded each archive in TOC order with deDE and exercised both provider paths,
quest objectives, NPC spawns and item drops.

On Forever, What We Lost (94829) references object 621813 and required source
item 266148. With a simulated open objective, the tracker model showed 0/1
and the picker offered no unit. When ready, the turn-in lookup returned NPC
258697 and the macro builder included its localized name.
