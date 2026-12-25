local _, NS = ...
local Integration = NS.RareScanner

local function prepareMarkMacro(target, entry, clicked, db)
    if InCombatLockdown() then return end
    local settings = NS.Core.TargetFeedbackSettings(db, "rare")
    local macro, nextIndex
    local proximity, core = NS.Proximity, NS.Core
    if entry then
        entry.distanceOrder = true
        proximity.Order(entry, clicked)
        entry.retryClosest = proximity.EntryDistance(entry, entry.name) ~= nil
    end
    local keepTarget = clicked and entry and core.ValidCurrentTarget(entry, true)
    local visible = clicked and entry and not keepTarget and core.NextUnit(entry, {})
    if visible then
        local name = core.SafeName(UnitName(visible))
        if name then
            local candidate = {name=name, nameList={name}, names={[name]=true}, refs={}}
            macro = core.ClickMacro(candidate, {}, settings, nil, nil, true)
            if macro and #entry.nameList == 1 then
                local clearDead = "\n/cleartarget [dead]"
                if #macro + #clearDead <= core.MACRO_BYTES then macro = macro .. clearDead
                else macro = core.Macro(name, settings) end
            end
            target.markIndex = nil
        end
    end
    -- The closest readable candidate takes precedence over a fallback page.
    if keepTarget then
        local feedback = NS.Core.MarkerMacro(settings, true)
        macro = feedback ~= "" and feedback or nil
    elseif not macro and entry and #entry.nameList > 1 then
        if target.markKey ~= entry.proximityKey or target.markScope ~= entry.scope
            or (target.markIndex and proximity.MovedFrom(target.markPosition)) then
            target.markIndex = nil
        end
        target.markKey, target.markScope = entry.proximityKey, entry.scope
        macro, nextIndex = NS.Core.EntryMacro(entry, settings, target.markIndex)
        if clicked then
            if not target.markIndex then target.markPosition = proximity.position end
            target.markIndex = nextIndex
        end
    elseif not macro then
        target.markKey, target.markScope, target.markIndex, target.markPosition = nil, nil, nil, nil
        if entry then
            macro = (settings.autoMark or settings.autoPing) and NS.Core.Macro(entry.name, settings)
                or "/targetexact " .. entry.name .. "\n/cleartarget [dead]"
        end
    end
    if target:GetAttribute("macrotext1") ~= macro then target:SetAttribute("macrotext1", macro) end
    target.markedNames = entry and entry.nameList or nil
    local active = entry ~= nil
    local alpha = target.inBar and (active and 1 or 0.5) or 0
    if target:GetAlpha() ~= alpha then target:SetAlpha(alpha) end
    if target.markActive ~= active then
        target.markActive = active
        for _, texture in ipairs({target:GetNormalTexture(), target:GetPushedTexture()}) do
            if active then texture:SetVertexColor(0.77, 0.52, 1)
            else texture:SetVertexColor(0.65, 0.65, 0.65) end
        end
    end
end

local function createMarkButton(app)
    local target = CreateFrame("Button", "QuestTargetsRareScannerMark", UIParent, "SecureActionButtonTemplate,SecureHandlerStateTemplate")
    target:RegisterForClicks("AnyUp")
    target:SetAttribute("useOnKeyDown", false)
    target:SetAttribute("type1", "macro")
    target:SetSize(1, 1)
    target:SetPoint("CENTER", NS.UI.master, "CENTER")
    -- Keep its place on the bar and block the action from clicks and bindings during combat.
    target:SetAttribute("_onstate-qtcombat", [[
        if newstate == "combat" then self:SetAttribute("type1", nil)
        else self:SetAttribute("type1", "macro") end
    ]])
    RegisterStateDriver(target, "qtcombat", "[combat] combat; ready")
    NS.UI.StyleTargetButton(target, 0.77, 0.52, 1)
    target:SetScript("PreClick", function(self, mouseButton, down)
        if mouseButton == "LeftButton" and not down and not InCombatLockdown() then
            NS.Proximity.Sample()
            prepareMarkMacro(self, Integration.SearchEntry(app), true, app.db)
            NS.MasterMacro.QueueSync(app, true)
        end
    end)
    target:SetScript("OnEnter", function(self)
        if not app.db.showTooltips then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        local silver = Integration.EnabledProvider(app) == "SilverDragon"
        GameTooltip:SetText(NS.L(silver and "silverDragonButton" or "rareScannerButton"))
        GameTooltip:AddLine(NS.L("rareScannerBindingTip"), 1, 1, 1, true)
        local zone = app.db.rareScannerZone == true and Integration.ZoneAvailable()
        if zone then GameTooltip:AddLine(NS.L("rareScannerZone"), 0.82, 0.82, 0.82, true) end
        for _, name in ipairs(self.markedNames or {}) do GameTooltip:AddLine(name, 1, 1, 1, true) end
        if not self.markedNames then
            local empty = zone and "rareScannerNoZoneRares" or (silver and "silverDragonNoFocus" or "rareScannerNoMarks")
            GameTooltip:AddLine(NS.L(empty), 1, 0.82, 0, true)
        end
        GameTooltip:Show()
    end)
    target:SetScript("OnLeave", function() GameTooltip:Hide() end)
    Integration.markButton = target
    return target
