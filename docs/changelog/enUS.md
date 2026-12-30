# Next – Patch Notes

Player-facing changes, newest version first. Historical installation notes apply to the version listed.

## 2.0.0 – Preview

### Next! 2.0
- Install and enable **Next!** and **Next! Connect** together. For other addons, choose only the **Next! for …** plugins you use.
- The welcome window appears once per account. Use **/qt 2.0** to see your installed addons and which optional plugins are missing.
- Missed the **2.0 announcement**? You can read it in the welcome window.

### Settings
- In **gamepad mode**, use **sliders** to change options. This avoids opening a menu that could block input.

### Privacy
- Closing **Copy diagnostics** clears the report from the window. Marking options now explain what your group can see.

## 1.9.22 – Dec 28, 2026

### Target search
- If a search misses a quest or guide target, the **Master button**, its keybind and the **Next! macro** try it again when its nameplate appears. They keep working through the other targets as you move.

## 1.9.21 – Dec 27, 2026

### Target search
- If a search misses while you’re moving, Next! tries more quest and guide targets on your next press. The **Master button**, its keybind and the **Next! macro** share your progress even when **My Targets** adds no names.

### WoW Forever
- If **QuestieDB** is missing, Next! shows its own notice when you log in. In **gamepad mode**, the notice closes as soon as you start moving.

## 1.9.20 – Dec 24, 2026

### My Targets
- When you include **My Targets** in your search, you can select saved friendly NPCs again with the **Master button**, its keybind or the **Next! macro**.
- If one press can’t cover the whole list, the **Master button** gives quest targets priority over saved targets. To search only your saved targets, enable the **My Targets** button under **Buttons & Bar**.
- If a search misses while you’re moving, the next press continues through the remaining names in long lists.

## 1.9.19 – Dec 23, 2026

### Target picker
- **New – Directions in WoW Forever.** With **Shortest Path Forever** and **QuestieDB** enabled, **Shift + left-click** a quest target or a name in **My Targets** outside combat. You’ll get directions to the nearest known spawn, even across continents if there’s only one. The tooltip shows both click actions.
- **New – Opening direction.** Open the picker **below** a horizontal bar. For vertical bars, choose **left** or **right**, or let Next! pick the side with more room. The **arrow** moves to the opening side of the button, even when the picker switches sides near the screen edge. This also works with **Bartender4**.
- You can now save and select friendly NPCs in **My Targets** without attacking them.
- When the **target picker** is closed, moving only updates the target order. Waypoint changes no longer trigger a quest log scan if the focused quest stays the same.

### Questie
- **Next! icons** stay beside their quests as you move the Questie tracker. When you drag the frame to make it smaller, icons disappear as soon as they no longer fit.

## 1.9.18 – Dec 22, 2026

### Questie
- **Next! icons** match the size of Questie’s buttons and move with each quest as you scroll. When you shrink or hide the tracker, icons that no longer fit disappear immediately.

### Feedback
- **Copy diagnostics** selects the text for the feedback form. Press **Ctrl+C** or **Cmd+C** to copy it. Choose **Full report** for support.

## 1.9.17 – Dec 21, 2026

### RareScanner
- On WoW Forever, **zone search** now uses RareScanner icons on the world map to help Next! target nearby rares first.
- Removing a mark immediately takes that rare out of marked-only searches. Zone search remembers its known locations until you log out or reload your UI.

### WoW-Pro
- If Next! can’t read your current guide step, the **master button** temporarily stops listing WoW-Pro as active.

## 1.9.16 – Dec 20, 2026

### RareScanner
- **Rare targeting** works again with RareScanner 1.60.1.24 on WoW Forever. Next! uses marked locations and QuestieDB to rank targets by distance without drawing spawn areas when you change zones. Your saved setting applies again.

### WoW-Pro
- **New – WoW Forever.** The master button, its hotkey and the Next! macro include the active leveling target when QuestieDB recognizes it. You can turn off **Follow WoW-Pro targets** under Modules.

### OpenXP
- **New – WoW Forever.** The master button, its hotkey and the Next! macro now include targets from OpenXP 2.1.3 or later. Pausing the guide removes its targets. You can turn off **Follow OpenXP targets** under Modules.

### Patch Notes
- **New** – Click the question below the latest release to find out where to read updates for other add-ons.

