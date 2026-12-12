local _, NS = ...
local Integration = {}
NS.ItemTree = Integration

local MACRO = "ItemTree Mobs"
local ICON = "INV_Misc_Bag_10"
local KEEP_TARGET = "/stopmacro [harm,nodead]"
local SEARCH = "/stopmacro [combat,harm,nodead]\n/cleartarget [harm,nodead]"
local TARGET_LINE = "\n/targetexact [noexists][dead][help] "
local CLEAR_INVALID = "\n/cleartarget [dead][help]"
local IDLE = "/stopmacro"
local CALLBACK = "\n/nxt i "
local macroState = {}

local function normalizeMacro(body)
    if type(body) ~= "string" then return end
    return (body:gsub("\r\n", "\n"):gsub("\n+$", ""))
end

local function isGeneratedMacro(index, body)
    local macroConsts = Constants and Constants.MacroConsts
    local accountSlots = macroConsts and macroConsts.MAX_ACCOUNT_MACROS or MAX_ACCOUNT_MACROS
    if not body or (accountSlots and index <= accountSlots) then return false end
    -- A character macro can survive the loss of its saved ownership record.
    -- Accept only complete bodies produced by one of our previous layouts.
    local original = body
    body = body:gsub("\n/nxt i %d+$", "")
    if original ~= body and body:sub(1, #SEARCH) ~= SEARCH then return false end
    local marker = body:match("\n/tm %[exists,harm,nodead%] ![1-8]$")
    local suffix = CLEAR_INVALID .. (marker or "")
    if not marker then
        for _, command in ipairs({NS.Core.PingCommand(), "/ping"}) do
            local pingSuffix = CLEAR_INVALID .. "\n" .. command .. " [@target,exists,harm,nodead]"
            if body:sub(-#pingSuffix) == pingSuffix then
                suffix = pingSuffix
                break
            end
        end
    end
    if body:sub(-#suffix) ~= suffix then return false end

    for _, prefix in ipairs({ SEARCH, KEEP_TARGET, "/cleartarget" }) do
        if body:sub(1, #prefix + #TARGET_LINE) == prefix .. TARGET_LINE then
            local targetLines = body:sub(#prefix + 1, -#suffix - 1)
            local command = TARGET_LINE:sub(2)
            for line in targetLines:gmatch("\n([^\n]*)") do
                local name = line:sub(#command + 1)
                if line:sub(1, #command) ~= command or NS.Core.SafeName(name) ~= name then return false end
            end
            return true
        end
    end
    return false
end

local function buildMacro(entry, settings, start)
    if not entry then return IDLE end
    if NS.Core.ValidCurrentTarget(entry) then return KEEP_TARGET end
    local lines = ""
    local marker = NS.Core.MarkerMacro(NS.Core.TargetFeedbackSettings(settings, "itemTree"))
    local names = entry.nameList
    local remaining = NS.Core.MACRO_BYTES - #SEARCH - #CLEAR_INVALID - #marker - #CALLBACK - 4
    local index = start or 1
    for _ = 1, #names do
        local line = TARGET_LINE .. names[index]
        if #line <= remaining - #lines then
            lines = lines .. line
        elseif #line <= remaining then
            break
        end
        index = index % #names + 1
    end
    if lines == "" then return IDLE end
    return SEARCH .. lines .. CLEAR_INVALID .. marker, index
end

local function sourceRows()
    local ui = ItemTree and ItemTree.UI
    local view = ui and ui.Frame
    local tree = ui and ui.Tree
    if not view or not view.frame or not view.frame:IsVisible() or not tree or not tree.pane
        or not tree.pane:IsVisible() or type(view.View) ~= "function"
        or type(view.rootKey) ~= "string" or not view.rootKey:match("^item:%d+$") then return end
    local ok, current = pcall(view.View)
    if ok and current == "sources" and type(tree.rows) == "table" then return tree.rows end
end

local function saveActionBarMacro(app, body, importing)
    if not NS.MasterMacro.DataReady(app) or not GetMacroIndexByName or not GetMacroBody or not CreateMacro or not EditMacro then
        if importing then print(NS.L("itemTreeMacroFailed")) end
        return
    end
    local index = NS.MasterMacro.SetupIndex(app, MACRO, "itemTreeMacroBody")
    local macroConsts = Constants and Constants.MacroConsts
    local accountSlots = macroConsts and macroConsts.MAX_ACCOUNT_MACROS or MAX_ACCOUNT_MACROS
    if index > 0 then
        local previous = normalizeMacro(GetMacroBody(index))
        if (accountSlots and index <= accountSlots) or not previous
            or (previous ~= normalizeMacro(app.db.itemTreeMacroBody)
                and (app.db.itemTreeMacroBody or not isGeneratedMacro(index, previous))) then
            if importing then print(NS.L("itemTreeMacroConflict")) end
            return
        end
        if previous ~= body then pcall(EditMacro, index, MACRO, nil, body) end
    else
        local saved = NS.MasterMacro.SyncModule(app, MACRO, ICON, "itemTreeMacroBody", body, Integration.Enabled(app), importing)
        if importing and not saved then print(NS.L("itemTreeMacroFailed")) end
        return saved
    end
    index = GetMacroIndexByName(MACRO)
    if index == 0 or normalizeMacro(GetMacroBody(index)) ~= body then
        if importing then print(NS.L("itemTreeMacroFailed")) end
        return
    end
    app.db.itemTreeMacroBody = body
    return true
end

local function allSourceRows(tree, root, visible)
    local model = ItemTree.ViewModel
    local current = tree.vm
    if not model or type(model.New) ~= "function" or not current or type(current.opts) ~= "table" then
        return visible
    end
    -- ItemTree's search expands capped groups and summaries. Use a separate
    -- model so the player's filter and open groups stay where they were.
    local ok, rows = pcall(function()
        local options = {}
        for key, value in pairs(current.opts) do options[key] = value end
        options.filter = nil
        local vm = model.New(root, "sources", options)
        vm:SetSearching(true)
        return vm:Rows()
    end)
    return ok and type(rows) == "table" and rows or visible
end

local function creatureID(node)
    local era = ItemTree.EraSources
    if type(node.key) == "string" and era then
        if era.PageCreatureId then
            local ok, id = pcall(era.PageCreatureId, node.key)
            if ok and id then return id end
        end
        if era.CreatureIdAt then
            local ok, id = pcall(era.CreatureIdAt, era, node.key)
            if ok and id then return id end
        end
    end
    return type(node.id) == "number" and node.id > 0 and node.id or nil
end

local function importLocations(tree, row, mob)
    local zone = row.source.zone
    if type(zone) == "string" and zone ~= "" then mob.zones[zone:lower()] = true end
    if type(tree.RowPlaceGroups) ~= "function" then return end
    local ok, groups = pcall(tree.RowPlaceGroups, row)
    if not ok or type(groups) ~= "table" then return end
    for _, group in ipairs(groups) do
        local place = group.zone
        if not place and group.areaId and C_Map and C_Map.GetAreaInfo then
            place = C_Map.GetAreaInfo(group.areaId)
        end
        local zoneKey = type(place) == "string" and place ~= "" and place:lower() or nil
        if zoneKey then mob.zones[zoneKey] = true end
        -- EraSources is the creature lookup module. Its installed instance eraSources supplies map data.
        local era = ItemTree.eraSources
        local groupMap
        if group.areaId and era and type(era.MapOf) == "function" then
            local mapped, map = pcall(era.MapOf, era, group.areaId)
            if mapped then groupMap = map end
        end
        for _, point in ipairs(group.points or {}) do
            local map = tonumber(point.map or groupMap)
            if map and type(point.x) == "number" and type(point.y) == "number" then
                mob.points = mob.points or {}
                mob.points[#mob.points + 1] = {map=map, x=point.x / 100, y=point.y / 100, zone=zoneKey}
            end
        end
    end
end

function Integration.Import(app)
    if InCombatLockdown() or app.db.itemTreeIntegration == false then return end
    local visible = sourceRows()
    if not visible then return end
    local ui = ItemTree.UI
    local tree = ui.Tree
    local targets, seen = {}, {}
    for _, row in ipairs(allSourceRows(tree, ui.Frame.rootKey, visible)) do
        local node = type(row) == "table" and row.node
        if node and row.kind == "row" and row.depth == 1 and node.kind == "npc"
            and row.source and row.source.type == "Drop" then
            local name = NS.Core.SafeName(node.name)
            if name then
                local key = name:lower()
                local mob = seen[key]
                if not mob then
                    mob = {name=name, ids={}, zones={}}
                    seen[key] = mob
                    targets[#targets + 1] = mob
                end
                local id = creatureID(node)
                if id then mob.ids[id] = true end
                importLocations(tree, row, mob)
            end
        end
    end
    if #targets == 0 then return print(NS.L("itemTreeEmpty")) end
    app.db.itemTreeTargets = targets
    Integration.Sync(app, true)
    print(NS.L("itemTreeTargetsImported"):format(#targets))
    NS.RestedXP.Sync(app)
end

local function createTarget(app)
    local target = CreateFrame("Button", "QuestTargetsItemTree", UIParent, "SecureActionButtonTemplate")
    target:RegisterForClicks("LeftButtonUp")
    target:SetAttribute("useOnKeyDown", false)
    target:SetAttribute("type1", "macro")
    target:SetSize(1, 1)
    target:SetPoint("CENTER", UIParent, "CENTER")
    target:SetAlpha(0)
    target:EnableMouse(false)
    NS.UI.StyleTargetButton(target, 1, 0.86, 0.18)
    target:SetScript("PreClick", function(self, mouseButton, down)
        if InCombatLockdown() and mouseButton == "LeftButton" and not down then
            NS.Core.PrepareDeadTargetSound(self:GetAttribute("macrotext1"), app.db)
        end
        if mouseButton ~= "LeftButton" or down or InCombatLockdown() or not self.entry then return end
        NS.Core.SetClickMacro(self, NS.Core.ClickMacro(self.entry, {}, NS.Core.TargetFeedbackSettings(app.db, "itemTree"), self), app.db)
        NS.MasterMacro.QueueSync(app, true)
    end)
    target:SetScript("PostClick", function(self, mouseButton, down)
        if mouseButton ~= "LeftButton" or down or InCombatLockdown() or not self.entry then return end
        NS.Core.RecordClickResult()
        self:SetAttribute("macrotext1", self.restingMacro)
    end)
    target:SetScript("OnEnter", function(self)
        if not app.db.showTooltips then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:SetText(NS.L("itemTreeTooltipTitle"))
        GameTooltip:AddLine(NS.L("itemTreeBindingTip"), 1, 1, 1, true)
        if self.entry then
            for _, name in ipairs(self.entry.nameList) do
                GameTooltip:AddLine(name, 1, 1, 1, true)
            end
        elseif app.db.itemTreeTargets then
            GameTooltip:AddLine(NS.L("itemTreeNoZoneTargets"), 1, 0.82, 0, true)
        else
            GameTooltip:AddLine(NS.L("itemTreeImport"), 1, 1, 1, true)
        end
        GameTooltip:Show()
    end)
    target:SetScript("OnLeave", function() GameTooltip:Hide() end)
    Integration.target = target
    return target
end

function Integration.SyncMacro(app, importing)
    if InCombatLockdown() then return end
    if NS.MasterMacro.EditorOpen() then
        if importing then macroState.importPending = true end
        return
    end
    importing = importing or (macroState.importPending and Integration.Enabled(app))
    macroState.importPending = nil
    local entry = Integration.SearchEntry(app)
    NS.Proximity.Order(entry)
    local key = entry and entry.proximityKey
    if entry ~= macroState.entry or key ~= macroState.key then macroState.start = nil end
    local commands, nextIndex = buildMacro(entry, app.db, macroState.start)
    local generation = (macroState.generation or 0) % 9999 + 1
    if commands == macroState.commands and nextIndex == macroState.nextIndex
        and entry == macroState.entry and key == macroState.key then
        generation = macroState.generation or generation
    end
    local body = nextIndex and commands .. CALLBACK .. generation or commands
    if not saveActionBarMacro(app, body, importing) then
        macroState.body = nil
        return
    end
    macroState.entry, macroState.key = entry, key
    macroState.commands, macroState.nextIndex = commands, nextIndex
    macroState.body, macroState.generation = body, generation
end

function Integration.CompleteMacro(app, generation)
    local body, entry = macroState.body, macroState.entry
    if InCombatLockdown() or generation ~= macroState.generation or not body
        or not macroState.nextIndex or macroState.pending then return end
    macroState.pending = true
    C_Timer.After(0, function()
        macroState.pending = nil
        if InCombatLockdown() or body ~= macroState.body or entry ~= Integration.SearchEntry(app) then return end
        local index = GetMacroIndexByName(MACRO)
        if index == 0 or normalizeMacro(GetMacroBody(index)) ~= body then return end
        local matched = NS.Core.ValidCurrentTarget(entry)
        macroState.start = not matched and macroState.nextIndex or nil
        NS.Proximity.Sample()
        Integration.SyncMacro(app)
    end)
end

function Integration.TargetChanged(app)
    if not app.db or not app.db.itemTreeMacroBody or InCombatLockdown() then return end
    C_Timer.After(0, function()
        if not macroState.pending then Integration.SyncMacro(app) end
    end)
end

NS.MasterMacro.RegisterResetMacro(MACRO, function(app) return Integration.Enabled(app) end, function(app)
    macroState.start, macroState.body, macroState.commands = nil, nil, nil
    return NS.MasterMacro.SyncModule(app, MACRO, ICON, "itemTreeMacroBody", IDLE, Integration.Enabled(app), true)
end)

local function syncTarget(app)
    local targets = app.db.itemTreeTargets
    if not Integration.Enabled(app) or type(targets) ~= "table" or #targets == 0 then
        local target = Integration.target
        if target then
            target.entry, target.sources, target.restingMacro = nil, nil, nil
            if target:GetAttribute("macrotext1") then target:SetAttribute("macrotext1", nil) end
            target.sources = nil
        end
        return
    end
    local target = Integration.target or createTarget(app)
    local db, zones = app.resolutionProvider, NS.Database.currentZoneNames
    local realZone = GetRealZoneText and GetRealZoneText()
    if target.sources ~= targets or target.provider ~= db or target.zones ~= zones or target.realZone ~= realZone then
        local entry = {nameList={}, names={}, refs={}, mapPoints={}}
        local zoneNames = {}
        for zone in pairs(zones or {}) do zoneNames[zone:lower()] = true end
        if type(realZone) == "string" and realZone ~= "" then zoneNames[realZone:lower()] = true end
        for _, mob in ipairs(targets) do
            local name = type(mob) == "table" and NS.Core.SafeName(mob.name)
            if name then
                if db then
                    for id in pairs(mob.ids or {}) do
                        local ok, localized = pcall(db.Npc.Get, id, "name")
                        localized = ok and NS.Core.SafeName(localized)
                        if localized then name = localized; break end
                    end
                end
                local inZone
                for zone in pairs(mob.zones or {}) do
                    if zoneNames[zone] then inZone = true; break end
                end
                if db and not inZone and C_Map and C_Map.GetAreaInfo then
                    for id in pairs(mob.ids or {}) do
                        for area in pairs(NS.Proximity.Spawns(db, id) or {}) do
                            local ok, zone = pcall(C_Map.GetAreaInfo, area)
                            if ok and type(zone) == "string" and zoneNames[zone:lower()] then inZone = true; break end
                        end
                        if inZone then break end
                    end
                end
                if inZone then
                    if not entry.names[name] then
                        entry.nameList[#entry.nameList + 1] = name
                        entry.names[name] = true
                    end
                    if db then
                        for id in pairs(mob.ids or {}) do NS.Proximity.Register(db, id, name) end
                    end
                    for _, point in ipairs(mob.points or {}) do
                        local world = (not point.zone or zoneNames[point.zone])
                            and NS.Proximity.MapPoint(point.map, point.x, point.y)
                        if world then
                            local points = entry.mapPoints[name] or {}
                            points[#points + 1] = world
                            entry.mapPoints[name] = points
                        end
                    end
                end
            end
        end
        entry.name = entry.nameList[1]
        target.entry = entry.name and entry or nil
        target.sources, target.provider, target.zones, target.realZone = targets, db, zones, realZone
        target.fallbackIndex, target.fallbackFinisherIndex, target.proximityKey = nil, nil, nil
        if target.entry then NS.Proximity.Sample() end
    end
    local macro = NS.Core.EntryMacro(target.entry, NS.Core.TargetFeedbackSettings(app.db, "itemTree"))
    target.restingMacro = macro
    if target:GetAttribute("macrotext1") ~= macro then target:SetAttribute("macrotext1", macro) end
end

function Integration.Enabled(app)
    return app.db.itemTreeIntegration ~= false and ItemTree and ItemTree.UI ~= nil
end

function Integration.SearchEntry(app)
    if Integration.Enabled(app) and Integration.target then
        return Integration.target.entry
    end
end

function Integration.Sync(app, importing)
    if InCombatLockdown() then return end
    syncTarget(app)
    if Integration.Enabled(app) or app.db.itemTreeMacroBody then Integration.SyncMacro(app, importing) end
    local ui = ItemTree and ItemTree.UI
    local enabled = Integration.Enabled(app)
    local inBar = not not enabled and NS.UI.TargetBarEnabled(app) and app.db.itemTreeButton ~= false
    local target = Integration.target or (enabled and createTarget(app))
    if target and target.inBar ~= inBar then
        target.inBar = inBar
        target:SetAlpha(inBar and 1 or 0)
        target:EnableMouse(inBar)
        NS.UI.LayoutTargetButtons(app)
    end
    if enabled and not target:IsShown() then target:Show() end
    local frame = ui and ui.Frame and ui.Frame.frame
    if not frame then return end
    if not Integration.button then
        local button = CreateFrame("Button", nil, frame)
        button:SetSize(42, 42)
        button:SetPoint("TOPLEFT", frame, "TOPRIGHT", 2, -68)
        button:SetClampedToScreen(true)
        button:SetNormalTexture("Interface\\AddOns\\QuestTargets\\Textures\\QuestCompassUp")
        button:SetPushedTexture("Interface\\AddOns\\QuestTargets\\Textures\\QuestCompassDown")
        button:SetScript("OnClick", function() Integration.Import(app) end)
        button:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(NS.L("itemTreeImport"))
            GameTooltip:AddLine(MACRO, 1, 1, 1)
            GameTooltip:Show()
        end)
        button:SetScript("OnLeave", function() GameTooltip:Hide() end)
        Integration.button = button
    end
    Integration.button:SetShown(app.db.itemTreeIntegration ~= false and sourceRows() ~= nil)
end
