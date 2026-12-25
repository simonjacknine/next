local _, NS = ...
local Integration = {}
NS.ItemTree = Integration

local MACRO = "ItemTree Mobs"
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
    if type(zone) == "string" and zone ~= "" then mob.zones[NS.Core.NameKey(zone)] = true end
    if type(tree.RowPlaceGroups) ~= "function" then return end
    local ok, groups = pcall(tree.RowPlaceGroups, row)
    if not ok or type(groups) ~= "table" then return end
    for _, group in ipairs(groups) do
        local place = group.zone
        if not place and group.areaId and C_Map and C_Map.GetAreaInfo then
            place = C_Map.GetAreaInfo(group.areaId)
        end
        local zoneKey = type(place) == "string" and place ~= "" and NS.Core.NameKey(place) or nil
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
                local key = NS.Core.NameKey(name)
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
    NS.TargetActions.Sync(app)
end

function Integration.Enabled(app)
    return app.db.itemTreeIntegration ~= false and ItemTree and ItemTree.UI ~= nil
end

function Integration.SyncImport(app)
    local ui = ItemTree and ItemTree.UI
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