## 1.9.15 – Dec 19, 2026

### RareScanner
- In WoW Forever, Next! temporarily turns off and locks **Enable rare targeting** when RareScanner uses the spawn area display introduced in 1.60.1.24. This helps prevent freezes when changing zones. Your preference is preserved.

## 1.9.14 – Dec 19, 2026

### Performance
- Next! recalculates fewer targets when you change zones or subzones. When QuestieDB lacks spawn locations, Next! retries only the affected NPCs.

## 1.9.13 – Dec 16, 2026

### WoW Forever 1.60.1.71427
- Update **QuestieDB** separately to **1.1.15** so Next! can show both corrected objectives for **The State of the Mines** (quest 92745).

## 1.9.12 – Dec 16, 2026

### Macros
- The **Next! macro** on your action bar no longer uses **/run**. You can use it without accepting Blizzard’s script warning.

## 1.9.11 – Dec 15, 2026

### Gamepad · WoW Forever
- With a gamepad, the **Next! macro** can again target quest NPCs you’re facing even when their nameplates are hidden.

## 1.9.10 – Dec 15, 2026

### Gamepad · WoW Forever
- **New** – The **Next! intro** now supports gamepads. Run **/qt intro** and Mrrml will show you how to use Next! with a button or macro and open the target picker.

### Macros
- Out of combat, the **Next! macro**, master button and its keybind check targets in the same order. If a search misses, you can switch between all three and pick up where you left off.

## 1.9.9 – Dec 14, 2026

### Macros
- **Next!** macros keep updating their targets if WoW briefly loses track of a macro by name after an edit.
- Using **/qt macro off** followed by **/qt macro** restores targeting even if WoW confirms the change late and your target stays the same.

### Targeting
- When area names are missing, possible local quest targets stay in the search. Next! checks again and removes confirmed out-of-area targets from local searches.

### Addon Gazette
- In **Addon Gazette 1.1.1**, you can filter Next! patch notes by the new categories. Newly imported entries show the correct release date in every language.

## 1.9.8 – Dec 13, 2026

### Macros
- **My Targets**, **ItemTree** and **Next! Rares** keep their macros up to date even when WoW takes longer to confirm a change. After a miss, the search continues past names that are too long to fit.
- **Reset macros** now lists created macros and macros awaiting confirmation separately in chat.

### Targeting
- If a quest takes time to load, its **focus**, learned names and last known targets are preserved.
- After you change zones, targets elsewhere stay in the overview and out of local searches. Next! retries missing location data.
- **ItemTree** recognizes duplicate names even when accented or Cyrillic letters differ in case.

### Quest Tracker
- A **quest tracker integration** error no longer interrupts macro updates.
- Next! does less work on hidden lists and nameplates while you move or the quest log stays unchanged.

### Patch Notes
- Drag the **Patch Notes** window by its title bar. It stays open when you close Options. Click **X** to close the notes.

## 1.9.7 – Dec 12, 2026

### Macros
- **New – Target picker macro.** Use **/qt picker** to open the list outside combat. In combat, use the **Open target picker** hotkey.
- After **/reload**, Next! updates your existing **action bar macro** even if WoW takes longer to load the macro data. If WoW takes time to show the new text, the macro still updates as your quests change.

### Targeting
- With long lists, **My Targets** no longer pushes quest targets out of the Master button’s first search. A turn-in NPC found during that search stays selected.
- When searching quests and personal targets together, the Master button continues where it left off after short moves if the order stays the same. Duplicate names no longer change quest priority.

### RareScanner
- **Zone search** retries missing spawn locations after a few seconds. If the zone list fails to load, you can still target manually marked rares.
- You can select **marked rares** immediately while Next! loads their spawn locations in small batches.

### Quest Tracker
- When your focused quest is ready to turn in, **Target focused quest** now targets its turn-in NPC if Next! can identify it, even without the Queston Forever integration.
- Choosing hotkeys only or the macro in **/qt intro** now leaves your **quest tracker button** settings unchanged.

