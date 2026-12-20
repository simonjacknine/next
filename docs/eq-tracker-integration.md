# Quest focus in EQ Objective Tracker

[EQ Objective Tracker 2.39.0](https://www.curseforge.com/wow/addons/eq-objective-tracker/files/10400174) exposes its menu registry in `Core/API.lua`. Next! registers one quest action through `AddMenuItem`. The ID stays the same when the language changes. The menu and its click handler both check the live quest log and the targets available to the focused quest hotkey.

Next! keeps the player's explicit menu choice independent of EQ's row selection. On clients with Blizzard super-tracking, Next! already handles changes to the tracked quest. Subscribing to `AddFocusListener` would create a second source of focus changes and could undo a manual choice. The existing Target Picker launchers remain available, so this integration leaves the EQ header unchanged.

## In-game checks

1. On Forever, bind **Target focused quest** and track two quests with different nearby mobs. Select an unrelated unit.
2. Right-click a quest in EQ and choose **Next! – Toggle quest focus**. Check the focus mark in Next! and confirm your selected unit stays unchanged. Press the hotkey and verify the quest target. Repeat for the other quest, then toggle it off.
3. Remove a focused quest. Its mark and hotkey target should clear. Check that the master button still searches the remaining quests. Check a ready quest with a known turn-in NPC.
4. Try the menu in combat and after combat. Check unrelated rows, the Blizzard tracker fallback and a session without EQ. After a reload, check that each eligible quest has exactly one entry.
5. Repeat on Retail, Classic Era and TBC with a compatible EQ build. Where Blizzard super-tracking is available, a new tracked quest should update the focus once.
