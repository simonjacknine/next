local _, NS = ...
local Sources = NS.TargetSources

-- The adapter return tuple is names, friendly set, NPC IDs, points, preference.
-- A nil ID map skips name lookups. An empty map requests name resolution.
local function registerGuide(id, host, label, guide, resolveNames)
    if not guide then return end
    Sources.Register(id, {
        host=host, setting=id .. "Integration", label=label,
        available=guide.Available, subscribe=guide.Subscribe,
        read=function(app)
            local names, friendly = guide.Targets(app)
            if names then return names, friendly, resolveNames and {} or nil, nil, names[1] end
        end,
    })
end

registerGuide("adventureGuide", "AdventureGuideForever", "Adventure Guide Forever", NS.AdventureGuide, false)

if NS.WoWPro then
    Sources.Register("wowPro", {
        host="WoWPro", alias="WoWPro_Leveling", setting="wowProIntegration",
        available=NS.WoWPro.Available, problem=function(app) return NS.WoWPro.AdapterProblem(app) end,
        module=function(app)
            if NS.WoWPro.Available() and not NS.WoWPro.AdapterProblem(app) then return "WoW-Pro" end
        end,
        read=function(app, base, db)
            local name, friendly, id = NS.WoWPro.Target(db)
            if name then return {name}, friendly and {[name]=true}, {[name]=id} end
        end,
    })
end

if NS.connectAlpha then
    -- Keep the guide's stable tie-break position and native name resolution.
    Sources.Register("openXP", {
        setting="openXPIntegration", label="OpenXP",
        available=function() return NS.PilotAvailable("guide:openxp") end,
        read=function() return NS.SourceRegistry.GuideTargets("guide:openxp") end,
    })
else
    registerGuide("openXP", "OpenXP", "OpenXP", NS.OpenXP, true)
end

Sources.Register("itemTree", {
    host="ItemTree", warm=NS.ItemTree.Enabled,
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
    host="RareScanner", alias="SilverDragon",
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

function Sources.RefreshButtons(app, only)
    if not only or only == "itemTree" then NS.ItemTree.Sync(app) end
    if not only or only == "myTargets" then NS.MyTargets.SyncButton(app) end
    if not only then NS.MyTargets.SyncMacro(app) end
    if not only or only == "rareScanner" then return NS.RareScanner.SyncMark(app) end
end

-- Keep the existing missing-database advice specific to the installed guides.
function Sources.GuideWithoutDatabase(app)
    if app.db and app.db.masterAllModules ~= false and app.db.openXPIntegration ~= false
        and Sources.Available("openXP") then return true end
    local isLoaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    if not isLoaded or (Sources.Get("restedXP") and isLoaded("RXPGuides")) then return false end
    return (Sources.Get("polestar") and isLoaded("Polestar")) or Sources.Available("followTheArrow")
        or Sources.Available("guidelime")
end

function Sources.DatabaseHint(app)
    if Sources.Get("polestar") and _G.Polestar and _G.Polestar.Engine and app.db.polestarIntegration == false then
        return "dbEnablePolestar"
    elseif Sources.Available("followTheArrow") and app.db.followTheArrowIntegration == false then
        return "dbEnableFollowTheArrow"
    end
end
