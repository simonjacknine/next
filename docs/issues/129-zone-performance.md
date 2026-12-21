# Periodic stalls and zone transitions

[Issue #129](https://github.com/simonjacknine/next/issues/129) tracks a CurseForge report of freezes with a spike in Addon Profiler’s **Recent Ms**. The player's client, quest log and addon configuration are unknown. The following measurements isolate repeatable work in Next! and leave live verification open.

## Controlled comparison

The Lua 5.1 harness compared the published 1.9.13 ZIP with the 1.9.14 preview. It loaded QuestieDB 1.1.15 for Forever and simulated the quest log, map positions, timers and event delivery. Each row counts calls across the entire scenario. The counts measure work and cannot predict frame times on a player's machine.

| Scenario | Counted work | 1.9.13 | Preview |
| --- | --- | ---: | ---: |
| 130 seconds stationary, seven NPCs without spawn data | QuestieDB reads | 1,992 | 42 |
| Same interval | Full tracker renders | 6 | 0 |
| 20 subzone events, same map and zone names | QuestieDB reads | 6,640 | 7 |
| Same events | Quest log reads | 20 | 0 |
| 20 indoor map changes on one continent | World coordinate conversions | 19,270 | 20 |
| 20 crossings between Westfall and Elwynn | World coordinate conversions | 28,780 | 496 |
| Same crossings | QuestieDB reads | 6,640 | 6,640 |
| 20 subzone events with the four Green Hills chapters | QuestieDB reads | 31,480 | 0 |

- The main fixture used 22 quests with 51 candidate names. Quest IDs were 64, 102, 103, 104, 117, 202, 214, 56, 47, 83, 86, 87, 88, 128, 150, 151, 152, 153, 167, 92745, 18 and 33. The separate Green Hills fixture used quests 339–342 with 102 candidate names.
- In the stationary run, spawn lookups for NPCs 566, 567, 1067, 1979, 1980, 271749 and 271750 returned nil. Retries at 2, 6, 14, 30, 62 and 122 seconds each used to trigger a full refresh. Now each retry reads only those seven records. Successful reads invalidate the affected quest snapshots.
- The movement run started with 18 idle ticks, 20 movement ticks and 20 quest updates, followed by the subzone, indoor and zone groups in the table. Each step advanced the simulated clock one second. One scheduled retry accounted for all seven remaining database reads during the subzone group.
- A real zone change still reevaluates zone eligibility. The preview reuses complete spawn projections on the same continent and retries incomplete ones on map changes. Moving the player still updates distances. A simultaneous quest update takes precedence over the subzone shortcut.

## Verification

Run `python -m pytest -q tests/test_zone_performance.py` for deterministic checks with a small mock database. They cover delayed data, combined events, combat deferral, missing map information, provider changes and travel between continents.

On the affected client, record the client build, Next! and QuestieDB versions, enabled guides, route and active quests. Compare 1.9.13, the preview and Next! disabled on the same route with Addon Profiler enabled. Stand still for at least 130 seconds after login, then repeatedly cross a subzone boundary, enter and leave a building, and cross a zone boundary. Record **Recent Ms** at each visible stall. Check that quest progress, target ordering and the master macro update correctly after leaving combat. Repeat without optional guides and, where applicable, without QuestieDB.

## RareScanner area overlays in the 1.9.16 preview

The [integration notes](../rarescanner-integration.md#spawn-coordinates) describe the two layouts. Next! 1.9.14 selected each rare through the Explorer. In RareScanner [Forever 1.60.1.24](https://www.curseforge.com/wow/addons/rarescanner/files/10414050), that handler built a contour before failing on the simulated drawing surface. Each failed selection was eligible for another attempt after three seconds. Version 1.9.15 temporarily paused targeting on this layout.

The comparison used Lua 5.1, the packaged Next! builds, original RareScanner data and handlers, synthetic names and mocked game services. The first Westfall update took the following median CPU time over three fresh sessions. Timings are local simulation results. Live frame times still need verification.

| Next! with RareScanner 1.60.1.24 | QuestieDB | Names | Explorer selections | Contour builds by Next! | First update |
| --- | --- | ---: | ---: | ---: | ---: |
| 1.9.14 | Disabled | 8 | 8 | 8 | 289.3 ms |
| 1.9.15 | Disabled | 0 | 0 | 0 | 0.4 ms |
| 1.9.16 preview | Disabled | 8 | 0 | 0 | 0.7 ms |
| 1.9.16 preview | 1.1.15, empty quest log | 8 | 0 | 0 | 3.0 ms |
| 1.9.16 preview | 1.1.15, 22 quests | 8 | 0 | 0 | 7.2 ms |

With the preview, no area search called the Explorer across Westfall, Elwynn, Redridge, Duskwood and Stranglethorn, including combat, movement and cache expiry. QuestieDB supplied matching positions for 40 of 44 zone entries. IDs 7846, 10119 and 9046 had only other maps and 208845 had no spawn record. In Westfall, QuestieDB supplied 93 positions across all eight NPCs. With QuestieDB disabled, a single and a grouped mark supplied 149 positions together. RareScanner itself still draws a player's mark. The [1.60.1.23](https://www.curseforge.com/wow/addons/rarescanner/files/10360582) icon path retained all 513 Westfall positions.

Run `python -m pytest -q tests/test_quest_targets_rarescanner.py tests/test_quest_targets_proximity.py` for the regression tests. In Forever, compare the same route with 1.9.15 and the preview, first with the map closed, then with single and grouped marks. Check the rare button and Master after movement, combat and removing a mark. Repeat with zone search off and without QuestieDB. Check Addon Profiler during crossings and after 75 seconds stationary.

## RareScanner session data in the 1.9.17 preview

The [map pin adapter](../rarescanner-integration.md#area-overlays-and-map-pins-in-the-1917-preview) observes the shared `RSPinMixin.OnAcquired` call in Forever 1.60.1.24. Source checks used the installed RareScanner Lua sources, local searches and Hated WoW MCP. The Windows XERJ wrapper was unavailable on Linux.

The comparison used the 1.9.16 release and the packaged 1.9.17 preview, Lua 5.1 CPU time, the same RareScanner and QuestieDB data as above and 21 fresh sessions per configuration. The build order alternated. Timers, frames and map transforms were simulated. Full event times include queued work. The separate instrumented pass measured `SyncMark` and `SearchEntry` without double counting. Short operations used per-session means. Each row gives the median of 21 measurements in milliseconds.

| Operation | 1.9.16 | 1.9.17 preview |
| --- | ---: | ---: |
| First Westfall update, no QuestieDB | 0.372 | 0.368 |
| First Westfall update, empty quest log | 4.056 | 3.882 |
| First Westfall update, 22 quests | 8.983 | 9.407 |
| RareScanner functions on first entry, 22 quests, separate pass | 0.747 | 0.805 |
| Eight world map pins and first query, empty quest log | 0.033 | 0.229 |
| Four active marks, marked-only query | 0.0527 | 0.0135 |
| Zone query after removing all eight marks | 0.0023 | 0.0023 |
| Rare button after moving, all eight marks removed | 0.0362 | 0.1074 |
| Master after moving, all eight marks removed | 0.0584 | 0.1445 |
| Zone query after 75 seconds, all eight marks removed | 0.3535 | 0.0696 |

Across 693 area-layout route steps per build there were zero Explorer calls, contour builds by Next! or adapter failures. RareScanner still draws player-requested overlays. The first eight pins reused the 93 projected QuestieDB points and required eight new projections and zero menu rebuilds. The retained lists avoid projecting all 508 points again after expiry. Ranking more points costs extra CPU time on movement. The older 1.60.1.23 layout still supplied all 513 positions.

With 22 quests, the 95th percentile for the full initial event rose from 12.949 to 16.801 ms. The preview maximum was 18.921 ms. A 61.136 ms outlier on an intermediate build did not recur in the final run. Its cause is unknown. In the separate instrumented pass, RareScanner functions consumed 1.649 ms of the slowest preview entry of 13.695 ms. Native frame times and the original player-reported freezes still require a client test.

### Westfall priority check

Compare the nearest recorded spawn for each of the eight NPCs against the 508 distinct points on RareScanner's eight lists. Simulate 25 evenly spaced positions from (45.8, 18.2) to (36.4, 86.6) and a 31 by 41 grid from (20, 10) to (80, 90) with a 3:2 world projection. Count any tied minimum as a match. Run the rare button and Master at each position with no other targets. Clear the marks, check that marked-only search is empty, leave Westfall and return after more than 75 seconds.

| Observations in the preview | Route matches | Grid matches |
| --- | ---: | ---: |
| QuestieDB alone, also the 1.9.16 result after unmarking | 16 / 25 | 628 / 1,271 |
| Eight static NPC icons, single or grouped | 18 / 25 | 672 / 1,271 |
| Icons and Slark's full list | 19 / 25 | 765 / 1,271 |
| Also Leprithus, Vultros and Foe Reaper 4000 | 25 / 25 | 976 / 1,271 |
| All eight lists | 25 / 25 | 1,271 / 1,271 |

Static pins alone improved 56 grid positions and worsened 12. With full lists, 12 ties retained a different NPC at the same minimum distance. The reference measures agreement with recorded locations. Live spawns, respawn times, filters and target range remain unverified. In the client repeat the route with and without QuestieDB, single and grouped pins, combat, unmarking, a UI reload and Addon Profiler enabled.
