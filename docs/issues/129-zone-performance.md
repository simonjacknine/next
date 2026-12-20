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
