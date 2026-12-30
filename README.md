<h1 align="center">
  <img src="docs/images/next.png" width="88" height="88" alt=""><br>
  Next!
</h1>

<p align="center">
  <strong>Your next target, one button away.</strong><br>
  Use one key to target quest mobs, turn-in NPCs and rares in World of Warcraft.
</p>

<p align="center">
  <a href="https://github.com/simonjacknine/next/releases/latest"><img src="https://img.shields.io/github/v/release/simonjacknine/next?label=release&amp;logo=github&amp;color=2563eb" alt="Latest GitHub release"></a>
  <a href="https://github.com/simonjacknine/next/actions/workflows/addon-tests.yml"><img src="https://github.com/simonjacknine/next/actions/workflows/addon-tests.yml/badge.svg?branch=main" alt="Addon tests on main"></a>
  <a href="https://www.curseforge.com/wow/addons/next"><img src="https://img.shields.io/curseforge/dt/1709717?label=CurseForge%20downloads&amp;logo=curseforge&amp;logoColor=white&amp;color=e85d28" alt="CurseForge downloads"></a>
  <a href="https://simonjacknine.github.io/addongazette/addons/#addon-1709717"><img src="https://simonjacknine.github.io/addongazette/addons/badge.svg" height="20" alt="Addon Gazette supported"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/simonjacknine/next?color=64748b" alt="GPL-3.0 license"></a>
</p>

<p align="center">
  <a href="https://www.curseforge.com/wow/addons/next"><strong>Get it on CurseForge</strong></a> ·
  <a href="https://github.com/simonjacknine/next/releases/latest"><strong>Download from GitHub</strong></a> ·
  <a href="#next-20-compatibility"><strong>2.0 compatibility</strong></a> ·
  <a href="docs/changelog/enUS.md">Patch notes</a> ·
  <a href="https://feedback.jacknine.org/">Feedback</a>
</p>

## Installation