### Controls and diagnostics
- The **target bar** keeps its last position if the interface is still loading when you stop dragging it.
- The **target picker** can now close after combat if Next! confirms that the same target is still eligible. You can also exit the tutorial before the picker opens.
- Next! warns you when a **controller button** is inactive after assignment. Use **/qt debug** to check the picker and Master bindings.
- The experimental **/qt macro position** command no longer listens for keyboard input.
- **Copy diagnostics** distinguishes disabled trackers from buttons hidden during combat. Local error reports expire after seven days or when the WoW build changes.
- **New – Addon Gazette 1.0.** The archive shows patch notes in the language you chose for Next! You can filter changes by type starting with 1.9.7.

## 1.9.6 – Dec 11, 2026

### Macros
- **Reset macros** lists newly created macros in chat.
- Next! waits to update its macros while the **macro window** is open, so you can keep editing your draft. Manual macro actions now remind you to close the editor first.
- If all **character macro slots** are full, Next! resumes setup when a slot opens. A WoW dialog shows where to create missing macros in Next! settings. The **My Targets** macro is created when you save your first target.
- When space is limited, **Reset macros** shows how many more character macro slots to free.

### Target picker
- The **Next! macro arrow** on Blizzard action bars hides during combat and returns to the current macro slot afterward. The target picker keybind still works in combat.

### Quest Tracker
- Explicitly enabled **quest tracker integrations** show their compasses in **Hotkey only** mode.
- **Questie tracker compasses** hide during combat. After combat, they reappear beside the quests currently shown.

### Login
- Next! reads the quest log after login. During first-time setup, the **Master Button** stays hidden until you choose a display option in the tutorial or dismiss the invitation.

### Target bar and quest window
- The **bar lock** checks the cursor only while Shift is held. The **quest window** checks it only while visible with transparency enabled.

## 1.9.5 – Dec 11, 2026

### Macros
- At login and after switching characters, Next! waits for WoW to report both world entry and the loading of Blizzard settings before writing its **character macros**.

### Compatibility
- Next! supports **QuestieDB 1.1.13**. You can continue using an older compatible version.

## 1.9.4 – Dec 9, 2026

### Languages
- **New – Seven additional languages.** Next! is now available in **Brazilian Portuguese, Italian, Korean, Japanese, Traditional Chinese (Taiwan), Russian and Latin American Spanish**. Next! uses your WoW language by default. Change it under **Settings → General → Language**.

### Action Bar Macro
- The **Target Picker arrow** now also appears on the **Next!** macro on **Bartender4** action bars.

## 1.9.3 – Dec 7, 2026

### Action Bar Macro
- A previously used **Next!** macro is available again in **/qt intro** without a reset. It stays in the same action bar slot.

### Queston Forever
- **New – Queston Forever integration.** With Queston Forever 0.9.11 or later, both tracker layouts show a compass beside supported quests. Left-click to target the mob or turn-in NPC, right-click to focus the quest. The compass hides in combat.

### Settings
- **New – Shared character settings.** Next! shares preferences across characters on the same WoW account and client. After updating, choose which character’s settings to use, or come back with **/qt share**. **My Targets**, character macros and keybindings keep their existing assignments.

### My Targets
- **New – Bulk target import.** Under **Add to My Targets by name → Add list**, paste one mob name per line. New names are appended in the order entered.
- **New – Mob name suggestions.** When you type a single mob name, **My Targets** suggests up to five names from QuestieDB that start with your text, in alphabetical order. Click a suggestion to fill in the name.
- **New – Saved targets in the tooltip.** The **My Targets** button tooltip lists your saved mobs.

### Feedback
- **New – Copy Diagnostics.** Choose **Copy diagnostics** to copy versions, settings and targeting state for a bug report.
- **Copy Diagnostics** uses a WoW-compatible format so all fields survive copying.

### Target Tracker
- **All Targets** shows **My Targets** first, followed by the current zone and the other zones. The bulk import instructions stay visible.

## 1.9.2 – Dec 7, 2026

### RareScanner
- **Scan all rares in zone** fills the Rare button’s list again with RareScanner Forever 1.60.1.18, even when the world map is closed.

## 1.9.1 – Dec 4, 2026

