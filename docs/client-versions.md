# Client pins (EU)

| Flavor | Product | Version/build | Interface |
| --- | --- | --- | --- |
| Retail | wow | 12.1.7.71368 | 120107 |
| Classic Era | wow_classic_era | 1.15.9.71313 | 11509 |
| Burning Crusade Anniversary | wow_anniversary | 2.5.6.71321 | 20506 |
| Mists of Pandaria Classic | wow_classic | 5.5.4.71317 | 50504 |
| Forever | wowf | 1.60.1.71346 | 16001 |

Source: Blizzard's version service, the `eu` row of
`https://eu.version.battle.net/<product>/versions`. Exact URLs are preserved
in [client-versions.json](../tools/client-versions.json). Version metadata
remains reachable independently of game-server availability.
The Retail and Forever EU live builds were verified on 2026-12-09. The
other three EU live builds were verified on 2026-12-07.

Forever uses `wowf`; the older `wow_classic_beta` channel reports
1.60.1.70532 and is not the current pin. PTR/beta builds of other products
are excluded. Client build numbers are documented pins; WoW uses the
Interface number in the TOC to assess addon-version compatibility. A new
build with the same Interface number does not require another Interface tag.

QuestieDB v1.1.11 was verified separately on 2026-12-07. The official Classic Era, Forever,
TBC and Mists archives matched the release manifest's SHA-256 hashes and
loaded through Next!'s Contract 1 consumer in the German Lua harness.
QuestieDB remains an optional external addon for those clients. Retail bypasses
the provider. The checksum-pinned regression fixtures still use v1.0.9.
[QuestieDB v1.1.11 release](https://github.com/Questie/QuestieDB/releases/tag/v1.1.11)

The package builder checks each client's pinned Interface against the TOC.
Automated checks cover version/Interface consistency and package metadata.
In-game smoke tests are pending.
