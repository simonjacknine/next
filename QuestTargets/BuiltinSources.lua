local _, NS = ...
local Sources = NS.TargetSources

Sources.Register("itemTree", {
    host=not NS.connectAlpha and "ItemTree" or nil, available=NS.ItemTree.Available, warm=NS.ItemTree.Enabled,
    module=function(app) if NS.ItemTree.Enabled(app) then return "ItemTree" end end,
    read=function(app)
        local entry = NS.ItemTree.SearchEntry(app)
        if entry then return entry.nameList, entry.finisherNames, {}, entry.mapPoints end
    end,
})

-- The engine merges personal names after native quests to avoid duplicate NPC IDs.
Sources.Register("myTargets", {
    module=function(app) if NS.MyTargets.Enabled(app) then return NS.L("myTargetsTitle") end end,
})

Sources.Register("rareScanner", {
    host=not NS.connectAlpha and "RareScanner" or nil, alias=not NS.connectAlpha and "SilverDragon" or nil,
    module=function(app) return NS.RareScanner.EnabledProvider(app) end,
    problem=function(app) return NS.RareScanner.AdapterProblem(app) end,
    read=function(app, _, _, entry)
        -- false means SyncMark already looked and found no target.
        if entry == nil then entry = NS.RareScanner.SearchEntry(app) end
        if entry then return entry.nameList, entry.finisherNames, nil, entry.mapPoints end
    end,
})

Sources.RegisterTracker("Questie", NS.QuestieTracker, "questieTrackerButtons")
Sources.RegisterTracker("EllesmereUIQuestTracker", NS.EllesmereTracker, "ellesmereTrackerButtons")
Sources.RegisterTracker("FlareUI", NS.FlareUITracker, "flareUITrackerButtons")
Sources.RegisterTracker("OneMoreQuest", NS.OneMoreQuestTracker, "oneMoreQuestTrackerButtons")
Sources.RegisterTracker("DaylightUI_Quests", NS.DaylightUITracker, "daylightUITrackerButtons", "DaylightUI")
Sources.RegisterTracker("QuestonForever", NS.QuestonTracker, "questonTrackerButtons")

NS.TargetActions.Register("i", NS.ItemTree, "target")
NS.TargetActions.Register("r", NS.RareScanner, "markButton")
NS.TargetActions.Register("p", NS.MyTargets, "button")

function Sources.RefreshButtons(app, only, sampled)
    if not only or only == "itemTree" then NS.ItemTree.Sync(app) end
    if not only or only == "myTargets" then NS.MyTargets.SyncButton(app) end
    if not only then NS.MyTargets.SyncMacro(app) end
    if not only or only == "rareScanner" then return NS.RareScanner.SyncMark(app,sampled) end
end
