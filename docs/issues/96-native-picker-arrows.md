# Native action-bar picker arrows

Blizzard’s action buttons expose their displayed slot through `GetPagedID()`. Forever’s controller can display a separate override bar. Next! now uses the displayed slot for both placement and the out-of-combat click check. During combat, a visibility driver hides the native arrow. The click handler also checks lockdown in case a click arrives before the driver updates. On leaving combat, Next! checks the current slot and macro ownership before showing the arrow. The standalone picker binding and Bartender4 retain their secure click paths. [Action button source](https://github.com/Gethe/wow-ui-source/blob/733304ddcbc8d5253be566457fd2e95f59985d76/Interface/AddOns/Blizzard_ActionBar/Shared/ActionButton.lua#L1310-L1312) · [Forever controller](https://github.com/Gethe/wow-ui-source/blob/733304ddcbc8d5253be566457fd2e95f59985d76/Interface/AddOns/Blizzard_ActionBarController/ActionBarController.lua#L150-L175)

## Local comparison

The Lua harness supplied 96 native buttons with one owned Next! macro and no Bartender4 buttons. With the option off, both versions created zero arrows and wrapped zero owners. With it on, 1.9.5 created 96 arrows and wrapped 96 owners. The preview created one arrow and wrapped zero owners. Moving the macro to a previously unused button creates one more reusable arrow and removes the visibility driver from the former slot.

Median elapsed time in microseconds over 15 fresh mock sessions per configuration, rounded to the nearest microsecond. Each column covers one addon sync or event, including queued work. The combat column covers the addon's slot-change handler and sync call. Blizzard's state driver, rendering, and taint system run only in the game client.

| Mock interface | Version | Option | Initial sync | Page change | Layout change | Combat |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| Retail 120107 | 1.9.5 | Off | 3 | 9 | 8 | 8 |
| Retail 120107 | Preview | Off | 4 | 10 | 8 | 8 |
| Retail 120107 | 1.9.5 | On | 1545 | 167 | 675 | 15 |
| Retail 120107 | Preview | On | 177 | 125 | 127 | 9 |
| Forever 16001 | 1.9.5 | Off | 3 | 9 | 8 | 8 |
| Forever 16001 | Preview | Off | 4 | 10 | 8 | 8 |
| Forever 16001 | 1.9.5 | On | 1537 | 165 | 667 | 15 |
| Forever 16001 | Preview | On | 177 | 125 | 125 | 9 |

## Native verification pending

The repository pins Retail 12.1.7.71401, Forever 1.60.1.71346, and Classic Era 1.15.9.71313. No native client was available for these checks. Record the actual build, class and available bar states on each run. [Client pins](../../tools/client-versions.json)

1. Put the owned Next! macro on one page and a spell, item or unrelated macro at the same position on another page. Compare the arrow option on and off at login, after layout changes, and while paging.
2. Repeat across available druid forms, rogue stealth, warrior stances, possession, vehicle and override bars. Check entering and leaving each state. On Era, record whether the tested owner has a `bar` reference. Mark unavailable states per client.
3. Enter combat on the macro page. Check that the native arrow hides, ordinary action buttons work and the standalone picker binding opens the prepared picker. Change pages before leaving combat. Confirm that the arrow returns only to a currently displayed owned macro. Repeat with a separate override bar.
4. Record native timings and check the taint log and blocked-action errors for both option settings.
