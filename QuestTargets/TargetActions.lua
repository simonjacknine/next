local _, NS = ...
local Core, UI, Proximity, Sources = NS.Core, NS.UI, NS.Proximity, NS.TargetSources
local Actions = {}
NS.TargetActions = Actions

local function rankedEntry(app, base, bound, rareEntry, previous)
    local personal = base and NS.MyTargets.Enabled(app) and app.db.myTargets
    local title = base and "active" or Sources.boundSource.binding.title
    return NS.TargetEngine.Rank(base, previous, NS.L(title), personal,
        Sources.Collect, app, base, bound, rareEntry)
end

local function clickMacro(app, button, base, setting)
    Proximity.Sample()
    local bound
    if not base and NS.SamplePilotGuide then NS.SamplePilotGuide(false, true) end
    if not base or app.db.masterAllModules ~= false then
        bound = Sources.BoundTargets(app, UI.master.defaultEntry)
    end
    local entry = rankedEntry(app, base, bound, nil, button.entry)
    button.entry = entry
    local settings = setting == "master" and UI.MasterSettings(app) or Core.TargetFeedbackSettings(app.db, setting)
    return Core.ClickMacro(entry, {}, settings, button, nil, true)
end

local function prepareCombatMacro(app, button, setting)
    local settings = Core.TargetFeedbackSettings(app.db, setting)
    local entry = button.entry
    local macro
    if entry and Core.ValidCurrentTarget(entry) then
        macro = Core.MarkerMacro(settings, true, entry.finisherNames[Core.SafeName(UnitName("target"))])
    else
        macro = Core.EntryMacro(entry, settings)
    end
    if button:GetAttribute("macrotext1") ~= macro then button:SetAttribute("macrotext1", macro) end
end

local function createBindingTarget(binding)
    local button = CreateFrame("Button", binding.name, UIParent, "SecureActionButtonTemplate")
    button:RegisterForClicks("LeftButtonUp")
    button:SetAttribute("type1", "macro")
    button:SetAttribute("useOnKeyDown", false)
    button:SetSize(1, 1)
    button:SetPoint("CENTER", UI.master, "CENTER")
    button:SetAlpha(0)
    button:EnableMouse(false)
    button:SetScript("PreClick", function(self, mouseButton, down)
        if mouseButton ~= "LeftButton" or down then return end
        local app = NS.app
        if InCombatLockdown() then
            Core.PrepareDeadTargetSound(self:GetAttribute("macrotext1"), app.db)
        else
            Core.SetClickMacro(self, clickMacro(app, self, nil, binding.feedback), app.db)
            NS.MasterMacro.QueueSync(app, true)
        end
    end)
    button:SetScript("PostClick", function(self, mouseButton, down)
        if mouseButton ~= "LeftButton" or down or InCombatLockdown() then return end
        Core.RecordClickResult()
        prepareCombatMacro(NS.app, self, binding.feedback)
    end)
    return button
end

function Actions.SyncMaster(app)
    if InCombatLockdown() or not app.db or not UI.master then return end
    local entry = UI.master.entry
    if not app.db.masterMacroEnabled then
        -- A passive guide update must not overwrite an active button search
        -- with the first page when there is no managed action-bar slot.
        if UI.master.searchPass and entry and not Core.ValidCurrentTarget(entry) then
            UI.ArmMaster(app, entry)
        else
            prepareCombatMacro(app, UI.master, "master")
        end
    end
    NS.MasterMacro.Sync(app, entry)
end

-- A single source snapshot feeds both the master and the guide-only binding.
function Actions.Sync(app, rareEntry)
    if InCombatLockdown() or not app.db or not UI.master then return end
    if NS.SamplePilotGuide then NS.SamplePilotGuide(true) end
    local master = UI.master
    local bound = Sources.BoundTargets(app, master.defaultEntry, true)
    if app.db.masterMacroEnabled then Proximity.Sample() end
    master.entry = rankedEntry(app, master.defaultEntry, bound, rareEntry, master.entry)
    Actions.SyncMaster(app)

    local source = Sources.boundSource
    if not source then return end
    source.active = bound ~= nil
    if source.active and not source.button then source.button = createBindingTarget(source.binding) end
    local button = source.button
    if button then
        button.entry = bound and rankedEntry(app, nil, bound, nil, button.entry) or nil
        prepareCombatMacro(app, button, source.binding.feedback)
        if button:IsShown() ~= source.active then button:SetShown(source.active) end
    end
end

function Actions.MasterAction(app)
    if NS.SamplePilotGuide and app.db.masterAllModules ~= false then NS.SamplePilotGuide() end
    return clickMacro(app, UI.master, UI.master.defaultEntry, "master")
end

-- Each action owns one callback code and a lazily created bar button.
-- The bar is ordered independently of source ranking and refresh order.
local commands, bar = {}, {}

function Actions.Register(code, owner, field)
    if commands[code] then return false end
    commands[code] = owner
    if field then bar[#bar + 1] = {owner=owner, field=field} end
    return true
end

function Actions.Complete(app, code, generation)
    local owner = commands[code]
    if owner and app.db then owner.CompleteMacro(app, generation) end
end

function Actions.PlaceButtons(place)
    for _, action in ipairs(bar) do
        local button = action.owner[action.field]
        if button and button.inBar then place(button) end
    end
end

function Actions.TargetChanged(app)
    NS.MasterMacro.TargetChanged(app)
    for _, action in ipairs(bar) do
        if action.owner.TargetChanged then action.owner.TargetChanged(app) end
    end
end

function Actions.Refresh(app, idle)
    if NS.SamplePilotGuide then NS.SamplePilotGuide() end
    local _, sampled = NS.SourceRegistry.Flush()
    Sources.SyncTrackers(app, idle)
    local rareEntry = Sources.RefreshButtons(app, nil, sampled)
    Actions.Sync(app, rareEntry)
    NS.TargetPicker.Prepare(app)
end