### Target Picker
- **New – Target Picker.** Open it at your cursor with a keybind, or click the three gold chevrons on the master button or the **Next!** macro on a Blizzard action bar.
- Click a quest in your area to target a matching mob. Expand a quest to pick an individual mob, search by name, or turn on **Include other areas**.
- The list updates outside combat. It closes on a valid target and stays open if there is no match or another player has tagged the mob. In combat you can select targets from the prepared page. Search, editing, page changes and automatic closing resume after combat.
- Under **Buttons & Bar → Target picker**, you can turn off either arrow or outside-click dismissal independently. All three options are on by default.
- **Fixed.** The Quest Log exclamation mark is visible again on WoW Forever. The macro arrow also appears if WoW loads an earlier version of the Next! macro at login.

### My Targets
- **New – Personal target list.** Save mobs by name, with the gold plus, or with a keybind for your current target. Click the red × to remove an entry. **Search all modules** includes the list by default.
- **New – Target button and macro.** Use the optional button or the **My Targets** character macro to target saved mobs. **Target Markers → My Targets** uses your preferred raid marker by default.

### Classic Target Tracker
- **New – Nearby quest filter.** Click the tracking icon to show only nearby quest targets. Quest progress appears on the right of each row. **Collapse/expand all** also includes **My Targets**.

### Next! Intro
- **New – Target Picker practice quests.** Type **/qt intro** to practice picking a target with Mrrml, then try a raid marker or, on supported clients, a ping. Only the **Master button** route shows the default buttons for your active modules.

### Targeting bar
- **New – Three divider styles.** Choose **Compass rose** (default), **Brass pin** or **Bronze chain**. The original design is available as **Vanilla**.
- **Updated defaults.** Button spacing is **10 px**, and the background and bronze border are on. Dividers remain on by default. Your saved settings carry over.

### DaylightUI
- **New – DaylightUI integration.** On WoW Forever, DaylightUI 2.6.1 or later shows Next! compasses beside supported tracked quests. Left-click to target a mob or right-click to focus the quest. Find the integration under **Buttons & Bar**.

### WoW Forever
- **Fixed.** **Ping** now uses the native target ping on the Korean WoW Forever client.

## 1.9.0 – Dec 3, 2026

### Action Bar Macros
- **New on all supported WoW clients.** Next! creates the **Next!** master macro per character, plus **ItemTree Mobs** and **Next! Rares** for enabled ItemTree, RareScanner, or SilverDragon integrations. Drag the macros from **/macro** to your action bar.
- Restore your Next! macros under **Buttons & Bar → Display → Reset macros**.

### Next! Intro
- Mrrml shows you how to drag the new macro onto your action bar. Open **Next! Intro** with **/qt intro**.

### Adventure Guide Forever
- **New: Adventure Guide Forever support.** Enable **Search all modules** to include targets from the current guide step. Quest givers and turn-ins require QuestieDB for Forever.

### Target Tracker
- Find quests by mob name or show and hide **Target Tracker** with a keybind. Next! also follows the quest you focus in WoW’s tracker.

### Options and Display
- **Display** and **Modules** have their own sections. Clicking **Defaults** updates the open Next! options page immediately.

### EllesmereUI
- **EllesmereUI tracker:** Next target buttons now disappear immediately when you collapse quests or zones in the Custom Quest Tracker, instead of after a short delay.

### Retail
- Updated Retail compatibility for WoW 12.1.7.

## 1.8.7 – Nov 30, 2026

### Guidelime
- **New: Guidelime support on WoW Forever!** The master button and its hotkey now also search Guidelime’s active quest NPCs and mobs. Enable target buttons in Guidelime. The integration is available under **Buttons & Bar**.

### RareScanner
- **RareScanner on Retail and Classic.** The purple targeting button is now available automatically when RareScanner loads on Retail, Classic Era, Burning Crusade Classic, and Mists of Pandaria Classic. It searches marked rares or known rares in the zone.

### OneMoreQuest
- **New: OneMoreQuest support!** On WoW Forever, Next! adds a compass beside eligible quests in OneMoreQuest 0.17.0 or later. Left-click to target or right-click to focus the quest. Turn it off under **Buttons & Bar**. The buttons hide in combat.

## 1.8.6 – Nov 30, 2026

