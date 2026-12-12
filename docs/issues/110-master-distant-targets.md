# Master search with My Targets enabled

[Issue #110](https://github.com/simonjacknine/next/issues/110) reports a distance-dependent miss. The player's client, build, NPC, saved list, position and exact macro are unknown. This comparison demonstrates a reproducible difference in the commands sent to WoW. It cannot measure or change the client's targeting range.

## Controlled comparison

The Lua 5.1 harness ran the 1.9.6 sources at `48da81e` and the 1.9.7 preview with a simulated Forever 1.60.1.71346 client (interface 16001). Search all modules was enabled. Each first attempt started outside combat at map 1412, (50, 50), without a target or visible nameplate. The input was the Master binding on NUMPAD0. The harness called the button's PreClick and read its secure text before PostClick restored the prepared action. It did not run JoyToKey.

The two mock quests supplied Waldwolf, Junger Waldwolf and Alter Waldwolf. RestedXP supplied Junger Waldwolf again when enabled. The saved name Silbermähnenpirscher had a closer database point (50.2, 50) than Waldwolf (51, 50) and Junger Waldwolf (70, 50). Spawn coordinates are estimates. Only Junger Waldwolf was modeled as a living, selectable match. A plain `/targetexact Junger Waldwolf` therefore succeeded in the model without any ping.

| Saved list | Search My Targets | Follow RestedXP | Ranked names | First names tried in 1.9.6 with ping | First names tried in preview with ping |
| --- | --- | --- | --- | --- | --- |
| Empty | Off or on | Off or on | W, J, A | W, J | W, J |
| S | Off | Off or on | W, J, A | W, J | W, J |
| S | On | Off | S, W, J, A | S, W | W, J |
| S | On | On | S, W, J, A | S, W | W, J |

W = Waldwolf, J = Junger Waldwolf, A = Alter Waldwolf, S = Silbermähnenpirscher.

### Why the first click missed

With the saved mob included, these were the first secure commands in 1.9.6 (213 UTF-8 bytes).

```text
/stopmacro [combat,exists,harm,nodead]
/cleartarget
/targetexact [noexists] Silbermähnenpirscher
/cleartarget [dead][noharm]
/targetexact [noexists] Waldwolf
/cleartarget [dead]
/ping [@target,exists,harm,nodead]
```

Adding Junger Waldwolf and its cleanup would take 273 bytes. The preview instead issues the same first action as the control with My Targets disabled (199 bytes).

```text
/stopmacro [combat,exists,harm,nodead]
/cleartarget
/targetexact [noexists] Waldwolf
/cleartarget [dead]
/targetexact [noexists] Junger Waldwolf
/cleartarget [dead]
/ping [@target,exists,harm,nodead]
```

| Feedback with S enabled | 1.9.6 first page | Preview first page | J tried before → after |
| --- | --- | --- | --- |
| None | S, W, J (238 bytes) | W, J, A (223 bytes) | Yes → Yes |
| Marker | S, W (206 bytes) | W, J, A (251 bytes) | No → Yes |
| Ping | S, W (213 bytes) | W, J (199 bytes) | No → Yes |

The ping line consumes space even when no target is found. Its presence does not prove acquisition or an actual ping. In the 1.9.6 ping case, a stationary second attempt after a miss included J. Movement restarted the first page. Moving to (69, 50) and exposing J's plate produced a direct search in both versions. Those two changes together cannot isolate a nameplate threshold.

With RestedXP enabled, the standalone guide action included J. Supplying J as the already acquired target before Master produced only `/ping [@target,nocombat,exists,harm,nodead]`. That is retention. No new name search occurred.

## Implementation and retest

`RestedXP.lua` marks mixed Master lists after deduplication. `Proximity.Order` keeps its distance ranking. For name searches, `Core.EntryMacro` reserves the objectives that would have fitted on the first attempt without personal-only names. Deferred names continue in distance order on subsequent clicks. The hotkey and native macro use their own remaining byte budgets. A personal hostile-only cleanup after a friendly turn-in is deferred because its unguarded `[noharm]` condition would clear the NPC.

### Moving between attempts

The original preview restarted the first page on every step. With the setup above, ten missed Master clicks one yard apart tried S zero times. The same ten attempts with ping now try S five times, matching the stationary control. The simulation checks commands only.

The Master hotkey keeps the next page of a mixed list across steps shorter than 15 world yards between consecutive attempts. This movement threshold is independent of targeting range. Changing maps, losing position data, moving farther, or changing the ranking or target roles restarts the search. Ordinary quest buttons and standalone module searches keep their original movement rules.

Personal names already present in the quest or guide are excluded before the name lookup. A duplicate cannot register unrelated spawn IDs. When no distances are available for quest mobs and extra personal targets, the ordinary quest logic again favors visible units and reserves a turn-in slot.

Run `pytest -q tests/test_quest_targets_proximity.py tests/test_quest_targets_my_targets.py tests/test_quest_targets_master_macro.py`. The matrix tests inspect the commands, the first retry, movement, current-target retention and nameplate selection.

For in-game verification, record the client/build, addon version, NPC, quest state, saved names and coordinates. Hold the position and facing constant and clear the target before each fresh attempt. Compare plain targetexact and the same Master key with all eight combinations above. Record target acquisition and ping separately. Repeat with a previously acquired target, then repeat closer to the mob. The native action-bar macro and a D-pad input are separate controls.
