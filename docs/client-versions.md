# Client pins (EU)

| Flavor | Product | Version/build | Interface |
| --- | --- | --- | --- |
| Retail | wow | 12.1.7.71401 | 120107 |
| Classic Era | wow_classic_era | 1.15.9.71313 | 11509 |
| Burning Crusade Anniversary | wow_anniversary | 2.5.6.71321 | 20506 |
| Mists of Pandaria Classic | wow_classic | 5.5.4.71317 | 50504 |
| Forever | wowf | 1.60.1.71346 | 16001 |

Source: Blizzard's version service, the `eu` row of
`https://eu.version.battle.net/<product>/versions`. Exact URLs are preserved
in [client-versions.json](../tools/client-versions.json). Version metadata
remains reachable independently of game-server availability.
The EU version feed was checked for Retail on 2026-12-11, for Forever on
2026-12-09 and for the other three flavors on 2026-12-07.
The [Retail UI export comparison for 71368 to 71401](https://github.com/Gethe/wow-ui-source/compare/c6528f674dcc25b5fa914bc957059c89ee4e99de...80b603e11a77e36327fa890584004bc3eb3a6f6c)
changes only `version.txt`.

Forever uses `wowf`; the older `wow_classic_beta` channel reports
1.60.1.70532 and is not the current pin. PTR/beta builds of other products
are excluded. Client build numbers are documented pins; WoW uses the
Interface number in the TOC to assess addon-version compatibility. A new
build with the same Interface number does not require another Interface tag.

The optional QuestieDB reference is [v1.1.13](https://github.com/Questie/QuestieDB/releases/tag/v1.1.13).
Next! requests Contract 1 through the [named getter](https://github.com/Questie/QuestieDB/blob/v1.1.13/docs/api.md)
when available and supports the legacy global on older versions. Retail bypasses
QuestieDB. The four official v1.1.13 flavor archives matched their published SHA-256
digests and passed ZIP integrity checks. Each loaded in TOC order in the Lua
harness. Next! resolved a kill objective, a spawn location, the Gordunni Orb
drop from NPC 5239 for quest 2979, and a ready turn-in. The zone check also
handled missing spawns for NPC 7848 on Vanilla and Forever. The existing
checksum-pinned legacy regression fixtures use v1.0.9.

The package builder checks each client's pinned Interface against the TOC.
Automated checks cover version/Interface consistency and package metadata.
In-game smoke tests are pending.