### Quest tracker
- **Group by zone** puts your current zone first. Use **−** to collapse all visible zones and **+** to expand them. Under **High contrast**, adjust the opacity behind quest text and zone headings.
- On Forever, the quest tracker uses the native search box and scrollbar. In transparency mode, search, filter and zone controls stay visible for two seconds after you move away, just like the eye icon. Quest targets use the master button’s compass.
- The quest list is titled **Next!**. Settings are next to the eye icon, and **Feedback** is in the options.
- The **quest list** counts mobs in the current zone and known mobs elsewhere separately. Hover over the quest to see the names of mobs outside the zone. A red warning appears when no mobs are known.

### Getting started
- **Next! Intro** asks whether you want a quick tour on first launch and when you type **/qt intro**. Choose **Yes, show me** to meet Mrrml.

- After Mrrml’s practice quest, try a **Raid Marker** or, on supported clients, a **Ping** on yourself. Your choice applies to the master button and quest list.

- Mrrml removes the practice marker at the end of the intro.

### Options
- New and changed options in WoW Forever glow with a **NEW** label. The AddOns list also highlights **Next** until you’ve seen the changes.

## 1.8.5 – Nov 28, 2026

### Getting started
- **Next Intro:** Mrrml helps new players get started with Next. In the addon options, go to **Next > General > Introduction > Start**, or type **/qt intro**.

## 1.8.4 – Nov 27, 2026

### SilverDragon
- **New: SilverDragon support!** The purple rare button and its hotkey target the rare you focus on SilverDragon’s world map. **Scan all rares in zone** is on by default and searches known rares in your current zone. RareScanner takes priority when both addons are available. The button appears automatically when either addon is available.

### Patch notes
- A dwarf and a murloc greet you with speech bubbles in the Patch Notes window.
- **Show new patch notes on startup** is off by default. You can enable it at the bottom of the Patch Notes window.

### Default settings
- **Automatic module activation:** When a compatible addon loads, Next enables its integration and shows its targeting buttons. Modules you turn off stay off.
- The quest window starts off. Module search, dividers, button tooltips and muting the target-clearing sound start on. Bar spacing is 0 px. The rare button uses Ping on supported clients.
- The **Defaults** button in Next’s options on Forever resets only Next options.

## 1.8.3 – Nov 26, 2026

### FlareUI
- **New: FlareUI support!** Enable **FlareUI integration** under **Buttons & Bar** to show a Next targeting button beside supported quests in FlareUI’s tracker. Left-click to target and right-click to focus the quest. Requires FlareUI 7.0.17 or later on Forever. Buttons hide in combat.

### Quest list
- **Quest buttons:** Clicking again keeps a living target for that quest selected. This applies to the Next quest list and the buttons in Questie, EllesmereUI and FlareUI.

### ItemTree
- The **ItemTree button** tooltip lists all currently imported mobs.

### Targeting bar
- **Targeting bar** tooltip titles now start with **Next**. The master button makes it clearer what it searches and how to move the bar.

## 1.8.2 – Nov 25, 2026

### Follow The Arrow
- **New: Follow The Arrow support!** Under **Buttons & Bar**, enable **Follow The Arrow guide targets**. The master button uses the current guide step’s targets from **FTA Target**, including without QuestieDB. Enable the macro in Follow The Arrow. The current Retail version of Follow The Arrow does not provide it.

Thanks to **EscapeKeyEscapee** for suggesting Follow The Arrow support!

### Polestar
- The **Master Button** tries the current Polestar target first when QuestieDB is absent and RestedXP provides no targets.
- If Polestar is your only guide addon, the missing QuestieDB popup no longer appears at login.
- The **Master Button** now includes creatures Polestar lists for collecting items or using a quest item.
- When you use Polestar without QuestieDB, the quest window shows how to enable Polestar targeting in Next.

### RareScanner
- The **RareScanner button** now respects **Show button tooltips**.
- With a single rare in the list, the purple button clears dead targets with every marking setting.
- **Zone search** loads spawn locations in small batches. Target names are available immediately.

### Performance
- Nameplate changes no longer reload the entire quest log. The targeting bar and tracker buttons do less work when targets and settings stay the same.

## 1.8.1 – Nov 24, 2026

### Addon name
- **Next** is the addon's name starting with version 1.8.1. Your settings and keybinds carry over when you update.

## 1.8.0 – Nov 24, 2026

