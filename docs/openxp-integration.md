# OpenXP targets on WoW Forever

Install [OpenXP 2.1.3 or later](https://github.com/mjared123/OpenXP/releases/tag/v2.1.3). Under **Buttons & Bar > Modules**, keep **Search all modules** and **Follow OpenXP targets** enabled. Both default to on. Other enabled guides can contribute targets to the same search.

The master button, its hotkey and the Next! action-bar macro use [OpenXP.API version 2](https://github.com/mjared123/OpenXP/blob/v2.1.3/OpenXP/Core/API.lua#L87-L115). `GetTargets()` provides names and an enemy flag in OpenXP's nearest-first order. QuestieDB is optional. When available, Next! looks up NPC IDs by name for its usual distance ranking across sources. The API does not provide NPC IDs.

`RegisterCallback` reports guide loads, step changes and objective updates. Next! also reads the list on its regular refresh and before a press outside combat. Pausing, unloading a guide or switching to a step without targets removes that guide's contribution. Combat keeps the last prepared commands until lockdown ends. The integration leaves OpenXP's arrow, targets list and keybindings unchanged.

## In-game checks

1. On Forever, load a kill step and compare OpenXP's targets with the Next! master search. Try the button, hotkey and action-bar macro with the mob nearby.
2. Advance to a quest giver or turn-in NPC. Verify that a press can target the friendly NPC and the previous mob is gone unless another active source still needs it.
3. Switch to a travel step, pause the guide and unload it. Check the regular quest fallback. Change steps manually and confirm the search updates without a reload.
4. Toggle **Follow OpenXP targets** while a second guide is active. Check that the other guide still works. Disable **Search all modules** to test the quest-only search.
5. Change steps in combat. After combat, confirm the new target and check for blocked actions. Repeat after a reload and with OpenXP disabled.
