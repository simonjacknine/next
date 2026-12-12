# UI and diagnostics checks for 1.9.7

## Picker confirmation

The [Retail 12.1.7.71401](https://github.com/Gethe/wow-ui-source/blob/80b603e11a77e36327fa890584004bc3eb3a6f6c/Interface/AddOns/Blizzard_APIDocumentationGenerated/UnitDocumentation.lua)
and [Forever 1.60.1.71346](https://github.com/Gethe/wow-ui-source/blob/733304ddcbc8d5253be566457fd2e95f59985d76/Interface/AddOns/Blizzard_APIDocumentationGenerated/UnitDocumentation.lua)
generated unit API sources declare the same restrictions for these calls.

| Read | Return-value annotation in both builds |
| --- | --- |
| `UnitGUID` | `SecretWhenUnitIdentityRestricted`, with a PvP-restricted unit token |
| `UnitName` | `SecretWhenUnitNameIdentityRestricted` |
| `UnitExists`, `UnitIsDeadOrGhost`, `UnitIsPlayer`, `UnitCanAttack`, `UnitIsTapDenied` | No conditional secret return annotation in either export |

`SecretArguments` describes input handling. The sources do not establish which
fields will be readable during a particular fight. No live tap restriction has
been reproduced. Lua tests simulate unavailable, throwing and secret results.

A matching name and readable GUID can link a combat click to its target.
Only the original 0.35-second result window can establish that link. A second
click, dismissal or change of identity cancels it. A known tap denial cannot
become a successful click later. After combat the picker checks the same GUID,
name, existence, life, NPC type, hostility and an explicit negative tap denial.
If any check fails or stays unknown, it discards the attempt and stays open.

## Storage and controls

- The settings loader receives the fresh-install decision before the tutorial
  initializes account news. Use `NS.Preferences.Snapshot()` after login for
  read-only enumeration. The shallow copy includes effective account settings
  and character fields. Nested values remain shared. Never serialize this view.
- A drag with incomplete geometry keeps the last saved or released position.
  If the practice frame is still absent after combat, the tutorial returns to
  the choice of controls. Skipping remains possible.
- The retired `/qt macro position` experiment covered Blizzard action bars only.
  It never supported Bartender4. The command now prints a notice. It creates no
  keyboard listener and does not change macro ownership or bindings.
- See [feedback states](../feedback-qr.md#tracker-states) and
  [local report retention](../taint-investigation-2026-10-15.md#evidence-capture-added).

## Native checks still needed

1. On both builds, try an eligible mob, a denied mob and a same-name target
   change during combat. Check panel visibility on leaving combat. Record only
   field readability, never names or GUIDs.
2. Interrupt a drag and tutorial practice with combat. Confirm the last
   released position and that the tutorial can still be closed.
3. Try movement, chat, Blizzard and Bartender4 bindings before and after the
   retired command. Check for blocked actions.
4. Copy diagnostics with an assigned tracker button before, during and after
   combat. Check the decoder deployed by the feedback form and its backend.