### Massive Improvements
- **Combined targeting** — The master button searches the quest log and enabled RestedXP, Polestar, ItemTree and RareScanner sources together. Each click out of combat prioritizes targets with nearer known coordinates, including turn-in NPCs. The blue button searches only RestedXP guide targets.
- **Search all modules** appears under **Show master button** and is on by default. Turn it off to limit the master button to quest log targets.
- **RareScanner button** — Updates distance order even with a rare selected and checks nearby readable nameplates before the next macro page. Even while standing still, each click can retry the nearest rare when there is room for another name in the macro.

### Target markers
- **Marking per button:** Under **Target markers**, choose **Raid marker** or **No marking** for each targeting button. On WoW Forever and Retail, you can also choose **Ping**. WoW’s ping settings control whether you see pings in chat.

Thanks to **Caedis** for suggesting target pings!

### Options
- Native options are now grouped under **Quest Targets** and **Buttons & Bar**. Open **Patch Notes** or **Feedback** under **General**. Indented options become available when their parent feature is enabled and available.
- Enable **Show bar background** under **Appearance & Position** to add a dark WoW background behind the targeting bar. The bronze border is slightly thicker.

### Known Issues
- **Known issue on the German WoW Forever client** — Some NPCs have different names depending on their gender. QuestieDB supplies one name per NPC. If the in-game variant is missing, the master button may skip that NPC in name searches, as with “Diebin der Wüstenläufer”.

## 1.7.5 – Nov 22, 2026

### Polestar
- **Polestar guide targets:** On WoW Forever, with Polestar installed, enable the normally disabled **Buttons → Targeting bar → Follow Polestar guide targets** option. The master button searches named open goals in the displayed guide step; without targets it falls back to quest search. Changes apply after combat. If RestedXP is also enabled and available, it takes precedence.
- For collection goals, the master button also searches alternate NPC sources. Clicking again keeps a valid friendly NPC selected.

Thanks to **postblink** for the Polestar integration!

## 1.7.4 – Nov 21, 2026

### Quest list
- The **quest list** groups quests alphabetically by the zones in your quest log. Click a zone heading out of combat to collapse or expand it. Your choices are saved per character.

### Targeting bar
- **Lock button bar position** prevents accidental movement when right-dragging. Enable it under **Buttons → Targeting bar**, or hold **Shift** over the bar outside combat and click the lock in its top-left corner.

Thanks to **virtual_pip** for suggesting this on CurseForge!

### Patch Notes window
- Check **Don't show next Patch Notes** in the bottom-right corner to skip automatic opening after updates. Open **Options → AddOns → Quest Targets → Patch Notes** to read the notes or re-enable automatic opening.

### Feedback
- **Scanning instructions** appear above the QR code, and the copy instructions appear directly above the URL field.

## 1.7.3 – Nov 20, 2026

### Options
- Fixed an error in Blizzard's **Social settings**.

## 1.7.2 – Nov 19, 2026

### RareScanner
- **Nearest rares first:** The purple button orders marked rares and the zone list by distance to the nearest known RareScanner spawn point, so nearby rares are checked sooner.

### Targeting bar
- **Current position on every click:** Out of combat, targeting buttons read your position for distance-based searches only when you click or press a hotkey. If you've moved, the search starts at the top of the updated list. If you stay in place, further clicks check the next names.

## 1.7.1 – Nov 19, 2026

### RareScanner
- **Keep your target:** A living rare on the search list stays selected when you click the purple button again or press its hotkey.

### Targeting bar
- **Separate target searches:** The red master button looks for quest targets and adds targets from the active RestedXP guide step when enabled. The blue RestedXP, yellow ItemTree and purple RareScanner buttons each search their own list.

## 1.7.0 – Nov 19, 2026

### RareScanner
- **WoW Forever:** Targeting requires the RareScanner addon. It works out of combat and within WoW’s targeting range.
- **World map:** Left-click rare NPCs to mark them. Click the purple **RareScanner Button** on the targeting bar to search for all marked rares. The tooltip lists the targets.
- **RareScanner macro:** Depending on name length, the macro usually fits **2–4 rare mobs per click**. If the list has more rares, click again to check the next ones.
- **Show RareScanner Button:** You can hide the compass under **Buttons → Targeting bar**. It is shown by default and grayed out when it has no targets to search for. It stays visible in combat, with targeting disabled.
- **Target RareScanner rares:** Under **Hotkeys**, you can assign two keys to the purple button. Each key press searches like a left-click.
- **Search all rares in the zone:** Enable this under **Buttons → Targeting bar** to search for every rare NPC RareScanner lists in your current zone, including unmarked ones. The list updates as you change zones and includes rares in your current dungeon when RareScanner has data for it. Off by default.
- **Minimap:** Left-click a rare's RareScanner icon to look for that NPC. A **radar pulse** confirms the click. If the minimap handles the first click, click again to attempt targeting.

