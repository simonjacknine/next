# Player privacy and local data

## What stays in WoW

Next! reads your quest log, current position, NPCs and selected integrations to choose targets. WoW addons share a UI environment. Other enabled addons can see globals and may have their own storage and communication policies. Only enable addons you trust.

| Location | Examples | How long |
| --- | --- | --- |
| QuestTargetsDB on this character | My Targets, focus quest, learned targets, imports, keys, managed macro settings and window position | Until changed or removed. Local blocked-action diagnostics keep up to five recent events plus the first report and are pruned on use after seven days. |
| QuestTargetsNewsDB and QuestTargetsSettingsDB on this account | Read notices, tutorial state and shared preferences | Until reset or removed |
| NextConnectDB and NextConnectCharacterDB in 2.0 | Plugin preferences, enabled states and dismissed suggestions | Until changed or removed |
| WoW and your operating system | Macros, keybindings, chat, clipboard, screenshots and backups | Managed separately |

A group may see raid marks or pings. Choose **No marking** on each relevant button to turn these off. Check any separate group chat options too.

## Before you share

1. Reproduce the problem and describe just the affected integration, game version, expected result and what happened. Hide character names, realm, chat, notifications and file paths.
2. Keep full debug output, SavedVariables, macros, keybindings and chat logs private. The in-game copy window does not send anything. Closing it clears that window. If you copied sensitive text, clear your system clipboard and any clipboard history separately.
3. On the [feedback form](https://feedback.jacknine.org/) review the public title and text. Optional diagnostics can include game and addon versions, enabled features, combat state, focus quest ID and error codes. Use only the dedicated diagnostics field. Keep your deletion code private. [Privacy and deletion](https://feedback.jacknine.org/privacy) explains expiry and the separate public issue.

## Remove data from a local installation

**Back up first.** Deleting account files resets all characters on that account. For one character, use only its own folder. Do not send anyone the backup.

1. In WoW check the macros and keybindings you want to remove. Delete or unbind only your own Next! entries. Disable the addon if you do not want it to recreate defaults. Exit WoW completely.
2. Find the correct client folder and open `WTF/Account/<account>/`. The account-wide location is `SavedVariables/`. The character location is `<realm>/<character>/SavedVariables/`.
3. In the chosen locations remove only `QuestTargets.lua`, `QuestTargets.lua.bak` and, if present, `NextConnect.lua` and `NextConnect.lua.bak`. Do not delete the whole folder or other addons' data. The 18 Next! plugins use Connect for persistent settings.
4. Check the correct profile after restarting. If necessary, exit WoW again and restore your private backup. Remove backup copies when no longer needed.

Uninstalling an addon can leave saved settings behind. `/qt reset` resets a window position. `/qt clear` and `/qt rescan` refresh learned targets. None removes every saved setting, public issue or private report.