end

local rareMacro = {}
local rareMacroName, rareMacroIcon = "Next! Rares", "INV_Misc_Skull_01"
local rareGuard = "/stopmacro [combat]\n"
local rareCallback = "\n/nxt r "

function Integration.SyncMacro(app, entry, enabled)
    if NS.MasterMacro.EditorOpen() then return end
    if not NS.MasterMacro.Available() then return end
    local core = NS.Core
    local key = entry and table.concat(entry.nameList, "\n") or ""
    if key ~= rareMacro.key then rareMacro.key, rareMacro.start = key, nil end
    local keep = entry and core.ValidCurrentTarget(entry, true) and "/stopmacro [exists,nodead]\n" or ""
    local commands, nextIndex = core.EntryMacro(entry, core.TargetFeedbackSettings(app.db, "rare"),
        rareMacro.start, nil, core.MACRO_BYTES - #rareGuard - #keep - #rareCallback - 4)
    local macro = commands and rareGuard .. keep .. commands
    local generation = (rareMacro.generation or 0) % 9999 + 1
    if rareMacro.commands == macro and rareMacro.nextIndex == nextIndex then
        generation = rareMacro.generation or generation
    end
    local text = macro and macro .. rareCallback .. generation or "/stopmacro"
    if #text > core.MACRO_BYTES then text, macro, nextIndex = "/stopmacro", nil, nil end
    if not NS.MasterMacro.SyncModule(app, rareMacroName, rareMacroIcon, "rareMacroBody", text, enabled) then
        rareMacro.body = nil
        return
    end
    rareMacro.commands, rareMacro.body, rareMacro.generation = macro, text, generation
    rareMacro.entry, rareMacro.nextIndex = entry, nextIndex
end

function Integration.CompleteMacro(app, generation)
    if InCombatLockdown() or generation ~= rareMacro.generation or not rareMacro.commands then return end
    local attempted = rareMacro.body
    C_Timer.After(0, function()
        if InCombatLockdown() or attempted ~= rareMacro.body then return end
        if not NS.Core.ValidCurrentTarget(rareMacro.entry, true) then rareMacro.start = rareMacro.nextIndex end
        local entry = Integration.SearchEntry(app)
        Integration.SyncMacro(app, entry, Integration.EnabledProvider(app) ~= nil)
    end)
end

local function canCreateRareMacro(app)
    return Integration.EnabledProvider(app) ~= nil
end

NS.MasterMacro.RegisterResetMacro(rareMacroName, canCreateRareMacro, function(app)
    rareMacro.start, rareMacro.body, rareMacro.commands = nil, nil, nil
    return NS.MasterMacro.SyncModule(app, rareMacroName, rareMacroIcon, "rareMacroBody", "/stopmacro",
        canCreateRareMacro(app), true)
end)

function Integration.SyncMark(app,sampled)
    if InCombatLockdown() or not NS.UI.master then return false end
    Integration.Prepare(app)
    local enabled = Integration.EnabledProvider(app) ~= nil
    local target = Integration.markButton
    local created = not target and enabled
    if created then target = createMarkButton(app) end
    if not target then Integration.SyncMacro(app, nil, false); return false end
    local entry = enabled and Integration.SearchEntry(app,sampled) or nil
    Integration.SyncMacro(app, entry, enabled)
    local inBar = enabled and app.db.rareScannerButton ~= false and NS.UI.TargetBarEnabled(app)
    local layoutChanged = target.inBar ~= inBar
    target.inBar = inBar
    prepareMarkMacro(target, entry, false, app.db)
    if layoutChanged then target:EnableMouse(inBar) end
    if target:IsShown() ~= enabled then target:SetShown(enabled) end
    if created or layoutChanged then NS.UI.LayoutTargetButtons(app) end
    return entry or false
end