### Targeting bar
- **Targeting bar:** Under **Buttons → Targeting bar**, set **Button layout** to horizontal or vertical and **Button spacing** to 0–32 px. Turn on **Show bronze border** for one chamfered bronze frame around the entire bar inspired by FlareUI's unit frames. Defaults are horizontal, 4 px spacing and border off.
- **Show dividers:** Toggle the gold-to-silver dividers with star tips independently of the bronze border. The dividers rotate when the bar is vertical.
- **Modern quest compass:** The classic text button and its width, height and text options have been removed. If you used the classic button, the update switches it to the compass at your saved position. Adjust its size under **Buttons → Targeting bar → Button size**.

### Patch Notes window
- **Patch Notes:** On your first login with a new version, the history opens once per account and stays open until you close it. Find it under **Options → AddOns → Quest Targets → Patch Notes**. The notes follow your chosen addon language.

## 1.6.1 – Nov 15, 2026

### New
- **EllesmereUI:** Quest Targets adds buttons to the Custom Quest Tracker on Forever. Left-click to search for a target or right-click to focus the quest.
- **Feedback:** The dialog provides a QR code for the feedback form.

### Improved
- Assign mouse buttons, the mouse wheel, and key combinations as targeting shortcuts anywhere in the game window.
- Questie and EllesmereUI have separate spacing controls under **Buttons**.
- You can mute the sound that plays when a target is cleared.

## 1.6.0 – Nov 10, 2026

### New
- **ItemTree integration:** Install and enable ItemTree separately. Open an ingredient’s **Sources** view, expand **Show more** if needed, and click **Import mobs**. Quest Targets imports the mobs that drop that ingredient.
- **ItemTree targeting:** Enable the yellow compass under **Buttons → Show ItemTree button** or assign a key under **Hotkeys → Target ItemTree mobs**. If a click finds nothing, click again to check more names.
- **Action bar macro:** When possible, importing creates the character macro **ItemTree Mobs**. Drag it from the macro window to your action bar. The targeting button and its hotkey work without a free macro slot.
- The **targeting bar** holds the red Master button, the blue RestedXP button, and the yellow ItemTree button.

### Improved
- Move and resize the three buttons together, and choose which ones to show.
- ItemTree searches prioritize targets in your zone and use known spawn points when available.

## 1.5.1 – Nov 3, 2026

### New
- Drag the **bottom-right corner** to resize the quest window. Its size and position are saved.
- Turn off Questie’s target buttons or adjust their spacing.

### Improved
- The **minimap button** works better with addons that collect minimap buttons.
- The options show the installed version. New settings use the compass as the Master button.

## 1.5.0 – Nov 3, 2026

### Improved
- One download supports Classic Era, Burning Crusade Classic, Mists of Pandaria Classic, Forever, and Retail.
- Quest Targets selects the quest data for your client. Install QuestieDB separately on clients that need it.

## 1.4.2 – Nov 3, 2026

### Improved
- **QuestieDB** is a separate download and can be updated on its own. Retail does not require it.

## 1.4.1 – Nov 2, 2026

### Improved
- Master and Focus now have both slots in WoW’s keybindings menu. Quest Targets asks before replacing a key that is already assigned.
- Quest Targets appears in AddOn options immediately after login. Controls for the other button style are grayed out.

### Fixed
- Changes and cleared bindings in WoW’s keybindings menu persist after reloading.
- Right-click opens the quest log only out of combat. Map and target matching is more reliable.

## 1.4.0 – Oct 30, 2026

### New
- Master and Focus each have two binding slots for keyboard keys and supported controllers.

### Improved
- Change or clear one binding while keeping the other. Press Escape to cancel assignment.

## 1.3.0 – Oct 29, 2026

### Improved
- Version 1.3.0 publishes the Master button positioning controls and QuestieDB 1.0.9 together as introduced in 1.2.9.

