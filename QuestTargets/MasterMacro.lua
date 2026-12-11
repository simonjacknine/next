local _, NS = ...
local Core = NS.Core
local Native = {}
NS.MasterMacro = Native

local NAME = "Next!"
local IDLE = "/stopmacro"
local CALLBACK = "\n/nxt c "
local CALLBACK_BYTES = #CALLBACK + 4
Native.Icon = 135274 -- INV_Sword_04
local keyFrame
local nativeBars = {
    ACTIONBUTTON="ActionButton", MULTIACTIONBAR1BUTTON="MultiBarBottomLeftButton",
    MULTIACTIONBAR2BUTTON="MultiBarBottomRightButton", MULTIACTIONBAR3BUTTON="MultiBarRightButton",
    MULTIACTIONBAR4BUTTON="MultiBarLeftButton", MULTIACTIONBAR5BUTTON="MultiBar5Button",
    MULTIACTIONBAR6BUTTON="MultiBar6Button", MULTIACTIONBAR7BUTTON="MultiBar7Button",
}

local function bodyAt(index)
    local body = GetMacroBody(index)
    return type(body) == "string" and body:gsub("\r\n", "\n"):gsub("\n+$", "") or nil
end

local function accountLimit()
    local constants = Constants and Constants.MacroConsts
    return constants and constants.MAX_ACCOUNT_MACROS or MAX_ACCOUNT_MACROS
end

function Native.Available()
    return type(accountLimit()) == "number"
        and type(GetMacroIndexByName) == "function" and type(GetMacroBody) == "function"
        and type(EditMacro) == "function" and type(CreateMacro) == "function"
end

-- Login events can arrive in different orders. Keep all macro writes behind
-- the same session gate, including setup triggered by integrations.
function Native.DataReady(app)
    return app.loggedIn and app.blizzardVariablesLoaded and app.enteredWorld
end

local function isCharacterMacro(index)
    local limit = accountLimit()
    return type(limit) == "number" and index > limit
end

local moduleSetup = {}

function Native.SyncModule(app, name, icon, field, body, available, resetting)
    if not Native.DataReady(app) or InCombatLockdown() or not Native.Available() then return end
    local index = GetMacroIndexByName(name)
    if index == 0 then
        if not available then return resetting end
        if moduleSetup[field] and not resetting then return end
        moduleSetup[field] = true
        pcall(CreateMacro, name, icon, body, true)
        index = GetMacroIndexByName(name)
        if isCharacterMacro(index) and bodyAt(index) == body then
            app.db[field] = body
            return true
        end
        return
    end
    if not isCharacterMacro(index) or type(app.db[field]) ~= "string" then return end
    local current = bodyAt(index)
    if not current or (not resetting and current ~= app.db[field]) then return end
    if current ~= body then
        pcall(EditMacro, index, nil, nil, body)
        if bodyAt(index) ~= body then return end
    end
    app.db[field] = body
    return true
end

local function ownsMacro(app, index)
    return isCharacterMacro(index) and type(app.db.masterMacroBody) == "string"
        and bodyAt(index) == app.db.masterMacroBody
end

local function ownershipProblem(app, index)
    if index == 0 then return "masterMacroMissing" end
    if isCharacterMacro(index) and type(app.db.masterMacroBody) == "string" then return "masterMacroEdited" end
    return "masterMacroConflict"
end

local function reportProblem(problem)
    if Native.problem == problem then return end
    Native.problem = problem
    if problem then print("|cffffd100" .. NS.L("title") .. ":|r " .. NS.L(problem)) end
end

function Native.OwnedIndex(app)
    if not Native.Available() then return end
    local index = GetMacroIndexByName(NAME)
    if ownsMacro(app, index) then return index end
end

