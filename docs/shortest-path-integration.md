# Shortest Path Forever and Next!

On **WoW Forever**, install [Shortest Path Forever](https://www.curseforge.com/wow/addons/shortest-path-forever)
and [QuestieDB](https://www.curseforge.com/wow/addons/questiedb) alongside Next!.
Enable Journeys in Shortest Path Forever.

1. Outside combat, open the **Target picker** and expand a quest.
2. **Shift-click the mob's name** to request directions to its nearest known spawn in the displayed area.
   To include other areas on the same continent, use the picker's area filter.
3. When you reach the area, **left-click** the mob's name or press your usual targeting key.

A spawn is a place the mob can appear. It can move, be dead or have several spawn locations.
The nearest recorded point by straight-line distance can be across a river or cliff.
Shortest Path Forever plans the journey to the selected point.

## When a route doesn't start

- Check whether a route you started or a guide controls is active or paused. Next! leaves it in place.
  Stop it yourself before requesting a new route. A new selection can replace a previous Next! route.
- Wait for combat, a corpse run, a zone change or a pending route calculation to finish, then try again.
  Next! never queues a click to run later.
- Next! needs a single NPC ID for the selected name in that quest, a known spawn and valid map coordinates.
  A name learned from a nameplate alone may be enough to target a mob but cannot identify its spawn.
- The shortcut is for **individual quest mobs**. Quest headers, **My Targets**, action-bar macros and the master compass
  keep their existing controls.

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