## 1.2.9 – Oct 28, 2026

### New
- **Move master button** adds a drag handle in Settings. Choose Done to save, press Escape to cancel, or choose Reset position to preview the default.

### Improved
- Classic and Forever packages included the matching QuestieDB 1.0.9 for each client.

## 1.2.8 – Oct 16, 2026

### Fixed
- Bundling QuestieDB 1.0.6 restored compatibility with Questie 12.1.0.

## 1.2.7 – Oct 15, 2026

### New
- Use **/qt debug** to see details about the last target search.

### Fixed
- WoW’s **action bar** stays usable after changing the addon options.

## 1.2.6 – Oct 12, 2026

### Fixed
- The Master and RestedXP buttons keep working when the list of quest targets shrinks or becomes empty during a guide step.

## 1.2.5 – Oct 9, 2026

### New
- Right-click a quest icon in Quest Targets or Questie to focus it. A separate hotkey searches only for targets for that quest.
- Compact native options let you edit the Master button text directly.

### Improved
- Questie’s target buttons appear automatically. RestedXP uses the remaining targets in the active guide step.
- The quest window, scrolling, and dragging are more reliable. Finished objectives are removed from searches.

## 1.2.4 – Oct 4, 2026

### Improved
- If RestedXP has no matching target, the search can fall back to open quests.
- Repeated clicks keep a valid target selected while no matching alternative is visible.

## 1.2.3 – Oct 3, 2026

### New
- RestedXP can look for explicitly named quest givers before you accept their quests.
- Added support for Burning Crusade Classic and Mists of Pandaria Classic.

### Improved
- Quest Targets appears under Quests in the AddOn list. Questie’s target buttons show the compass on Classic Era.

## 1.2.2 – Oct 3, 2026

### New
- The optional RestedXP integration searches the current guide step. A Quest Targets button appears beside RestedXP.

## 1.2.1 – Oct 2, 2026

### New
- An optional target button appears next to each quest in Questie’s tracker.

### Improved
- Updated support for the Forever interface, adjusted Master button sizing, and added a native border to the minimap button.
- In the transparent quest window, hovering shows the drag handle and the toggle. Settings and Feedback appear side by side.

## 1.2.0 – Sep 30, 2026

### New
- **Retail 12.1** is supported. Quest Targets reads the live quest log and visible nameplates without QuestieDB.

### Fixed
- If the quest log cannot be read, the window shows a message instead of an apparently empty list.

## 1.1.0 – Sep 28, 2026

### New
- **Transparent mode** shows only the quest list. Use the eye icon to toggle the view. The icon fades after a moment.

### Improved
- The close button and scrollbar fit the new layout.

## 1.0.22 – Sep 28, 2026

### Improved
- Updated QuestieDB integration. The public addon download still used the appropriate separately installed provider.

## 1.0.16 – Sep 27, 2026

### New
- The **Feedback button** opens a copyable link for bug reports and suggestions. No GitHub account is needed.

## 1.0.15 – Sep 27, 2026

### Improved
- **Mouse wheel scrolling and a scrollbar** replace the page arrows. Resize the quest window with a slider in Settings.
- Tooltips are simpler, hotkeys have their own section, and text is updated in all six languages.

## 1.0.13 – Sep 25, 2026

### Improved
- If QuestieDB is missing, the message points to the right package for Classic Era or Forever. Select the link in the dialog to copy it.

## 1.0.12 – Sep 25, 2026

### New
- Added **WoW Classic Era** 1.15.9 support alongside the Forever beta.

### Fixed
- Classic quest reading, tracking, completion, and right-click access to the quest log work correctly. Classic spawn coordinates are preserved.

## 1.0.11 – Sep 25, 2026

### New
- First documented Forever beta version. A button per quest and a **Master button** search for active quest mobs or NPCs ready for turn-in.
- QuestieDB adds kill quest targets, shared kill targets, and enemies that drop required items. Readable nameplates can provide more matching targets.
- The quest list shows progress, filters tracked quests, and opens the quest log with a right-click. /qt toggles the window.
- Configure target marking, hotkeys, tooltips, and six languages in the WoW options.
- The quest compass appears on the minimap and can serve as a movable Master button. The classic button supports custom text.
