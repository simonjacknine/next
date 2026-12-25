local _, NS = ...
local Core, Proximity = NS.Core, NS.Proximity
local Integration = {}
NS.RestedXP = Integration

local function restedXP()
    if not LibStub then return end
    local ok, ace = pcall(LibStub, "AceAddon-3.0", true)
    if not ok or not ace or type(ace.GetAddon) ~= "function" then return end
    local found, addon = pcall(ace.GetAddon, ace, "RXPGuides", true)
    if found and type(addon) == "table" and addon.RXPFrame
        and type(addon.RXPFrame.activeSteps) == "table"
        and type(addon.GetCreatureName) == "function" then return addon end
end

local function currentNames(rxp, validNames)
    local names, seen, guideFriendlyNames = {}, {}, {}
    local targeting = rxp.targeting
    if targeting and type(targeting.GetCurrentTargets) == "function" then
        local ok, targets, mobs, unitscan = pcall(targeting.GetCurrentTargets)
        if ok and type(targets) == "table" and type(mobs) == "table"
            and type(unitscan) == "table" then
            -- These are the effective lists after RestedXP filters completed or
            -- inactive guide elements. They already contain localized names.
            for _, list in ipairs({unitscan, mobs, targets}) do
                for _, raw in ipairs(list) do
                    local name = Core.SafeName(raw)
                    if name and not seen[name] then
                        seen[name] = true
                        names[#names + 1] = name
                    end
                    if list == targets and name and not validNames[name] then
                        guideFriendlyNames[name] = true
                    end
                end
            end
            return names, guideFriendlyNames
        end
    end
    -- Older RestedXP builds have no public target-list accessor.
    for _, step in ipairs(rxp.RXPFrame.activeSteps) do
        if step.active == true then
            for _, element in ipairs(step.elements or {}) do
                for _, key in ipairs({"unitscan", "mobs", "targets"}) do
                    for _, id in ipairs(element[key] or {}) do
                        local ok, raw = pcall(rxp.GetCreatureName, id)
                        if ok and type(raw) == "string" then
                            local name = Core.SafeName(raw:gsub("^%*", ""))
                            if name then
                                if key == "targets" and not validNames[name] then
                                    guideFriendlyNames[name] = true
                                end
                                if not seen[name] then
                                    seen[name] = true
                                    names[#names + 1] = name
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return names, guideFriendlyNames
end

-- Polestar's view includes applicability, completion and its chosen NPC.
local function polestar()
    local ps = _G.Polestar
    local engine = ps and ps.Engine
    if type(engine) == "table" and type(engine.GetStepIndex) == "function"
        and type(engine.GetStepView) == "function" then return ps, engine end
end

local function polestarNames(validNames)
    local ps, engine = polestar()
    if not engine then return end
    local ok, index = pcall(engine.GetStepIndex)
    if not ok or type(index) ~= "number" then return {}, {} end
    local got, view = pcall(engine.GetStepView, index, true)
    if not got or type(view) ~= "table" or type(view.goals) ~= "table" then return {}, {} end
    local raw = {}
    if type(engine.GetGuide) == "function" then
        local success, guide = pcall(engine.GetGuide)
        local step = success and type(guide) == "table" and type(guide.steps) == "table" and guide.steps[index]
        if type(step) == "table" and type(step.goals) == "table" then raw = step.goals end
    end
    local friendlyTypes = {accept=true, turnin=true, talk=true, train=true, vendor=true,
        buy=true, auction=true, sethome=true, getfp=true, learn=true}
    local names, friendly, seen, npcIDs, points = {}, {}, {}, {}, {}
    local function npcName(id, name)
        if id and ps.Names and type(ps.Names.Npc) == "function" then
            local found, localized = pcall(ps.Names.Npc, id)
            if found and localized then return localized end
        end
        return name
    end
    local function addName(name, isFriendly, explicitFriendly, id)
        if not name then return end
        if not seen[name] then
            seen[name] = true
            names[#names + 1] = name
        end
        if isFriendly and (explicitFriendly or not validNames[name]) then friendly[name] = true end
        if type(id) == "number" and id > 0 then npcIDs[name] = id end
    end
    local preferredName
    for i, goal in ipairs(view.goals) do
        if type(goal) == "table" and (goal.status == "active" or goal.status == "pending") then
            local source = type(raw[i]) == "table" and raw[i] or {}
            local kind = goal.t
            local npcSources = (kind == "kill" or kind == "collect" or kind == "use") and source.fromNpcs
            if kind == "kill" or kind == "collect" or friendlyTypes[kind] or type(npcSources) == "table" then
                local id, name
                if kind ~= "use" then
                    if goal.npc ~= nil or goal.npcName ~= nil then id, name = goal.npc, goal.npcName
                    else id, name = source.npc, source.npcName end
                    name = npcName(id, name)
                end
                if not name and kind == "kill" then name = goal.subject or source.target end
                local collectSource = kind == "collect" and type(goal.source) == "table"
                    and goal.source.kind == "npc" and goal.source or nil
                if not name and collectSource then name = collectSource.name end
                local sourceFriendly = collectSource and collectSource.enemy == false
                local safe = Core.SafeName(name)
                local isSource = sourceFriendly and safe and safe == Core.SafeName(collectSource.name)
                addName(safe, friendlyTypes[kind] or isSource, isSource, id)
                if safe and friendlyTypes[kind] and goal.f ~= "e"
                    and type(goal.x) == "number" and type(goal.y) == "number"
                    and (goal.x ~= 0 or goal.y ~= 0) then
                    local point = Proximity.MapPoint(goal.map, goal.x / 100, goal.y / 100)
                    if point then
                        local locations = points[safe] or {}
                        locations[#locations + 1] = point
                        points[safe] = locations
                    end
                end
                if collectSource then
                    local alternative = Core.SafeName(collectSource.also)
                    addName(alternative, sourceFriendly, sourceFriendly)
                    safe = safe or alternative
                end
                if type(npcSources) == "table" then
                    for _, candidate in ipairs(npcSources) do
                        if type(candidate) == "table" then
                            local candidateName = Core.SafeName(npcName(candidate.npc, candidate.npcName))
                            addName(candidateName, nil, nil, candidate.npc)
                            safe = safe or candidateName
                        end
                    end
                end
                if i == view.current then preferredName = safe end
            end
        end
    end
    return names, friendly, npcIDs, points, preferredName
end

function Integration.FollowTheArrowAvailable()
    local isLoaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    return not Core.IsRetail() and type(isLoaded) == "function" and isLoaded("FollowTheArrow") == true
        and type(GetMacroIndexByName) == "function" and type(GetMacroBody) == "function"
end

function Integration.GuidelimeAvailable()
    local interface = GetBuildInfo and select(4, GetBuildInfo())
    local isLoaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    return type(interface) == "number" and interface >= 16000 and interface < 17000
        and type(isLoaded) == "function" and isLoaded("Guidelime") == true
end

local function guidelimeNames(validNames)
    if not Integration.GuidelimeAvailable() then return end
    local guide = _G.GuidelimeDataChar
    if not guide or not guide.currentGuide or guide.currentGuide == "" or not guide.showTargetButtons then return end
    local names, friendly, ids, seen = {}, {}, {}, {}
    -- Guidelime rebuilds these numbered buttons from its active steps. IsShown
    -- excludes recycled slots and still works when the guide window is closed.
    local index = 1
    while true do
        local button = _G["GuidelimeTargetButton" .. index]
        if not button or not button:IsShown() then break end
        local name = Core.SafeName(button.npc)
        if name and not seen[name] then
            names[#names + 1] = name
            seen[name] = true
            if not validNames[name] then friendly[name] = true end
            local id = button.npcId
            if type(id) == "number" and id > 0 then ids[name] = id end
        end
        index = index + 1
    end
    return names, friendly, ids
end

local function followTheArrowNames(validNames)
    if not Integration.FollowTheArrowAvailable() then return end
    local progress = FTACharDB and FTACharDB.progress
    if not progress or type(progress.activeModuleId) ~= "string" or progress.activeModuleId == "" then return end
    local profile = FTADB and FTADB.profile
    if profile and profile.general and profile.general.enableTargetingMacro == false then return end
    local index = GetMacroIndexByName("FTA Target")
    if type(index) ~= "number" or index <= 0 then return end
    local body = GetMacroBody(index)
    if not Core.Readable(body) or type(body) ~= "string" or #body > Core.MACRO_BYTES then return end

    -- Harldan's guide publishes localized targets in its own macro. Read just
    -- the generated target block, never its optional marker or guide commands.
    local lines = (body .. "\n"):gmatch("([^\r\n]*)\r?\n")
    if lines() ~= "/cleartarget" then return end
    local names, friendly = {}, {}
    for slot = 1, 5 do
        local line = lines()
        if not line then break end
        local pattern = slot == 1 and "^/targetexact (.+)$" or "^/targetexact %[noexists%] (.+)$"
        local name = Core.SafeName(line:match(pattern))
        if not name or lines() ~= "/cleartarget [dead]" then break end
        names[#names + 1] = name
        if not validNames[name] then friendly[name] = true end
    end
    return names, friendly
end

local function readRestedTargets(rxp, base)
    if not rxp then return end
    local names, friendly = currentNames(rxp, base.names)
    for _, name in ipairs(names) do
        if base.finisherNames[name] then friendly[name] = true end
    end
    return {names=names, friendly=friendly}
end

local Sources = NS.TargetSources
Integration.setting = "restedXPIntegration"
Integration.host = "RXPGuides"
Integration.label = "RestedXP"
Integration.binding = {name="QuestTargetsRestedXPTarget", feedback="restedXP", title="restedXPButton"}
Integration.available = restedXP
Integration.snapshot = readRestedTargets
Sources.Register("restedXP", Integration)

Sources.Register("polestar", {
    host="Polestar", setting="polestarIntegration", label="Polestar", available=polestar,
    warm=function() return _G.Polestar and type(_G.Polestar.Engine) == "table" end,
    read=function(_, base) return polestarNames(base.names) end,
})

Sources.Register("followTheArrow", {
    host="FollowTheArrow", setting="followTheArrowIntegration", label="Follow The Arrow",
    available=Integration.FollowTheArrowAvailable,
    read=function(_, base)
        local names, friendly = followTheArrowNames(base.names)
        if names then return names, friendly, {}, nil, names[1] end
    end,
})

Sources.Register("guidelime", {
    host="Guidelime", setting="guidelimeIntegration", label="Guidelime",
    available=Integration.GuidelimeAvailable,
    read=function(_, base)
        local names, friendly, ids = guidelimeNames(base.names)
        if names then return names, friendly, ids, nil, names[1] end
    end,
})

-- Standalone 1.9 guide registrations. The alpha omits this entire file.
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

registerGuide("openXP", "OpenXP", "OpenXP", NS.OpenXP, true)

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