-- The macro cache and SavedVariables can be restored from different sessions.
-- Rebuild the candidate with our normal generator so every command, condition
-- and target name must match before recovering the macro at login.
local function generatedRevision(body)
    if type(body) ~= "string" or #body > Core.MACRO_BYTES then return end
    local commands, revision = body:match("^(.-)\n/nxt c ([1-9]%d?%d?%d?)$")
    if not commands then return end
    local keep = commands:match("^(/stopmacro %[[^\n]+%]\n)")
    if keep ~= "/stopmacro [exists,harm,nodead]\n" and keep ~= "/stopmacro [exists,noharm,nodead]\n" then keep = "" end
    local names, hostile = {}, {}
    for target, cleanup in commands:gmatch("\n/targetexact ([^\n]+)\n/cleartarget ([^\n]+)") do
        local name = target:gsub("^%[noexists%] ", "")
        if Core.SafeName(name) ~= name then return end
        names[#names + 1] = name
        hostile[name] = cleanup == "[dead][noharm]"
    end
    if not names[1] then return end
    local budget = Core.MACRO_BYTES - CALLBACK_BYTES - #keep
    local ping = "\n" .. Core.PingCommand() .. " "
    local legacy = "\n/ping "
    local old = commands:find(legacy .. "[@target,", 1, true)
    if old and ping ~= legacy then
        -- Compare pre-localization macros with today's generator at the same byte boundary.
        commands = commands:sub(1, old - 1) .. ping .. commands:sub(old + #legacy)
        budget = budget + #ping - #legacy
    end
    local icon = tonumber(commands:match("\n/tm [^\n]+ !([1-8])$"))
    local settings = {autoMark=icon ~= nil, markerIcon=icon, autoPing=commands:find(ping, 1, true)}
    local friendly = commands:find(ping .. "[@target,exists,nodead]", 1, true)
        or commands:find("\n/tm [exists,nodead]", 1, true)
    local rebuilt
    if commands:find("\n/targetexact [noexists] ", 1, true) then
        rebuilt = Core.EntryMacro({name=names[1], names={}, nameList=names, hostileOnlyNames=hostile,
            finisherNames=friendly and {[names[1]]=true}, fixedOrder=true, distanceOrder=true}, settings, nil, nil, budget)
    else
        rebuilt = Core.Macro(names[1], settings, friendly, budget, hostile[names[1]])
    end
    if rebuilt and keep .. rebuilt == commands then return revision end
end

local function edit(app, index, body, force)
    if force or body ~= app.db.masterMacroBody then
        pcall(EditMacro, index, nil, nil, body)
        if bodyAt(index) ~= body then return false end
        app.db.masterMacroBody = body
    end
    return true
end

function Native.Sync(app, entry)
    if not Native.DataReady(app) or InCombatLockdown() or not app.db.masterMacroEnabled or not Native.Available() then return end
    local index = GetMacroIndexByName(NAME)
    if not ownsMacro(app, index) then
        Native.ready = nil
        reportProblem(ownershipProblem(app, index))
        return
    end

    NS.Proximity.Order(entry)
    local names = entry and entry.nameList or {}
    local key = table.concat(names, "\n") .. "\0" .. (entry and entry.mobCount or 0)
    if Native.key ~= key then
        Native.key, Native.startIndex, Native.finisherIndex = key, nil, nil
    end

    local settings = Core.TargetFeedbackSettings(app.db, "master")
    local keep = ""
    if entry and Core.ValidCurrentTarget(entry) then
        local hostile = UnitCanAttack("player", "target")
        if Core.Readable(hostile) then
            keep = hostile and "/stopmacro [exists,harm,nodead]\n"
                or "/stopmacro [exists,noharm,nodead]\n"
        end
    end
    local macro, nextIndex, nextFinisher = Core.EntryMacro(entry, settings,
        Native.startIndex, Native.finisherIndex, Core.MACRO_BYTES - CALLBACK_BYTES - #keep)
    if not macro or #macro + CALLBACK_BYTES + #keep > Core.MACRO_BYTES then
        reportProblem(not edit(app, index, IDLE) and "masterMacroFailed" or nil)
        Native.ready = nil
        return
    end
    macro = keep .. macro
    local ready = Native.ready
    if ready and ready.macro == macro and ready.key == key
        and ready.nextIndex == nextIndex and ready.nextFinisher == nextFinisher then
        ready.entry = entry
        reportProblem(nil)
        return
    end
    local generation = (Native.generation or 0) % 9999 + 1
    local body = macro .. CALLBACK .. generation
    if not edit(app, index, body) then
        Native.ready = nil
        reportProblem("masterMacroFailed")
        return
    end
    reportProblem(nil)
    Native.generation = generation
    Native.ready = {generation=generation, macro=macro, body=body, key=key, entry=entry,
        nextIndex=nextIndex, nextFinisher=nextFinisher}
end

function Native.Toggle(app, enable, deferRefresh)
    if not Native.DataReady(app) or not Native.Available() then return "masterMacroUnavailable" end
    if InCombatLockdown() then return "commandCombat" end
    local index = GetMacroIndexByName(NAME)
    if not enable then
        if ownsMacro(app, index) and not edit(app, index, IDLE) then return "masterMacroFailed" end
        app.db.masterMacroEnabled = false
        Native.ready, Native.pending, Native.key = nil, nil, nil
        reportProblem(nil)
        if keyFrame then keyFrame:Hide() end
        NS.PickerLaunchers.Sync(app)
        return "masterMacroDisabled"
    end
    if index > 0 and not ownsMacro(app, index) then return ownershipProblem(app, index) end
    if index == 0 then
        pcall(CreateMacro, NAME, Native.Icon, IDLE, true)
        index = GetMacroIndexByName(NAME)
        if not isCharacterMacro(index) or bodyAt(index) ~= IDLE then return "masterMacroFailed" end
        app.db.masterMacroBody = IDLE
        Native.key, Native.ready = nil, nil
    end
    app.db.masterMacroEnabled = true
    if not deferRefresh then app:Refresh(false) end
    return "masterMacroEnabled"
end

function Native.Repair(app, deferRefresh)
    if not Native.DataReady(app) or not Native.Available() then return "masterMacroUnavailable" end
    if InCombatLockdown() then return "commandCombat" end
    local index = GetMacroIndexByName(NAME)
    if index == 0 or ownsMacro(app, index) then return Native.Toggle(app, true, deferRefresh) end
    if not isCharacterMacro(index) or type(app.db.masterMacroBody) ~= "string" then return "masterMacroConflict" end
    if not edit(app, index, IDLE, true) then return "masterMacroFailed" end
    Native.ready, Native.pending, Native.key = nil, nil, nil
    return Native.Toggle(app, true, deferRefresh)
end

function Native.ResetAll(app)
    if not Native.DataReady(app) or not Native.Available() or InCombatLockdown() then return end
    Native.ready, Native.pending, Native.key = nil, nil, nil
    local failures = {}
    local masterRestored
    if app.db.masterMacroEnabled == false then
        masterRestored = Native.SyncModule(app, NAME, Native.Icon, "masterMacroBody", IDLE, false, true)
    else
        masterRestored = Native.Repair(app, true) == "masterMacroEnabled"
    end
    if not masterRestored then failures[#failures + 1] = NAME end
    local itemTree = NS.ItemTree.ResetMacro(app)
    if itemTree then failures[#failures + 1] = itemTree end
    local personal = NS.MyTargets.ResetMacro(app)
    if personal then failures[#failures + 1] = personal end
    local rares = NS.RareScanner.ResetMacro(app)
    if rares then failures[#failures + 1] = rares end
    app:Refresh(false)
    return failures
end

function Native.Initialize(app)
    if not Native.DataReady(app) or not app.db or app.masterMacroInitialized or InCombatLockdown() or not Native.Available() then return end
    app.masterMacroInitialized = true
    if app.db.masterMacroEnabled == nil then
        local status = Native.Toggle(app, true, true)
        if status ~= "masterMacroEnabled" then reportProblem(status) end
    end
    local index = Native.OwnedIndex(app)
    if not index and app.db.masterMacroEnabled and GetMacroInfo then
        local cached = GetMacroIndexByName(NAME)
        if isCharacterMacro(cached) then
            local name, icon = GetMacroInfo(cached)
            local saved = app.db.masterMacroBody
            if name == NAME and icon == Native.Icon and type(saved) == "string" then
                local current = bodyAt(cached)
                local revision, previous = generatedRevision(current), generatedRevision(saved)
                if revision and (previous or saved == IDLE) and revision ~= previous then
                    app.db.masterMacroBody = current
                    Native.generation = tonumber(revision)
                    index = cached
                end
            end
        end
    end
    if index and GetMacroInfo and not app.db.masterMacroIconUpdated then
        local _, icon = GetMacroInfo(index)
        if icon == 134400 then
            pcall(EditMacro, index, nil, Native.Icon)
            icon = select(2, GetMacroInfo(index))
        end
        app.db.masterMacroIconUpdated = icon ~= nil and icon ~= 134400 or nil
    end
end

local modifiers = { LCTRL=true, RCTRL=true, LALT=true, RALT=true, LSHIFT=true, RSHIFT=true }
local function keyAction(key)
    if not key or modifiers[key] then return end
    local binding = (IsControlKeyDown() and "CTRL-" or "") .. (IsAltKeyDown() and "ALT-" or "")
        .. (IsShiftKeyDown() and "SHIFT-" or "") .. key
    local action = GetBindingAction(binding, true)
    if type(action) ~= "string" then return end
    local bar, number = action:match("^([A-Z%d]+BUTTON)(%d+)$")
    local prefix = nativeBars[bar]
    local button = prefix and _G[prefix .. number]
    if button and button:IsVisible() and button.GetPagedID then return button:GetPagedID() end
end

function Native.TogglePositionTrial(app)
    if InCombatLockdown() then return "commandCombat" end
    if not app.db.masterMacroEnabled or not Native.Available()
        or not GetBindingAction or not GetActionInfo then return "masterMacroPositionUnavailable" end
    if not keyFrame then
        local frame = CreateFrame("Frame", nil, UIParent)
        if not frame.SetPropagateKeyboardInput then return "masterMacroPositionUnavailable" end
        frame:SetPropagateKeyboardInput(true)
        frame:SetScript("OnKeyDown", function(_, key)
            if InCombatLockdown() or app.dirty or not app.db.masterMacroEnabled
                or (GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()) then return end
            local slot = keyAction(key)
            if type(slot) ~= "number" then return end
            local kind, id = GetActionInfo(slot)
            if kind ~= "macro" or id ~= GetMacroIndexByName(NAME) or not ownsMacro(app, id) then return end
            local before = app.db.masterMacroBody
            if NS.Proximity.Sample() then NS.MasterMacro.Sync(app, NS.UI.master.entry) end
            Native.positionGeneration = before ~= app.db.masterMacroBody and Native.generation or nil
            Native.positionUsedNewBody = nil
        end)
        frame:EnableKeyboard(true)
        frame:Hide()
        keyFrame = frame
    end
    keyFrame:SetShown(not keyFrame:IsShown())
    return keyFrame:IsShown() and "masterMacroPositionOn" or "masterMacroPositionOff"
end

function Native.Confirm()
    local pending = Native.pending
    if not pending or InCombatLockdown() then return end
    if Core.SearchMacroMatches(pending.ready.entry, pending.ready.body) then pending.selected = true end
end

function Native.QueueSync(app, refreshSources)
    if InCombatLockdown() or not app.db or not app.db.masterMacroEnabled then return end
    Native.refreshSources = Native.refreshSources or refreshSources
    if Native.targetUpdateScheduled then return end
    Native.targetUpdateScheduled = true
    -- Let the secure click finish before changing the action bar macro.
    C_Timer.After(0, function()
        local sources = Native.refreshSources
        Native.refreshSources = nil
        Native.targetUpdateScheduled = nil
        if app.dirty or not NS.UI.master then return end
        if Native.pending then
            if sources then Native.QueueSync(app, true) end
        elseif sources then NS.RestedXP.Sync(app)
        else Native.Sync(app, NS.UI.master.entry) end
    end)
end

function Native.TargetChanged(app)
    Native.Confirm()
    Native.QueueSync(app)
end

function Native.Completed(app, generation)
    local ready = Native.ready
    if not app.db or not app.db.masterMacroEnabled or not ready or InCombatLockdown()
        or not Native.Available() or not ownsMacro(app, GetMacroIndexByName(NAME)) then return end
    if Native.positionGeneration then
        Native.positionUsedNewBody = generation == Native.positionGeneration
        Native.positionGeneration = nil
    end
    if generation ~= ready.generation then return end
    local pending = {ready=ready}
    Native.pending = pending
    C_Timer.After(0, function()
        if Native.pending ~= pending then return end
        Native.Confirm()
        Native.pending = nil
        if Native.ready ~= ready or app.dirty or InCombatLockdown() then return end
        local names = {}
        for line in (ready.macro .. "\n"):gmatch("/targetexact ([^\n]+)\n") do
            names[#names + 1] = (line:gsub("^%[noexists%] ", ""))
        end
        Native.lastResult = {selected=pending.selected == true, commands=table.concat(names, ", ")}
        if not pending.selected then
            Native.startIndex, Native.finisherIndex = ready.nextIndex, ready.nextFinisher
        end
        Native.Sync(app, NS.UI.master.entry)
    end)
end
