# Master macro after /reload

[Issue #109](https://github.com/simonjacknine/next/issues/109) reports an
unresponsive action-bar slot. The player's client, addon version, bar and
macro body are unknown. The following comparison isolates one way the slot
can fail while the Master keybind still has the right target.

## Offline comparison

Two Lua 5.1 sessions used the Forever test interface (16001). The first
generated a Next! macro for Bär and then updated it to Waldwolf. The second
started with the saved Waldwolf body and no selected target. Action slot 12
continued to point to character macro 121. For the delayed case, the simulated
client restored the earlier generated Bär body and initially returned 0 for
the name lookup. The test then made the index available, sent UPDATE_MACROS
and ran the normal polls. No repair or drag was performed.

| Addon | Matching cache | Delayed older cache after startup | Master keybind text | /qt debug for the delayed case |
| --- | --- | --- | --- | --- |
| 1.9.5 (v1.9.5) | Waldwolf | Bär | Waldwolf | Missing, then edited |
| 1.9.6 (48da81e) | Waldwolf | Bär | Waldwolf | Missing, then edited |
| 1.9.7 preview | Waldwolf | Waldwolf | Waldwolf | No macro warning |

The mock inspects prepared commands and ownership. Only a client can confirm
the actual cache sequence, hardware clicks and resulting selection.

## Why recovery stopped

In `MasterMacro.lua`, `Native.Initialize` marked setup complete before it
could verify the restored macro. Later calls to `Native.Sync` rejected the
older body as an edit. Both releases already handled an older generated
revision when all data was present on the first attempt.

The preview lets `app:Poll` in `Main.lua` retry incomplete reads. The first
refresh can also finish initialization if the slot has just become readable.
The existing character, name, icon and generated-revision checks still apply.
Once the check is conclusive, a later edit cannot reopen recovery. An
unexpected bare `/stopmacro` has no revision to verify and stays protected.
A matching saved and restored `/stopmacro` can update normally.

The regression cases in `tests/test_quest_targets_master_macro.py` cover
late index, body, name and icon data on the five supported interfaces.
Blizzard's `Blizzard_MacroUI.lua` reads name, texture and body from
`GetMacroInfo` at line 299 in the Forever and Retail exports and line 279 in
the Classic, Anniversary and Mists exports. These reads establish field order
only. They give no guarantee about availability after login.

## Delayed readback

Blank startup fields and blank text during creation are inconclusive. The
addon keeps the allocated character slot and waits for readable data.
After a Master write it keeps one expected body in memory. The next safe
poll verifies the same slot, previous saved text and normalized new text.
Quest changes during the wait are recomputed after confirmation. A changed
slot or unexpected nonempty body cancels the pending write.

After five seconds, the addon can retry if the previous owned text is
still present. A blank result stays protected and can be explicitly
repaired. The Lua tests simulate delayed writes, slot changes, deletion,
manual edits, combat and an open macro editor. Actual client timing
still requires in-game verification.

## Remaining in-game check

On a disposable character, use the same client, bar and nearby living quest
mob for each version. Confirm the slot works, clear the target and reload.
Try a mouse click and the Master keybind separately, clearing the target
between attempts. Repeat after startup. Before repairing anything, record
the build, bar, slot, character macro index, actual text in /macro and
/qt debug output. Close the macro editor without changes before retesting.
Check that the slot remains in place and unrelated macros remain unchanged.
