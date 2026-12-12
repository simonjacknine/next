# GamePad and target picker verification

[Issue #108](https://github.com/simonjacknine/next/issues/108) describes a blocked action and a D-pad binding that appears assigned but does nothing. The client, bar provider, slot contents, exact error and combat state are unknown. No native controller or WoW client was available for this comparison.

## Input matrix

The Lua 5.1 tests resolve saved keys, simulate effective overrides, deliver clicks to the registered buttons and run the restricted snippets. The two numpad keys model the output of a remapper. JoyToKey itself was not run. The controller and keyboard cases use all five supported interfaces. The slot, arrow and command cases use the Forever mock.

| Input | Opens before combat | Opens in combat | Opens after combat | Targeting evidence |
| --- | --- | --- | --- | --- |
| Mouse on an open picker row | Already open | Already open | Already open | Prepared command contains Waldwolf. A simulated eligible result closes the list outside combat. |
| Mouse on Blizzard slot 12 holding the owned **Next!** macro | No | No | No | Slot points to the character macro with a Waldwolf search. The actual engine click is untested. |
| Small arrow on that slot | Yes | Hidden by the combat driver | Yes | Opens the list for a separate row click. |
| Separate macro containing `/qt picker` | Yes | Refused with a message | Yes | Opens the list for a separate row click. |
| Picker via NUMPAD1 or native PADDUP | Yes | Yes, prepared page | Yes | Row click tested after each opening with a simulated target. |
| Master via NUMPAD0 or native PADDLEFT | No | No | No | Master receives the click and has a Waldwolf targeting command. |
| PADDUP with a simulated GAMEPADACTIONBUTTON2 override | No while masked | Override retained | Works once unmasked | No picker click reaches Next! while masked. |

The arrow on standard Blizzard slots and the dedicated GamePad action bar use different button implementations. The addon does not attach arrows to the dedicated GamePad bar. See [the launcher checks](96-native-picker-arrows.md) for standard bars and Bartender coverage. The reporter's actual bar still needs identification.

## Checks and boundaries

- In the Blizzard UI exports, `Blizzard_SharedXML/BindingUtil.lua` builds modified chords in ALT, CTRL, SHIFT, META order. The old capture used CTRL before ALT and omitted META. The picker and Master now use the native formatter for PAD input when available. Plain unmodified D-pad input already reached both buttons in the mock without an override.
- `Blizzard_Gamepad/Core.lua` activates a separate binding context in the Forever export. Blizzard's input binding stack also uses overrides. Next! verifies a controller assignment and restores the previous pair if the assignment did not stick. It warns when the effective action differs, leaving temporary overrides alone.
- `Blizzard_RestrictedAddOnEnvironment/SecureHandlers.lua` returns from `Wrapped_Click` when the secure pre-body returns false. The secure launcher consumes its toggle so the inherited action handler no longer runs afterward. This removes a redundant dispatch. The source and test cannot identify the cause of the reported blocked action.
- The mock injects a synthetic blocked event to test attribution. There was no observed Blizzard block. The test never treats a synthetic event as client evidence.

Run `pytest -q tests/test_gamepad_picker.py tests/test_picker_launchers.py tests/test_picker_selection.py tests/test_quest_targets_binding_conflicts.py` with the project test dependencies.

## Native retest

1. Record the client build, Next! version, bar provider, active page, slot, macro name and body. Close the macro editor. Use the same living quest mob, clearing the target before each attempt.
2. Repeat each row before, during and after combat. Test the D-pad without remapping, then test keyboard emulation separately. Compare the standard Blizzard bar and the reported bar. Record opening, row selection and actual target separately.
3. Run `/qt debug` before and after each press. For bound Master and picker buttons, `PreClick` counts delivered left-button releases since reload, including mouse clicks on Master. A key marked `OK` resolves to the intended action with overrides included. A different command or `-` indicates another effective action or no action. A higher count proves delivery only. Key names and counters stay out of the feedback export.
4. Save the exact Blizzard message, time, addon attribution and function. If WoW attributes an event to QuestTargets, debug shows the latest retained `ADDON_ACTION_BLOCKED` or `ADDON_ACTION_FORBIDDEN` and function. Check the timestamp in the local report before linking it to this press. Other addons' events are excluded.