**Playing 1.9.x?** Keep your current setup. Next! Connect and the optional plugins are for the [2.0 preview](#trying-the-20-preview).

### Live version 1.9.x

One download works on all five [supported WoW clients](docs/client-versions.md).

| Your client | What to install |
| --- | --- |
| Retail | **Next!** alone. It uses the quest log and visible nameplates. |
| Classic Era, Burning Crusade Classic, Mists of Pandaria Classic or WoW Forever | **Next!** plus the matching [QuestieDB](https://www.curseforge.com/wow/addons/questiedb) for quest and spawn data. Update them separately. |

**Installing manually?** Close WoW, download `Next-<version>.zip` from the
[latest release](https://github.com/simonjacknine/next/releases/latest) and extract
`QuestTargets` into your client's `Interface/AddOns` folder. You should see
`Interface/AddOns/QuestTargets/QuestTargets.toc`. On updates, replace only the
`QuestTargets` folder.

**Want targeting buttons in Questie's tracker?** Install and enable **Questie**
alongside QuestieDB. The database alone doesn't include the tracker.

### Trying the 2.0 preview

1. Close WoW and back up `WTF` and `Interface/AddOns`. Use a separate test profile.
2. Replace the old `QuestTargets` folder. Install **both** `QuestTargets` and `NextConnect` directly inside `Interface/AddOns` from the same test set. For the client test downloads, open the outer ZIP first, then extract the ZIP under `01-Basis`.
3. Pick [compatible plugins](#next-20-compatibility) from `02-Optional` and extract each selected ZIP into `Interface/AddOns`. Keep the original addons installed.
4. Enable both base addons and your plugins in the character selection screen. Use `/qt 2.0` to review your setup.

**Next! won’t load?** Check that `NextConnect/NextConnect.toc` and `QuestTargets/QuestTargets.toc` are one folder below `AddOns`. Install or enable Next! Connect for that character and restart WoW. A missing dependency can prevent the in-game help from opening.

To roll back, close WoW, remove the test folders and restore both backups. See the [installation test report](docs/architecture/e09-installation.md).

## Your first target

Type `/qt intro` for a guided walkthrough, or set up your first hotkey in three steps.

1. Type `/qt settings` and open **Keybindings**.
2. Assign a key to **Target Next!**.
3. Walk into a quest area and press your key. Next! tries nearby targets first when it knows their locations. If you miss, press again to continue.

Prefer clicking? Use the **red master compass** or drag the **Next!** macro from
`/macro` to an action bar. Outside combat, you can switch between the compass,
hotkey and macro without restarting the search.

## Choose a specific target

| I want to… | How to do it |
| --- | --- |
| Search one quest | Open the **Target Tracker** with `/qt` and click the compass beside the quest. |
| Keep targeting that quest | Right-click its icon to focus it and bind **Target focused quest** to a second key. Your main key still searches all enabled sources. |
| Pick one mob from a quest | Click the three gold arrows above the master compass. Expand the quest in the **Target picker** and choose a mob. |
| Find an NPC again | Save your current target in the tracker or add it by name. Select it from **My Targets** in the picker. With **Search all modules** and **Search My Targets** enabled, the master compass, its keybind and the Next! macro also find saved friendly NPCs without attacking them. |

Under **Buttons & Bar → Target picker**, choose **left** or **right** for a
vertical bar and **down** for a horizontal bar. If your vertical bar sits on
the left edge of the screen, enable **Open right of a vertical bar**.
Leave both side options off for the default placement. The picker switches
sides if it needs more room.

Bind **Open target picker** to use the list even when the bar and tracker are hidden.
For a separate action-bar button, put `/qt picker` in its own macro.

> **In combat**, WoW keeps the last prepared targeting commands. Use the picker hotkey
> to open the prepared page. The `/qt picker` command and Questie buttons work again
> after combat.

<!-- next-compatibility:start -->
## Next! 2.0 compatibility

**Start with Next! and Next! Connect on every client.** For quest and spawn data on Forever, Classic Era, TBC and Mists, also install the matching QuestieDB. Retail uses the game’s quest log.

Find your addon below and read across to your client. For example, to use your current RestedXP step, keep RestedXP and add **Next! for RestedXP**. Skip plugins for addons you don’t use.

**✓** Available in the test package · ✓\* Provisional · **–** Unavailable for this client

| Integration | Forever | Era | TBC | Mists | Retail |
| --- | :---: | :---: | :---: | :---: | :---: |
| **Leveling guides** |  |  |  |  |  |
| [Adventure Guide Forever](https://github.com/simonjacknine/next-for-adventureguideforever) | ✓ | – | – | – | – |
| [Follow The Arrow](https://github.com/simonjacknine/next-for-followthearrow) | ✓ | ✓ | – | – | – |
| [Guidelime](https://github.com/simonjacknine/next-for-guidelime) | ✓ | ✓ | ✓ | ✓ | – |
| [OpenXP](https://github.com/simonjacknine/next-for-openxp) | ✓ | ✓ | – | – | – |
| [Polestar](https://github.com/simonjacknine/next-for-polestar) | ✓ | – | – | – | – |
| [RestedXP](https://github.com/simonjacknine/next-for-restedxp) | ✓ | ✓ | ✓ | ✓ | ✓* |
| [WoW-Pro Guides](https://github.com/simonjacknine/next-for-wowproguides) | ✓ | ✓ | ✓ | ✓ | – |
| **Quest trackers** |  |  |  |  |  |
| [DaylightUI](https://github.com/simonjacknine/next-for-daylightui) | ✓ | – | – | – | ✓ |
| [EllesmereUI](https://github.com/simonjacknine/next-for-ellesmereui) | ✓ | – | – | – | ✓ |
| [FlareUI](https://github.com/simonjacknine/next-for-flareui) | ✓ | – | – | – | – |
| [OneMoreQuest](https://github.com/simonjacknine/next-for-onemorequest) | ✓ | – | – | – | – |
| [Questie](https://github.com/simonjacknine/next-for-questie) | ✓ | ✓ | ✓ | ✓ | – |
| [Queston Forever](https://github.com/simonjacknine/next-for-questonforever) | ✓ | – | – | – | – |
| **Rares and loot** |  |  |  |  |  |
| [ItemTree](https://github.com/simonjacknine/next-for-itemtree) | ✓ | – | – | – | – |
| [RareScanner](https://github.com/simonjacknine/next-for-rarescanner) | ✓ | ✓ | ✓ | ✓ | ✓ |
| [SilverDragon](https://github.com/simonjacknine/next-for-silverdragon) | ✓ | ✓ | ✓ | ✓ | ✓ |
| **Action bars** |  |  |  |  |  |
| [Bartender4](https://github.com/simonjacknine/next-for-bartender4) | ✓ | ✓ | ✓ | ✓ | ✓ |
| **Navigation** |  |  |  |  |  |
| [Shortest Path Forever](https://github.com/simonjacknine/next-for-shortest-path-forever) | ✓ | – | – | – | – |
| **Optional plugins** | **18** | **9** | **7** | **7** | **6** |

\* **RestedXP on Retail** still needs an in-game check with a loaded guide. The totals include this test case. All checks so far are based on package and Lua tests.

**Also check**

- QuestieDB and Addon Gazette work without a plugin. The Questie tracker has its own plugin.
- WoW-Pro Guides needs WoW-Pro Leveling and QuestieDB. Enable the Quests module for DaylightUI or the Quest Tracker module for EllesmereUI.
- Type `/nextconnect` to see which addons and plugins are installed, disabled or missing.
<!-- next-compatibility:end -->

[Client builds and tested addon versions](docs/architecture/e09-clients.md)

## Optional integrations

The sections below describe 1.9.x. In 2.0, use the [compatibility table](#next-20-compatibility) to choose the plugin for each integration.

<details>
<summary><strong>Leveling Guides</strong> · Follow your current step</summary>

Under **Buttons & Bar → Modules**, enable **Search all modules** and choose your
guides. The master compass includes their active targets alongside your quest log.
Turn off **Search all modules** to search only your quests.

| Guide | What to expect |
| --- | --- |
| [Adventure Guide Forever](https://github.com/cjber/adventure-guide-forever) | On WoW Forever, target mobs and NPCs for pickups, objectives and turn-ins at the [current stop](docs/adventure-guide-integration.md). |
| [Follow The Arrow](https://www.curseforge.com/wow/addons/follow-the-arrow) | Enable **Follow The Arrow guide targets** in Next! and **FTA Target** in the guide. The Retail edition lacks this macro. |
| [Guidelime](https://github.com/max-ri/Guidelime) | On WoW Forever, enable [Guidelime's target buttons](docs/guidelime-integration.md) to include active NPCs and mobs. |
| [OpenXP](https://github.com/mjared123/OpenXP) | On WoW Forever, [OpenXP 2.1.3 or later](docs/openxp-integration.md) supplies mobs and NPCs until you pause the guide. QuestieDB is optional for these targets. |
| [Polestar](https://github.com/Polestar-Guides/polestar) | On WoW Forever, target named mobs and NPCs for unfinished goals in the displayed step. |
| [RestedXP](https://github.com/RestedXP/RXPGuides) | Follow the active guide step. Bind **Target RestedXP guide objective** to search only the guide. |
| [WoW-Pro Guides](https://github.com/Ludovicus-Maior/WoW-Pro-Guides) | On WoW Forever, enable the Leveling module and install QuestieDB. Next! looks up the named mob or NPC in the [first non-sticky step](docs/wow-pro-integration.md). |

</details>

<details>
<summary><strong>Quest Tracker</strong> · Target or focus a tracked quest</summary>

Enable your tracker under **Buttons & Bar** in Next! settings.
**Left-click** the compass beside a quest to search for its mobs or turn-in NPC.
**Right-click** to set or clear focus. The compasses hide in combat and return
beside the current quests afterward.

| Tracker | Setup |
| --- | --- |
| [Questie](https://github.com/Questie/Questie) | Enable the full Questie add-on and its tracker. Adjust **Button spacing** in Next! to position the compasses. |
| [DaylightUI](https://github.com/dayightt/DaylightUI) | On WoW Forever, enable the Quests module in DaylightUI 2.6.1 or later. |
| [EllesmereUI](https://github.com/EllesmereGaming/EllesmereUI) | On WoW Forever, enable **Custom Quest Tracker**. |
| [FlareUI](https://github.com/malkkav/FlareUI) | On WoW Forever, enable the **Quest Tracker** in FlareUI 7.0.17 or later. |
| [OneMoreQuest](https://github.com/Vidlec/OneMoreQuest) | On WoW Forever, use OneMoreQuest 0.17.0 or later. |
| [Queston Forever](https://www.curseforge.com/wow/addons/queston-forever) | Both tracker layouts support Next! in version 0.9.11 or later. |

</details>

<details>
<summary><strong>ActionBars</strong> · Open the target picker from your macro</summary>

Drag the **Next!** macro from `/macro` to an action bar, then close the macro
editor. Click the macro to target or the gold arrow to open the picker.

| Action bar | Picker arrow |
| --- | --- |
| Blizzard action bars | The arrow follows the visible macro slot outside combat. In combat, use the **Open target picker** hotkey. |
| [Bartender4](https://github.com/Nevcairiel/Bartender4) | The arrow follows the **Next!** macro as you switch pages. Each bar uses the picker direction for its own orientation. Square bars use the orientation of the Next! bar. |

Toggle **Show arrow on the Next! macro** under **Buttons & Bar → Target picker**.
In gamepad mode, bind **Open target picker** instead.

</details>

<details>
<summary><strong>Miscellaneous</strong> · Rare mobs, farming, quest data and patch notes</summary>

| Add-on | How to use it |
| --- | --- |
| [Addon Gazette](https://github.com/simonjacknine/addongazette) | Enable both add-ons, type `/gazette` and follow [Next!](https://simonjacknine.github.io/addongazette/addons/#addon-1709717) to read and search patch notes in WoW. |
| [ItemTree](https://www.curseforge.com/wow/addons/itemtree) | On WoW Forever, open an ingredient's **Sources** tab and click **Import mobs**. Use **Target ItemTree mobs** to find mobs that drop it. [Issue tracker](https://github.com/Rockjaw-Bonesnapper-Co/ItemTree) |
| [QuestieDB](https://github.com/Questie/QuestieDB) | Install the matching database for Classic or Forever to look up quest NPCs, item sources and spawn locations. Retail uses WoW's quest log. |
| [RareScanner](https://www.curseforge.com/wow/addons/rarescanner) | Mark a rare on the world map, then click the purple compass. On WoW Forever, you can also [click a rare on the minimap](docs/rarescanner-integration.md) to target it within range. |
| [Shortest Path Forever](https://github.com/cjber/shortest-path-forever) | On WoW Forever, expand a quest in the **Target picker** and **Shift-click a mob** outside combat to [get directions to a known spawn](docs/shortest-path-integration.md). A normal click still targets the mob. |
| [SilverDragon](https://github.com/kemayo/wow-silverdragon) | Focus a rare on the world map, then click the purple compass or press **Target rares**. RareScanner takes priority when both are active. |

To include unmarked rares, enable **Scan all rares in zone** under
**Buttons & Bar → Modules**. This works with both rare add-ons.

[LibDataBroker](https://github.com/tekkub/libdatabroker-1-1) displays can show
the built-in **QuestTargets** launcher. Left-click to toggle the tracker or
right-click for settings.

</details>

## Settings and help

Open `/qt settings` to change keybindings, target markers, visible buttons or the
add-on language. To move the bar outside combat, right-drag the master compass.

<details>
<summary><strong>How do I set up keyboard, mouse or gamepad shortcuts?</strong></summary>

Choose either slot under **Keybindings**. Press a key or controller button, or
keep the pointer over the slot and use the mouse wheel, middle button or a side
button. **Esc** cancels and **Delete** clears the selected slot. WoW also lists
the main actions under **Options → Keybindings → Next**.

On **WoW Forever**, enable WoW's gamepad input and run `/qt intro`. Mrrml walks
you through binding a button or placing the macro on a gamepad action bar.

</details>

<details>
<summary><strong>Why can't Next! find a quest target?</strong></summary>

Move within targeting range and run `/qt refresh`. On Classic and Forever, check
that the correct [QuestieDB package](https://github.com/Questie/QuestieDB/releases)
is enabled. On Retail, Next! can miss item sources or turn-in NPCs that the
quest text doesn't name.

</details>

<details>
<summary><strong>Why isn't the action-bar macro updating?</strong></summary>

Close the macro editor and leave combat. If the **Next!** macro is missing, free a
character macro slot and run `/qt macro`. If you edited the macro, back up your
changes before using `/qt macro repair` to restore the add-on's version.

</details>

<details>
<summary><strong>Quick command reference</strong></summary>

| Command | Action |
| --- | --- |
| `/qt` | Toggle the Target Tracker. |
| `/qt intro` | Replay the setup walkthrough. |
| `/qt settings` | Open Next! settings. |
| `/qt picker` | Toggle the target picker outside combat. |
| `/qt refresh` | Read the quest log again. |
| `/qt debug` | Show diagnostics for the last targeting attempt. |
| `/qt help` | List available commands in chat. |

</details>

Next! supports 13 language variants. Read the [English patch notes](docs/changelog/enUS.md),
[German patch notes](CHANGELOG.md) or [other translations](docs/changelog).

## Report a problem

Use the [feedback form](https://feedback.jacknine.org/) without a GitHub account or
report the problem on [GitHub Issues](https://github.com/simonjacknine/next/issues).
Include your WoW client, Next! version and steps to reproduce the problem.

**Reports are public.** For private diagnostics, choose **Feedback → Copy diagnostics**
in Next! and paste the text only into the form's **Next! Diagnostics** field.
The public issue receives a reference to the private report.

Share only the affected integration and steps to reproduce the problem. Keep
full `/qt debug` output, macros, keybindings and SavedVariables private. Hide
chat, character names and account paths in screenshots. See [local data and
cleanup](docs/privacy.md) and [feedback privacy](https://feedback.jacknine.org/privacy).

## Development

<details>
<summary><strong>Run the tests and build the universal ZIP</strong></summary>

Use Python 3.12, Node.js 24 and PowerShell 7 to match the
[test workflow](.github/workflows/addon-tests.yml).

```sh
python -m pip install -r tests/requirements.txt pytest
python -m pytest -q -rs tests
```

Optional database tests use the QuestieDB v1.0.9 fixture
`quest-targets-questiedb-v1.0.9/QuestieDB-Vanilla.zip` in the system temporary directory.

```powershell
./tools/package_quest_targets.ps1
```

The build produces `dist/Next-<version>.zip` with only the runtime files under
`QuestTargets/`. To create a timestamped test build, pass `-PreviewVersion` with
the intended version number.

Set each [Gazette category](docs/patch-notes-guide.md#addon-gazette) once in the
German `CHANGELOG.md`. After updating the translations, run
`./tools/update_patch_notes.ps1` and commit the generated `PatchNotesData.lua`
with the notes. New releases need no edits to `GazetteProvider.lua`.
The [release workflow](.github/workflows/release-assets.yml) validates the packaged
add-on and Addon Gazette data. See [CurseForge publishing](docs/curseforge-publishing.md)
for distribution.

</details>

## License

Next! is licensed under the [GNU General Public License v3.0](LICENSE).
[QuestieDB](https://github.com/Questie/QuestieDB) is distributed separately and belongs
to its authors and contributors. See the [QuestieDB notice](QuestTargets/QUESTIEDB-NOTICE.md)
for earlier packages.
