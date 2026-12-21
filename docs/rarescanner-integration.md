# RareScanner minimap targeting (Forever)

Adds an automatically enabled integration to QuestTargets when RareScanner is
installed on Forever. Plain left-click attempts `/targetexact` with the localized
NPC name. It does not clear the existing target, mark a target, or target on hover.
Treasure, event and world-map pins are excluded.

Source references inspected in the installed Forever RareScanner:

- `Core/Service/RSMinimap.lua`: `AddMinimapPin` assigns `pin.POI`, and uses
  `HereBeDragons-Pins-2.0:AddMinimapIconMap` for pooled minimap frames.
- `Core/Plugins/MapPlugin/RSMinimapPinTemplate.xml` and
  `RSMinimapPinMixin.lua`: minimap frames expose `OnEnter`/`OnLeave` tooltips
  but have no secure targeting action.
- `Core/Service/POI/RSNpcPOI.lua`: NPC POIs provide `isNpc` and localized `name`.
- QuestTargets `Core.SafeName` validates names before building the macro.

XERJ retrieval was attempted. The local project indices were absent and the
reference corpus had no live indices. Native WoW UI-source retrieval was also
unavailable, so the installed source and local `rg` reads supplied references.
No upstream implementation was copied.

A single secure button uses a separate UIParent child as its combat visibility
gate. It is positioned using screen coordinates, never parented or anchored to
pooled RareScanner pins. This avoids making their pool protected. A state driver
hides the gate during combat; all insecure mutations return during lockdown.
Leaving combat discards the previous hover target. The overlay forwards original
tooltip scripts, validates reused POIs, and follows pin movement at 20 Hz.

Verification: Lua 5.1 behavior tests cover name targeting, macro injection,
pool reuse, hidden pins, new pins, foreign pins, combat guards and client gating.
The package test verifies that the integration file is included. WoW MCP lint
reports no errors but conservatively flags combat mutations despite their guards;
live-client secure execution and mouse/tooltip behavior still need an in-game test.

The RareScanner PostClick handler now displays a brief expanding ring at the pin.
It is independent of the target result and stays centered where the click occurred.
The minimap mouse-up hook also checks visible RareScanner pins when the native
minimap receives the click. It displays the pulse and prepares the secure
button for the next click. The native click itself remains a minimap action.
The XERJ search for `RareScanner PostClick` located the existing click path.

The world map button follows active spawn overlays. RareScanner's
`RSEntityPinMixin:ShowOverlay` and `RSGroupPinMixin:ShowOverlay` add entries to
`RSGeneralDB.AddOverlayActive` and acquire `RSOverlayTemplate` pins. Quest
Targets observes `RSOverlayMixin:OnAcquired` for the NPC identity and reads the
AceAddon instance's character overlay state. It never writes RareScanner data.
Known NPC names and locale are retained only while the corresponding overlay
is active. `UI.LayoutTargetButtons` (located via XERJ) includes the purple
compass with the other target buttons. With no resolved marked NPC the compass
is gray and has no targeting action. The button searches all active marked
NPC names using the existing `Core.EntryMacro` builder (located via XERJ).
If the list exceeds the macro budget, later clicks continue at the next name.

