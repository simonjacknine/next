# WoW-Pro leveling targets on WoW Forever

Enable **Search all modules** and **Follow WoW-Pro targets** under **Buttons & Bar > Modules**. Both default to enabled. Install QuestieDB separately. Next! uses the game client's NPC names even if the Next! interface uses another language.

[WoW-Pro v2026.12.10.A](https://www.curseforge.com/wow/addons/wow-pro/files/10200426) exposes the first non-sticky row through `ActiveStepIndex()` in `WoWPro_Events.lua`. Next! checks the guide and step state used by `WoWPro_RowUpdate.lua` on each master refresh and before a press outside combat. The step tables are version-dependent. `WoWPro_Parser.lua` replaces them during guide changes.

- Pickup and turn-in steps can supply friendly NPCs. Kill, completion and loot steps can supply mobs. The target must match a QuestieDB name. For English guide names, Next! also checks the quest's NPCs and item drops by their original name and reads the localized name from the matching NPC ID.
- Travel, skipped or completed steps, macros, emotes and unknown names leave the regular search in place. WoW-Pro's controls and bindings remain independent.
- In combat WoW keeps the last prepared commands. Next! refreshes them after combat.

## Failed guide reads

If a WoW-Pro call fails, Next! drops the old guide target, keeps other target sources and omits WoW-Pro from the active modules in the Master tooltip. The setting stays available so the next normal read can recover. Use `/qt debug` or copy diagnostics to identify the failing operation. Neither action runs the failing call again.

An empty step, travel, a skipped quest or no matching QuestieDB name is a normal fallback. The adapter tracks only its latest read in memory and discards the original error text. See the [feedback format](feedback-qr.md#wow-pro-reads).

## In-game checks

1. On English and German clients, load the Alliance 19–25 guide in Westfall. Check **The Coastal Menace** (104) with Old Murk-Eye nearby. Try the master button, its hotkey and the Next! action-bar macro. A sticky row above the step should have no effect.
2. Verify a friendly quest NPC, such as Watcher Ladimore (229) or Courier Hammerfall (1019). On German clients expect Behüterin Ladimore or Kurier Hammerfall. Test with target marking on and off.
3. Skip or complete the step, switch guides and visit a travel step. Check that old guide names disappear. Disable **Follow WoW-Pro targets** and verify regular quest targeting.
4. Change steps in combat, then leave combat. Check for blocked actions and confirm the next press uses the new step. Repeat after a reload and with WoW-Pro disabled.
