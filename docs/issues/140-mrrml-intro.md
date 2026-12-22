# Mrrml’s introduction

[Issue #140](https://github.com/simonjacknine/next/issues/140) tracks the new first run. Use `/qt intro` or the introduction in Next! settings to open the practice menu on an existing character. To see the first invitation, use a test account with fresh saved variables. The invitation is account-wide. Creating another character on a configured account can skip it.

## What counts as a catch

1. The desktop or Forever invitation offers one-button targeting. Closing the invitation leaves normal play available.
2. Select the red compass, hotkey or action-bar macro. Forever’s gamepad layout offers a button or a macro. Saving a binding or placing a macro is a real change. Bar visibility is a separate choice at the end.
3. Use the chosen control. The master button and its keybinding share a secure button. Both report the same action, so this check cannot distinguish a physical keypress from clicking that button. The native macro also checks its prepared generation. The guide checks a live attempt and its eligible target, allowing a short delay for target events. Keeping a valid target gets different feedback. A miss offers another try or a voluntary self-test.
4. Finish or try an optional lesson. Choosing to keep the bar as it is does not undo a shortcut already saved or an icon the player placed.

The target picker always uses two practice quests with a self-target command. The separate marking exercise uses the main action. A secure **Continue** restores the prior raid marker or clears the practice marker. A different marker assigned later takes precedence. Saving the feedback choice applies it to the main action and quest list. Motion and sound are independent account preferences. Sound starts off. No player telemetry is recorded.

## In-game checks

| Scenario | What to verify |
| --- | --- |
| First desktop run | Decline once, reopen from settings and from chat. Try each of the three routes on a fresh setup. A real quest target can complete the introduction without opening the picker. |
| Real target | Try a hostile quest mob and a friendly turn-in NPC. Test with nameplates visible and hidden, then try a distant target, an unrelated selection, a retained target and no target. Only matching results receive credit. |
| No data | Compare an empty log, a client needing QuestieDB and a working guide provider. The optional self-test never marks the player. The closing hint reflects data availability. |
| Forever controller | Try an unmodified button, LT + D-pad left and a shoulder alias. Release the trigger before confirming. Test an occupied slot, an alternate binding and a changed action page. The displayed combination must run the real action. |
| Existing setup | Start with two keys, custom module buttons, a hidden compass, differing marker preferences and a disabled macro. Back out at each preview, then try explicit saves. Verify settings again on a second character with shared preferences. |
| Interruption | Open and close the game menu during capture, confirmation, the real trial, the picker and raid marker cleanup. Repeat with combat and an input style change. Check normal movement, menu navigation, dragging a macro and ordinary targeting after exit. Check for blocked-action warnings. |
| Optional practice | Use either lesson first. Test a client without pings, a previous raid marker, and a different marker assigned during practice. Check the real picker tab and quest list after returning. |
| Presentation | Compare motion on and off, then sound off and on. Check the world target, target frame, picker, action bars, text wrapping and shortcut glyphs at narrow and wide aspect ratios and different UI scales. Include Italian, Russian, German and CJK text. |

## Moderated comparison

Use comparable starting areas and separate first-time players for 1.9.18 and the preview. Include desktop, Forever gamepad and returning players with customized settings. Give the same task to each player. Ask them to find a quest target, then a different eligible target after closing the guide. Do not name a control. Ask which input they used, what they would do on a miss and what changed in their setup.

Record the time to the first correct action, first real target, independent second success, accidental picker visits and unintended setting changes. Track self-tests and real targets separately. Record whether the player's eyes could follow the result during the lantern cue. Repeat with motion disabled to compare readability. These are proposed checks for human participants. No player study results are assumed.

## Implementation references

The Lua tests exercise the shared action in `Master.lua`, the native macro callback in `MasterMacro.lua`, the picker in `TargetPicker.lua` and the controller paths in `Gamepad.lua`. The latter follows the page and slot lookup in Blizzard’s Forever `Blizzard_GamepadActionBars/ActionBarEditFrame.lua` around lines 394 and 539–545 in the available UI source. The local XERJ results for `Tutorial PracticeClicked` and `SetOverrideBindingClick` did not contain a comparable working tour. The repository and client-specific UI sources were used to check the actual call paths. The available client indexes predate the pinned builds. Mock tests check flow and protected operations but cannot establish visual fit or the absence of taint in a live client.