Zone search defaults to enabled and respects the saved preference. The source review for #101 covered RareScanner
[Forever 1.60.1.20](https://www.curseforge.com/wow/addons/rarescanner/files/10189501)
and [Retail 12.1.7.2](https://www.curseforge.com/wow/addons/rarescanner/files/10132146).
Neither package exposed a documented read-only catalogue or spawn API.
`RSNpcDB` is private. In Forever, `RareScanner.private` is debug-only.

The adapter uses the player's UI map from `C_Map.GetBestMapForUnit("player")`.
It runs `RSWorldMapButtonMixin:SetupMenu` on a hidden, local dropdown. The
Blizzard Menu source for all five clients stores the generator and skips
immediate generation when hidden. The adapter does not call `OnLoad`.
In the reviewed Forever package, `Core/Core.xml` loads `RSRoute.lua` before
`Core/Plugins.xml` loads the button mixin, so the route library is available
without opening the map.

Next! matches the NPC and filter labels from RareScanner's AceLocale table,
ignores unrelated root buttons and never invokes menu actions or hover
callbacks. On the reviewed versions it stops at the transition to containers.
A map with no NPCs has visibility controls and no filter section. A failed
generator, unexpected structure or malformed row discards the read. The
button falls back to explicitly marked rares while the catalogue is unavailable.
Numeric placeholders are unresolved names. RareScanner's own
`RSNpcDB.GetNpcName` can schedule tooltip lookups and populate its name cache
while building the list. This private path cannot guarantee zero internal
cache writes. Next! never edits RareScanner's filters, routes or marks.

In party instances, the zone option merges native floor maps from
`C_Map.GetMapGroupMembersInfo` with RareScanner's synthetic dungeon map IDs.
The latter are keyed by the instance map ID from `GetInstanceInfo`. The
crosswalk follows the installed RareScanner `Tables/DungeonMapsTables.lua`
and `Tables/ZoneTables.lua`. RareScanner's `RSEventHandler` also uses these
synthetic maps for Dungeon NPCs. Classic wings can share one instance map
ID, so their lists are combined and normal targeting range still applies.
XERJ returned no matches for the search entry and zone reader.

The RareScanner hotkeys share the native binding path used for ItemTree in
`UI.lua` and `Bindings.xml`. Both slots invoke the same secure click as the
bar button. Its state driver disables the action during combat, and the
button remains visible in its slot. The separate minimap overlay still uses
its own combat visibility driver. The XERJ reference corpus was unavailable,
so the existing local ItemTree binding served as the reference.

Before replacing the macro on a bar click, RareScanner uses
`Core.ValidCurrentTarget` to check that the current target is a living NPC
in the active list. A valid target suppresses that click's macro and leaves
the page cursor in place. XERJ located the shared target check in `Core.lua`.

## Spawn coordinates

[Forever 1.60.1.24](https://www.curseforge.com/wow/addons/rarescanner/files/10414050)
introduced area overlays. The presence of `RSOverlayMixin.SetInside` selects
this layout. Starting with the 1.9.16 preview, Next! respects the saved
integration setting again. It skips the Explorer entirely on this layout.
The new selection handler in `RSExplorerMixin.lua` builds an expensive contour
in `RSOverlayZone.GetZone` before an icon can be read.

### Area overlays and map pins in the 1.9.17 preview

The RareScanner menu determines which NPCs belong to a zone. In marked mode,
only the character's current `overlayActive` entries are eligible. The rare
button and Master use the same positions. Neither a map pin nor a previously
removed mark adds a name to either list.

1. When RareScanner draws a mark, `RSOverlayMixin:OnAcquired` receives the
   spawn coordinates. Single pins provide `pin.POI` and groups provide a
   child POI. Next! copies the coordinate strings so recycling a frame cannot
   change stored locations. It projects the deduplicated list outside combat.
   The list stays available for zone search after unmarking, even if the mark
   was removed before the next update. Removing a mark drops it from
   marked-only search on the next read.
2. Without a full list, QuestieDB's NPC ID supplies the points on the current
   map. A static world map pin adds one distinct position. In RareScanner
   Forever 1.60.1.24, `RSEntityPinMixin:OnAcquired` and
   `RSGroupPinMixin:OnAcquired` both call `RSPinMixin.OnAcquired`.
   Next! observes that shared call. It reads each member of `POIs` using
   its own map and coordinates. It skips guide pins, custom points,
   containers, events and discovered icons whose coordinates can come from
   the last sighting (`RSNpcPOI.GetNpcPOI`). If the mixin is unavailable,
   QuestieDB and observed overlays can still provide coordinates.
3. A last sighting on the same native map is a fallback. NPCs with no
   position remain searchable by name. No coordinate path adds a name to
   the quest resolver.

The two in-memory stores are keyed by UI map and NPC ID. They retain up to
1,024 ordinary pins and 512 overlay lists, evicting the oldest insertion in
each store independently. An overlay exceeding 512 entries falls back to a
pin or a previous valid list. Logging out or reloading the UI clears both.
The settings database contains no new coordinate data.

Pins only invalidate the affected location. The next search combines changes
from a redraw using the existing catalogue and its original deadline. Repeated
identical pins leave the cached result intact. The normal 60-second cache
retains QuestieDB projections independently of the merged points, so opening
the map avoids projecting the same QuestieDB spawns again. A provider change
resets these projections. The hooks perform no player position reads, menu
generation, map projections or protected frame writes. Next! never calls
`ShowOverlay` or drives the area Explorer. RareScanner itself still renders
a mark requested by the player.

### Icon layouts and catalogue refresh

On older icon layouts the button reads markers through
`RSExplorerRareList:OnElementSelectionChanged` on a local drawing surface.
In both packages reviewed for #101 the handler enters the
loot path after drawing the icons. `RSCollectionsDB.GetItemGroups` can create
a default item group. The adapter stops at `lootItemsPool:ReleaseAll`, before
that call. Only a private completion token is accepted as an intentional stop.
A provider exception or failed projection discards all points from that read.
A successful selection with no points can be reused for the normal 60-second
cache window. A missing map art ID is a simulated readiness case, with no
confirmed live reproduction.

The zone catalogue refreshes every 15 seconds. Only pending or failed spawn
reads rejoin the queue after three seconds on the existing out-of-combat poll
or click. Each batch processes at most eight rows. A zone change, combat or
disabling the integration stops queued work. Overlay coordinates and the last
sighting remain usable until verified spawns replace the sighting. Synthetic
maps retain QuestieDB distance or alphabetical ordering. Run `/qt debug` to see
a current adapter failure at most once per 30 seconds. An empty zone produces
no diagnostic.

Marked rares use a shared limit of eight uncached spawn reads per batch,
including reads of a mark's last known map. This also applies when the
zone menu fails. Names and existing sightings remain available during the
lookup. Each continuation checks the player map, settings, provider, combat
and current overlays. In the ten-mark simulation with two maps, twenty
lookups ran in batches of eight, eight and four.

For #101 the local Lua 5.1 simulation used Forever 1.60.1.20 menu and Explorer
functions, NPC and map tables, prefilled names and mocked client services.
With the map simulated closed and open, Westfall returned eight names and
513 markers. Moving from (45.8, 18.2) to (36.4, 86.6) changed first priority
from Master Digger to Slark. The Deadmines returned Miner Johnson and explicit
marking selected Vultros in Westfall. Repeat in the Forever client with the
map initially closed, then open it, change zones and test a marked rare with
zone search off. Check cold name resolution, ordering after movement, combat
resumption and that no default loot group appears.

Reading overlay data adds no player position samples. After any
movement, the standalone rare button starts at the top even if the ranking
hasn't changed. Stationary clicks continue with the next macro page. Both
the RareScanner button and the shared click path use the position sampler.
XERJ located the shared click path in `QuestTargets/Core.lua` and the
distance sorting in `QuestTargets/Proximity.lua`.
