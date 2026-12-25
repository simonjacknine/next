# Shortest Path Forever and Next!

On **WoW Forever**, install [Shortest Path Forever](https://www.curseforge.com/wow/addons/shortest-path-forever)
and [QuestieDB](https://www.curseforge.com/wow/addons/questiedb) alongside Next!.
Enable Journeys in Shortest Path Forever.

1. Outside combat, open the **Target picker**. Expand a quest or switch to **My Targets**.
2. **Shift + left-click** an NPC's name to request directions. For quests, use the area filter
   to include spawns outside the current zone. Saved targets already include all areas.
3. When you reach the area, **left-click** the NPC's name or press your usual targeting key.

A spawn is a place the mob can appear. It can move, be dead or have several spawn locations.
The nearest recorded point by straight-line distance can be across a river or cliff.
If the NPC has just one known spawn, Next! can send that destination across continents.
For example, you can select Thrall in **My Targets** while in the Eastern Kingdoms and
request directions to Orgrimmar. Shortest Path Forever plans the journey to the selected point.

## When a route doesn't start

- Check whether a route you started or a guide controls is active or paused. Next! leaves it in place.
  Stop it yourself before requesting a new route. A new selection can replace a previous Next! route.
- Wait for combat, a corpse run, a zone change or a pending route calculation to finish, then try again.
  Next! never queues a click to run later.
- Quest targets need a single NPC ID within the quest. Saved names must match a single NPC
  in the localized QuestieDB index. If the index is still loading, wait a moment and click again.
- Next! needs valid map coordinates. When several spawns exist and none is on your continent,
  Next! cannot tell which is closest.
- The shortcut applies to individual names in the picker. Quest headers, the separate target tracker,
  action-bar macros and the master compass keep their existing controls.

## Integration notes

The adapter checks for [API v2](https://github.com/cjber/shortest-path-forever/blob/v1.59.5/docs/api.md)
with both `JourneyState` and `Navigate`. Version 1.59.5 is the reference release.
`Active()` alone cannot distinguish a paused route from an empty one.
Only a player click queries the route state and submits a destination.

Quest resolution records NPC IDs alongside existing cached results. The picker retains the parent quest
when displaying a mob, including item drops. A click samples the player's current position, compares
cached world points for the selected NPC and converts the winning point to a UI map ID and 0–1 fractions.
The request uses owner `QuestTargets`, the localized mob name and kind `objective`. A successful return
means the request was accepted. Pathfinding can still fail later.

On Forever 1.60.1.71619, QuestieDB 1.1.16 identifies Thrall as NPC 4949 in area 1637
(UI map 1454, 31.73 / 37.82). A unique destination can use those normalized map coordinates
directly. The distance ranking still compares points only on the player's continent.

Shortest Path Forever 1.59.5 updates native waypoints in `Journey/JourneyGuide.lua`.
Next! checks the tracked quest ID on `SUPER_TRACKING_CHANGED` so waypoint changes alone
do not refresh the quest log. With the picker closed, movement on the same map reuses the
filtered quest list and updates its order for combat. The Lua tests in
[`test_shortest_path.py`](../tests/test_shortest_path.py) simulate waypoint events and movement.
To check CPU use in game, compare the same walk with and without guidance using the profiler's
**Recent Ms** column.
