# Adventure Guide Forever targeting

Next! uses `AdventureGuideForever.API` version 1. The released 1.12.23 build documents and exposes `Status()`, `CurrentStop()` and `Subscribe()`. The current stop supplies quest IDs grouped by pickup, turn-in and objective. Its name describes the place. [Released API documentation](https://github.com/cjber/adventure-guide-forever/blob/v1.12.23/docs/api.md)

- Objective quest IDs match unfinished objectives already resolved from Next!‘s quest log. Pickup IDs use the Forever QuestieDB starter records. Turn-ins use eligible, ready quests from the quest log and the matching database finishers. Only NPCs are targetable.
- The integration uses the current stop while guidance is running or has arrived at its destination. It falls back to the regular search for paused or stopped routes, travel stops and unresolved goals. Existing secure targeting updates resume when combat ends.
- Use **Search all modules** and **Adventure Guide Forever targets** under **Buttons & Bar**. Next! reads route state and leaves route progression to Adventure Guide Forever.
