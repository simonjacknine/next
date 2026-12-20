# Next

Quest-targeting addon for **WoW Classic Era 1.15.9 (Interface 11509)**, **Burning Crusade Classic 2.5.6 (20506)**, **Mists of Pandaria Classic 5.5.4 (50504)**, **WoW Forever 1.60.1 (16001)**, and **Retail 12.1.7 (120107)**.

- **Next quest target.**
- **Next RestedXP guide target.**
- **Next mob to farm with ItemTree.**
- **Next rare in range with RareScanner.**

**Your next target, one button away.**

**[Download the latest release](https://github.com/simonjacknine/next/releases/latest)**

The master button can also target the current guide step from Follow The Arrow.
Enable **Follow The Arrow guide targets** under **Buttons & Bar** and keep the
**FTA Target** macro enabled in Follow The Arrow. The current Retail edition
of Follow The Arrow does not provide that macro.

## Installation

Starting with 1.8.1, download `Next-<version>.zip` for any supported client: Retail, Classic,
TBC, Mists, or Forever. The same ZIP works on all five and contains only `QuestTargets/`. Close WoW and replace
`Interface/AddOns/QuestTargets` with the folder from the ZIP.

For Classic Era, Burning Crusade Classic, Mists of Pandaria Classic, and Forever,
install and enable **QuestieDB** separately from
[CurseForge](https://www.curseforge.com/wow/addons/questiedb) or the
[official QuestieDB releases](https://github.com/Questie/QuestieDB/releases/).
Choose the version for your client. QuestieDB is no longer included in Next.
If QuestieDB is already installed, keep it and update it separately.
QuestieDB supplies data only; keep the full Questie addon enabled to use its tracker.

Retail needs no QuestieDB and reads objectives from the Retail quest log. Mob names
come from readable quest text and visible nameplates. Item sources and turn-in NPCs
without names in the quest text are not inferred on Retail.

## Features

The [patch notes](CHANGELOG.md) follow the selected addon's language and open
once on the first login with a new version. Open them again under
**Options → AddOns → Next → Patch Notes**.

Release maintainers: [Set up automatic CurseForge publishing](docs/curseforge-publishing.md).

Next also appears under **Options → Keybindings → Next**.
The master, focused quest, ItemTree and RareScanner actions support two binding slots each.
Native changes, including clearing a focused-quest binding, are kept across
refreshes and reloads. In the addon's own Hotkeys section, assigning an occupied
keyboard/controller key requires confirmation before replacing its old action.

On **WoW Forever**, enable the native gamepad interface and run `/qt intro`.
Mrrml helps you bind Next! directly or put its macro in any free, assignable
gamepad action slot. Press the slot's button, such as **D-pad left**, on
its own or while holding one or both triggers. For a shortcut such as **LB + A**
that has no slot of its own, Mrrml shows the proposed slot and asks you to confirm.

In **Next! → Keybindings**, choose either field for an action, press a button
or combination and confirm it. To remove an existing shortcut, choose **Clear**
when prompted. These gamepad shortcuts apply to the current character outside
combat and preserve your keyboard bindings. You can give the **target picker**
a separate button. Menus and the picker keep their own controls.
Use the D-pad up and down to select a row and change pages, left and right
to switch lists, and the face buttons shown on screen to expand a quest,
target or close. During combat, you can select targets on the prepared page.

- One target button per quest and a master button for active objectives.
- The master button combines quest mobs, ready turn-ins and targets from enabled modules. Targets with nearer known coordinates come first.
- The master button, its keybind and the managed **Next!** macro share one search. Outside combat, each press checks the current order. After a miss, any of the three can continue the search. In combat, WoW uses the last prepared commands. Close the macro editor to allow updates.
- Name targeting and nearby nameplate detection.
- Configurable target markers, hotkeys, and tooltips.
- Compact native addon settings in every supported client, with a minimap button and a resizable, movable compass button bar.
- Quest-specific target buttons appear automatically beside quest rows in Questie's tracker when Questie is installed and enabled. They hide in combat and return beside the current rows when combat ends.
- Right-click a quest icon in the Target Tracker to focus it, or focus it in WoW’s tracker on clients that support native quest focus. The **Target focused quest** hotkey searches only that quest.
- **[EQ Objective Tracker](docs/eq-tracker-integration.md)** adds **Next! – Toggle quest focus** to the right-click menu for quests with a target. Choose it outside combat, then press **Target focused quest**. Choose it again to clear the focus.
- **[OpenXP on WoW Forever](docs/openxp-integration.md)** adds the current step’s mobs and NPCs to the master search with OpenXP 2.1.3 or later. QuestieDB is optional. Pause the guide or turn off **Buttons & Bar > Modules > Follow OpenXP targets** to exclude them.
- **[WoW-Pro on WoW Forever](docs/wow-pro-integration.md)** adds the first non-sticky leveling step’s named NPC or mob to the master search when QuestieDB can identify it. Use **Buttons & Bar > Modules > Follow WoW-Pro targets** to turn this off. Travel steps, emotes and custom macros do not supply targets.
- **RestedXP:** In **Buttons & Bar > Modules**, enable **Follow RestedXP guide target** and **Search all modules** to include active guide targets in the master search. The separate **Target RestedXP guide objective** hotkey searches only the guide’s targets.
- **RareScanner:** Mark a rare on the world map, then use the purple compass or its hotkeys to search marked rares. Enable **Scan all rares in zone** under **Buttons & Bar > Modules** to include unmarked rares. On WoW Forever, click a rare icon on the minimap to look for that rare directly.
- **Polestar on WoW Forever:** Enable **Follow Polestar guide targets** under **Buttons & Bar > Modules** to use the main compass for named, open goals in the displayed Polestar step. Secure updates wait until combat ends.
- **Guidelime on WoW Forever:** Enable **Follow Guidelime guide targets** under **Buttons & Bar > Modules** to include active NPC targets in the master search. Enable the target buttons in Guidelime.
- Bind **Open target picker** under **Hotkeys** to open the list at the cursor, even with the Next bar and tracker hidden. The triple gold chevron on the master button opens the same list.
- To open the picker from an action bar outside combat, put `/qt picker` in a separate macro. Keep the existing **Next!** macro for targeting. During combat, use the **Open target picker** hotkey for the prepared page.
- If a controller key appears assigned but does nothing, run `/qt debug` before and after pressing it. The [GamePad checks](docs/issues/108-gamepad-picker.md) explain how to read the binding and click counts.
- Click a quest to search its targets once, expand it to select an individual mob, or open **My Targets** for saved names. Outside combat the list updates while open and closes when a selection finds an eligible mob. A miss or a mob reserved for other players keeps it open. Click the quest again to try another available mob. Use the red × at the right edge of a saved target’s row to remove it. Hover over an icon for its tooltip. During combat you can select a target from the prepared page. The picker closes after combat if the confirmed mob is still your target and eligible.
- Under **Buttons & Bar → Target picker**, the master arrow and the **Next!** macro arrow on standard action bars are both on by default. You can hide either arrow or turn off outside-click dismissal. The macro arrow on Blizzard action bars hides in combat and returns to the current macro slot afterward. The picker keybind still works in combat. An outside click during combat closes the picker when combat ends.
- In the classic tracker, use the toolbar to add a mob by name or save your current target to **My Targets**. The tracking icon turns gold when the nearby quest filter is active. Under **Target Markers → My Targets**, choose how to mark saved mobs. The default uses your preferred raid marker.
- Use **Show/Hide Target Tracker** to toggle the window. In transparency mode, hovering over the title and search area reveals the controls, which hide two seconds after you leave that area.
- Open Settings from the Target Tracker. Quest data refreshes automatically or with `/qt refresh`.
- Under **Buttons & Bar**, choose the visible compasses in **Display**. In **Targeting Bar: Appearance & Position**, the default button spacing is 10 px. The translucent, round-ended backing and its fine bronze rim are both on by default. You can hide them independently. Its **Divider style** menu offers Compass rose (default), Brass pin, Bronze chain and the original Vanilla design. **Show dividers** controls visibility independently.
- Choose from 13 language variants including English, German, Spanish (Spain and Latin America), French, Turkish, Portuguese (Brazil), Italian, Korean, Japanese, Russian, and Simplified and Traditional Chinese.
- The Feedback button in the addon options provides a link and a QR code for
  [the public feedback form](https://feedback.jacknine.org/). Scan the code with
  your phone to submit feedback; no GitHub account is needed.

Use `/qt` to open the quest window and `/qt settings` to open settings.
Under **Hotkeys**, each action has two binding buttons side by side,
like WoW's native keybinding rows. Click either slot and press a keyboard key or
an Xbox/controller button, middle/extra mouse button, or scroll the mouse wheel.
Ctrl, Alt, and Shift modifiers also work with mouse inputs. While listening,
left- or right-click cancels assignment; these primary mouse buttons are reserved.
Keep the pointer over the binding button when assigning mouse input.
Changing or clearing one slot keeps the other binding;
when the first slot is cleared, the remaining binding moves into it. The controller must already be recognized by WoW
and native gamepad input must be enabled (`/console GamePadEnable 1` on clients
that support it). Escape cancels assignment; Delete or Backspace clears the selected slot.
Clients without the gamepad frame API retain keyboard binding support.
To position the bar, open **Buttons & Bar > Targeting Bar: Appearance & Position > Move bar**.
Outside combat, drag the handle with the left mouse button; the native move cursor
shows where you can drag. Choose **Done** to save, **Cancel** or Escape to restore
the previous position, or **Reset position** to preview the default position.
Holding the right mouse button and dragging the master button still works directly.
If combat starts during editing, editing ends and the last released position is
saved after combat. The positioning controls are available even with tooltips off.
Targeting is subject to the client's protected-action and combat restrictions.
Under **Target markers**, **Mute dead-target clearing sound** optionally suppresses
the deselection sound for 100 ms when a Next button, hotkey or the managed
**Next!** macro replaces a dead NPC. It is off by default. The same sound
from other sources is also muted during that short window. Separate module
macros can still play the sound. Timing needs validation on each client.
See [the detailed documentation](QuestTargets/README.md) for behavior and limitations.

## Development

Follow the [internal patch notes guide](docs/patch-notes-guide.md) for every
change. Maintain the German player history in [CHANGELOG.md](CHANGELOG.md)
and its twelve translations under [docs/changelog](docs/changelog). Run
`./tools/update_patch_notes.ps1` before packaging. The English in-game history
is separate from the English CurseForge notes for a specific release.

The patch notes use the scrollable version-card pattern from
[FlareUI's What's New panel](https://github.com/malkkav/FlareUI/blob/main/Settings/Panel.lua).
The Next entry in Options uses the existing action-row pattern
from `QuestTargetsMoveSettingMixin` in `QuestTargets/UI.lua`.
The window uses Blizzard templates, following the existing
`DefaultPanelFlatTemplate` and NineSlice setup in `UI.Create`.

Install Python dependencies with `python -m pip install -r tests/requirements.txt`.
Run `python -m unittest discover -s tests -p "test_quest_targets*.py"`.
Database integration tests use the pinned QuestieDB v1.0.9 Vanilla archive in
the system temporary directory at
`quest-targets-questiedb-v1.0.9/QuestieDB-Vanilla.zip`. Package tests verify that every flavor contains Next only;
building packages requires no QuestieDB download or provider cache.

Build the universal release package with PowerShell:

```powershell
./tools/package_quest_targets.ps1
```

The result is `dist/Next-<version>.zip`, shared by all five clients.
It contains runtime Lua, XML, TOC, and texture files only. Tests, documentation,
and QuestieDB are excluded. Legacy `-Flavor`, `-AddonOnly`, and `-CurseForge`
arguments remain accepted and produce the same universal archive.

The [release workflow](.github/workflows/release-assets.yml) uses Addon Gazette
to check all 13 languages against the in-game provider and verify the actual
provider and TOC in the ZIP. A manual run checks the latest draft without
uploading it. Only a matching release tag push can attach the verified ZIP
and checksums to an existing GitHub draft.

Build a test package with a unique version and filename:

```powershell
./tools/package_quest_targets.ps1 -PreviewVersion 1.6.1
```

The ZIP name and its embedded TOC version include a UTC timestamp, such as
`Next-1.8.1-preview.20261124-120000-123Z.zip`. This makes installed test
builds distinguishable in the options heading. The source TOC is preserved.
Existing archives are never overwritten. Use `-OutputDirectory <folder>` for
another destination. Package tests build in temporary directories so they
cannot replace downloaded release files.

## License

[GNU GENERAL PUBLIC LICENSE](LICENSE) for Next only.

### QuestieDB attribution

Next accesses the separately installed QuestieDB addon through its public
API. QuestieDB code and data belong to the [QuestieDB team and its contributors](https://github.com/Questie/QuestieDB).
QuestieDB has been a separate download since version 1.4.2. See the
[QuestieDB notice](QuestTargets/QUESTIEDB-NOTICE.md) for earlier package provenance.
