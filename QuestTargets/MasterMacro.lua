local _, NS = ...
local Core = NS.Core
local Native = {}
NS.MasterMacro = Native

local NAME = "Next!"
local IDLE = "/stopmacro"
local PREPARE = "/nxt prepare\n"
-- Read-only signature of 1.9.10/11 macros. Never publish a script command.
local LEGACY_PREPARE = "/run Next_Prepare()\n"
local CALLBACK = "/nxt c "
local CALLBACK_BYTES = 1 + #CALLBACK + 4 -- newline and maximum generation digits
-- Leave identical room for full names, guards and feedback on every input.
Native.CommandBytes = Core.MACRO_BYTES - #PREPARE - CALLBACK_BYTES
Native.Icon = 135274 -- INV_Sword_04

function Native.NormalizeBody(body)
    if not Core.Readable(body) or type(body) ~= "string" then return nil end
    return (body:gsub("\r\n", "\n"):gsub("\n+$", ""))
end

local function bodyAt(index)
    return Native.NormalizeBody(GetMacroBody(index))
end
Native.BodyAt = bodyAt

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

-- A background write can make Blizzard reload even an unrelated macro draft.
-- Regular polling rebuilds each macro from current targets once the editor closes.
function Native.EditorOpen()
    return MacroFrame and MacroFrame:IsShown()
end

local function isCharacterMacro(index)
    local limit = accountLimit()
    return type(limit) == "number" and index > limit
end

-- Only verified macro bodies are persisted. Retry deadlines are session-local.
local retry, macroRevision = {}, 0
-- Confirm each module independently, in the same character slot.
local pendingEdits = {}
local EDIT_RETRY_SECONDS = 5
local resetMacros = {}
local resetCreations
local capacityCheckAt
local fullNoticeShown

local function showSlotNotice(dialog, text)
    if not StaticPopupDialogs or type(StaticPopup_Show) ~= "function" then return end
    StaticPopupDialogs[dialog] = {
        text=text, button1=OKAY or "OK", timeout=0, whileDead=true, hideOnEscape=true,
    }
    return StaticPopup_Show(dialog) ~= nil
end

function Native.MacrosUpdated()
    -- Our own writes also fire this event. Record it without triggering
    -- another write; the next sync checks ownership, combat and the editor.
    capacityCheckAt = nil
    macroRevision = macroRevision + 1
end

local function freeCharacterSlots()
    local constants = Constants and Constants.MacroConsts
    local limit = constants and constants.MAX_CHARACTER_MACROS or MAX_CHARACTER_MACROS
    if type(limit) ~= "number" or limit <= 0 or type(GetNumMacros) ~= "function" then return end
    local ok, _, used = pcall(GetNumMacros)
    if ok and type(used) == "number" and used >= 0 then return math.max(0, limit - used) end
end

local function hasCharacterSlot(now, explicit)
    if not explicit and capacityCheckAt and now < capacityCheckAt then return false end
    local free = freeCharacterSlots()
    -- Only a known full character tab blocks the protected creation attempt.
    if free ~= 0 then
        capacityCheckAt = nil
        return true
    end
    -- Recheck on UPDATE_MACROS, or eventually even if a client misses it.
    capacityCheckAt = now + 30
    if not fullNoticeShown then
        fullNoticeShown = showSlotNotice("NEXT_CHARACTER_MACROS_FULL",
            NS.L("characterMacrosFull"):format(NS.L("buttonsBar"), NS.L("resetMacros")))
    end
    return false
end

-- The name index can disappear during an edit. Evidence from the old slot
-- can keep a write pending, but never establishes ownership by itself.
local function waitingForIndex(name, write)
    local named
    if type(GetMacroInfo) == "function" then
        local ok, slotName = pcall(GetMacroInfo, write.index)
        if ok and Core.Readable(slotName) and slotName and slotName ~= "" then
            if slotName ~= name then return false end
            named = true
        end
    end
    local current = bodyAt(write.index)
    if current and current ~= "" then return current == write.body or current == write.previous end
    -- If all slot evidence disappeared after an update, respect the deletion.
    return named or (macroRevision == write.revision and GetTime() < write.retryAt)
end

function Native.SetupIndex(app, name, field)
    local index = GetMacroIndexByName(name)
    local write = pendingEdits[name]
    if write then
        pendingEdits[name] = nil
        if index == 0 and app.db[field] == write.previous and waitingForIndex(name, write) then
            pendingEdits[name] = write
        elseif index == write.index and isCharacterMacro(index) and app.db[field] == write.previous then
            local current = bodyAt(index)
            if current == write.body then
                app.db[field] = current
            elseif not current or current == "" or (current == write.previous and GetTime() < write.retryAt) then
                -- Wait for the next out-of-combat poll. Retry a lost write
                -- only if the previous owned text is still there after timeout.
                pendingEdits[name] = write
            end
            -- Any other readable text invalidates the write permanently.
        end
    end
    local pending = retry[name]
    if pending and pending.index and index > 0 then
        local current = bodyAt(index)
        if index == pending.index and current == pending.body then
            app.db[field] = current
            retry[name] = nil
            if resetCreations then resetCreations[name] = true end
        elseif index ~= pending.index or (current and current ~= "") then
            pending.index, pending.body = nil, nil
        else
            pending.seen, pending.revision = true, macroRevision
        end
    end
    return index
end

local function createCharacter(app, name, icon, field, body, explicit)
    local now = GetTime()
    local pending = retry[name]
    -- A returned slot is already allocated, even before name lookup sees it.
    if pendingEdits[name] or (pending and pending.index) then return end
    if not explicit and (app.db[field] or (pending and now < pending.after)) then return end
    if not hasCharacterSlot(now, explicit) then return end

    local delay = pending and math.min(pending.delay * 2, 60) or 5
    pending = {after=now + delay, delay=delay}
    retry[name] = pending
    local ok, created = pcall(CreateMacro, name, icon, body, true)
    if not ok then return end
    local index = GetMacroIndexByName(name)
    local current = isCharacterMacro(index) and bodyAt(index) or nil
    if type(created) == "number" and isCharacterMacro(created) then
        if index == 0 or (index == created and (not current or current == "")) then
            -- The slot was allocated, but the client hasn't exposed its body yet.
            pending.index, pending.body = created, body
            pending.seen, pending.revision = index == created, macroRevision
        end
        if index ~= created then return end
    end
    if not current or current ~= body then return end
    app.db[field] = body
    retry[name] = nil
    if resetCreations then resetCreations[name] = true end
    return true
end

function Native.EditPending(name)
    return pendingEdits[name] ~= nil
end

function Native.WriteOwned(app, name, field, index, body, force)
    local pendingEdit = pendingEdits[name]
    if pendingEdit then
        -- A persistently blank slot may be an intentional manual edit.
        -- Only an explicit repair may replace it after the readback grace period.
        if not force or GetTime() < pendingEdit.retryAt or bodyAt(index) ~= "" then return end
        pendingEdits[name] = nil
    end
    if force or body ~= app.db[field] then
        local ok, slot = pcall(EditMacro, index, nil, nil, body)
        if not ok or (type(slot) == "number" and slot ~= index and (name == NAME or isCharacterMacro(slot))) then return false end
        local lookup = GetMacroIndexByName(name)
        if lookup ~= 0 and lookup ~= index then return false end
        local current = bodyAt(index)
        if lookup == 0 or current ~= body then
            if current and current ~= "" and current ~= body and current ~= app.db[field] then return false end
            pendingEdits[name] = {index=index, body=body, previous=app.db[field],
                revision=macroRevision, retryAt=GetTime() + EDIT_RETRY_SECONDS}
            return
        end
        app.db[field] = body
    end
    return true
end

function Native.SyncModule(app, name, icon, field, body, available, resetting)
    if not Native.DataReady(app) or InCombatLockdown() or Native.EditorOpen() or not Native.Available() then return end
    local index = Native.SetupIndex(app, name, field)
    if index == 0 then
        if not available then return resetting end
        return createCharacter(app, name, icon, field, body, resetting)
    end
    if not isCharacterMacro(index) or type(app.db[field]) ~= "string" then return end
    local current = bodyAt(index)
    if not current or (not resetting and current ~= app.db[field]) then return end
    return Native.WriteOwned(app, name, field, index, body, resetting and current ~= body)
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
    -- Validate each cached page with the byte budget it was generated with.
    local first = commands:match("^([^\n]+\n)")
    local prepared = first == PREPARE or first == LEGACY_PREPARE
    local prefixBytes = prepared and #first or 0
    commands = commands:sub(prefixBytes + 1)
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
    local budget = Core.MACRO_BYTES - CALLBACK_BYTES - prefixBytes - #keep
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
    -- The cached page may have been written in a different input mode.
    settings.startEmpty = prepared and keep == ""
        and commands:find(Core.EMPTY_TARGET_GUARD .. "\n/targetexact ", 1, true) == 1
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
    return Native.WriteOwned(app, NAME, "masterMacroBody", index, body, force)
end

local function writableSlot(app)
    if Native.EditorOpen() then return end
    if not Native.DataReady(app) or InCombatLockdown() or not Native.Available() then return end
    if not app.db.masterMacroEnabled and not pendingEdits[NAME] then return end
    local index = Native.SetupIndex(app, NAME, "masterMacroBody")
    local pendingEdit = pendingEdits[NAME]
    if pendingEdit then
        if GetTime() >= pendingEdit.retryAt then reportProblem("masterMacroFailed") end
        return
    end
    if not app.db.masterMacroEnabled then
        -- An earlier target edit may have been in flight when the player
        -- switched off. Finish disabling only after verifying that edit.
        if ownsMacro(app, index) then
            reportProblem(edit(app, index, IDLE) == false and "masterMacroFailed" or nil)
        end
        return
    end
    if not app.masterMacroInitialized then
        -- The slot may have appeared between the login events and first refresh.
        -- Never suggest repairing an unreadable body. Confirm a missing slot twice.
        if index > 0 then
            Native.Initialize(app)
            if not app.masterMacroInitialized then return end
        elseif not Native.missingAtLogin then
            Native.missingAtLogin = true
            return
        end
    end
    if not ownsMacro(app, index) then
        Native.ready = nil
        if retry[NAME] and retry[NAME].index then return end
        reportProblem(ownershipProblem(app, index))
        return
    end

    return index
end

-- Keep line one stable across edits. A live slot with no candidates still
-- needs that line so a guide change can be seen before the next poll.
local function publish(app, index, macro, entry, nextIndex, nextFinisher)
    if not macro or #macro > Native.CommandBytes then
        local written = edit(app, index, PREPARE .. IDLE)
        reportProblem(written == false and "masterMacroFailed" or nil)
        Native.ready = nil
        return
    end
    local ready = Native.ready
    if ready and ready.body == app.db.masterMacroBody and ready.macro == macro then
        ready.entry, ready.nextIndex, ready.nextFinisher = entry, nextIndex, nextFinisher
        reportProblem(nil)
        return ready
    end
    local generation = (Native.generation or 0) % 9999 + 1
    local commands = macro == "" and "" or macro .. "\n"
    local body = PREPARE .. commands .. CALLBACK .. generation
    local written = edit(app, index, body)
    if not written then
        Native.ready = nil
        reportProblem(written == false and "masterMacroFailed" or nil)
        return
    end
    reportProblem(nil)
    Native.generation = generation
    Native.ready = {generation=generation, macro=macro, body=body, entry=entry,
        nextIndex=nextIndex, nextFinisher=nextFinisher}
    return Native.ready
end

function Native.Sync(app, entry)
    if not app.db or not NS.UI.master or InCombatLockdown() then return end
    if not app.db.masterMacroEnabled then
        if pendingEdits[NAME] then writableSlot(app) end
        return
    end
    local macro, nextIndex, nextFinisher = NS.UI.ArmMaster(app, entry)
    local index = writableSlot(app)
    if not index then return end
    publish(app, index, macro, entry, nextIndex, nextFinisher)
end

-- Called by the first line of the owned Next! macro. Lua only prepares the
-- remaining lines. WoW itself executes the target commands in this activation.
function Native.Prepare(app)
    local master = NS.UI.master
    if not app or not app.db or not app.db.masterMacroEnabled or not master then return end
    if InCombatLockdown() then
        Core.PrepareDeadTargetSound(app.db.masterMacroBody, app.db)
        return
    end
    local index = writableSlot(app)
    if not index then return end
    local macro, attempt = NS.UI.PrepareMaster(app)
    local ready = publish(app, index, macro, master.entry)
    if not ready then return end
    ready.live = {attempt=attempt, click=Core.lastClick}
    Core.PrepareDeadTargetSound(macro, app.db)
end

function Native.Toggle(app, enable, deferRefresh, automatic)
    if Native.EditorOpen() then return "macroEditorOpen" end
    if not Native.DataReady(app) or not Native.Available() then return "masterMacroUnavailable" end
    if InCombatLockdown() then return "commandCombat" end
    local index = Native.SetupIndex(app, NAME, "masterMacroBody")
    if not enable then
        if ownsMacro(app, index) and edit(app, index, IDLE) == false then return "masterMacroFailed" end
        app.db.masterMacroEnabled = false
        Native.ready, Native.pending = nil, nil
        reportProblem(nil)
        NS.PickerLaunchers.Sync(app)
        return pendingEdits[NAME] and "masterMacroPending" or "masterMacroDisabled"
    end
    if not pendingEdits[NAME] and index > 0 and not ownsMacro(app, index) then return ownershipProblem(app, index) end
    if not pendingEdits[NAME] and index == 0 then
        if not createCharacter(app, NAME, Native.Icon, "masterMacroBody", IDLE, not automatic) then
            return "masterMacroFailed"
        end
        Native.ready = nil
    end
    app.db.masterMacroEnabled = true
    if not deferRefresh then app:Refresh(false) end
    return pendingEdits[NAME] and "masterMacroPending" or "masterMacroEnabled"
end

function Native.Repair(app, deferRefresh)
    if Native.EditorOpen() then return "macroEditorOpen" end
    if not Native.DataReady(app) or not Native.Available() then return "masterMacroUnavailable" end
    if InCombatLockdown() then return "commandCombat" end
    local index = Native.SetupIndex(app, NAME, "masterMacroBody")
    if index == 0 or ownsMacro(app, index) then return Native.Toggle(app, true, deferRefresh) end
    if not isCharacterMacro(index) or type(app.db.masterMacroBody) ~= "string" then return "masterMacroConflict" end
    if not edit(app, index, IDLE, true) then return "masterMacroFailed" end
    Native.ready, Native.pending = nil, nil
    return Native.Toggle(app, true, deferRefresh)
end

-- A timeout or spare capacity alone is not proof of deletion. Only an
-- explicit reset may release an allocation that was actually seen and
-- subsequently disappeared from both the name and slot APIs.
local function allocationGone(name, pending)
    if not pending.index or not pending.seen or pending.revision == macroRevision
        or GetMacroIndexByName(name) ~= 0 or type(GetMacroInfo) ~= "function" then return false end
    local ok, slotName = pcall(GetMacroInfo, pending.index)
    if not ok or not Core.Readable(slotName) or slotName == name then return false end
    return (type(slotName) == "string" and slotName ~= "") or (slotName == nil and bodyAt(pending.index) == nil)
end

local function missingSlot(name, enabled)
    local pending = retry[name]
    if not enabled or (pending and pending.index) or GetMacroIndexByName(name) ~= 0 then return 0 end
    local write = pendingEdits[name]
    return write and waitingForIndex(name, write) and 0 or 1
end

function Native.RegisterResetMacro(name, canCreate, restore)
    resetMacros[#resetMacros + 1] = {name=name, canCreate=canCreate, restore=restore}
end

Native.RegisterResetMacro(NAME, function(app) return app.db.masterMacroEnabled ~= false end, function(app)
    local restored
    if app.db.masterMacroEnabled == false then
        restored = Native.SyncModule(app, NAME, Native.Icon, "masterMacroBody", IDLE, false, true)
    else
        restored = Native.Repair(app, true) == "masterMacroEnabled"
    end
    if restored or (retry[NAME] and retry[NAME].index) then reportProblem(nil) end
    return restored
end)

function Native.CheckResetSlots(app)
    if not Native.DataReady(app) or not Native.Available() then return false end
    local needed = 0
    for _, macro in ipairs(resetMacros) do
        needed = needed + missingSlot(macro.name, macro.canCreate(app))
    end
    if needed > 0 then
        local free = freeCharacterSlots()
        if free and free < needed then
            showSlotNotice("NEXT_RESET_MACROS_SPACE", NS.L("resetMacroSpace"):format(needed, free, needed - free))
            return false
        end
    end
    return true
end

local function restoreMacros(app)
    local failed = {}
    for _, macro in ipairs(resetMacros) do
        if not macro.restore(app) then failed[#failed + 1] = macro.name end
    end
    app:Refresh(false)
    return failed
end

function Native.ResetAll(app)
    if Native.EditorOpen() then return nil, "macroEditorOpen" end
    if not Native.DataReady(app) or not Native.Available() or InCombatLockdown() then return end
    for name, pending in pairs(retry) do
        if allocationGone(name, pending) then retry[name] = nil end
    end
    if not Native.CheckResetSlots(app) then return end
    Native.ready, Native.pending = nil, nil
    local failures, created = {}, {}
    local creations = {}
    resetCreations = creations
    local ok, failed = pcall(restoreMacros, app)
    resetCreations = nil
    if not ok then error(failed, 0) end
    for name in pairs(creations) do created[#created + 1] = name end
    table.sort(created, function(a, b)
        if a == NAME then return b ~= NAME end
        if b == NAME then return false end
        return a < b
    end)
    local waiting, unconfirmed = {}, {}
    for name, request in pairs(retry) do
        if request.index then unconfirmed[name] = true end
    end
    for name in pairs(pendingEdits) do
        if not creations[name] then unconfirmed[name] = true end
    end
    for name in pairs(unconfirmed) do waiting[#waiting + 1] = name end
    table.sort(waiting)
    for _, name in ipairs(failed) do
        if not creations[name] and not unconfirmed[name] then failures[#failures + 1] = name end
    end
    return failures, nil, created, waiting
end

function Native.Initialize(app)
    if not Native.DataReady(app) or not app.db or app.masterMacroInitialized or InCombatLockdown() or not Native.Available() then return end
    if Native.EditorOpen() then return end
    if app.db.masterMacroEnabled == nil then
        local status = Native.Toggle(app, true, true, true)
        if status ~= "masterMacroEnabled" then
            if retry[NAME] and retry[NAME].index then return end
            reportProblem(status)
            return
        end
        reportProblem(nil)
    end
    local cached = GetMacroIndexByName(NAME)
    local index = ownsMacro(app, cached) and cached or nil
    local saved = app.db.masterMacroBody
    if not index and app.db.masterMacroEnabled and GetMacroInfo and type(saved) == "string" then
        -- The login events can precede the restored macro cache. Let Poll retry
        -- only until we can make the first complete ownership decision.
        if cached == 0 then return end
        if isCharacterMacro(cached) then
            local name, icon = GetMacroInfo(cached)
            if not name or name == "" or not icon or icon == 0 then return end
            if name == NAME and icon == Native.Icon then
                local current = bodyAt(cached)
                if not current or current == "" then return end
                local revision, previous = generatedRevision(current), generatedRevision(saved)
                local savedIdle = saved == IDLE or saved == PREPARE .. IDLE or saved == LEGACY_PREPARE .. IDLE
                -- A restored 1.9.10/11 idle page has no revision. Only reclaim
                -- that exact signature when the saved page also validates.
                local legacyIdle = current == LEGACY_PREPARE .. IDLE and previous
                if legacyIdle or (revision and (previous or savedIdle) and revision ~= previous) then
                    app.db.masterMacroBody = current
                    Native.generation = tonumber(revision or previous)
                    index = cached
                end
            end
        end
    end
    app.masterMacroInitialized = true
    if index and GetMacroInfo and not app.db.masterMacroIconUpdated then
        local _, icon = GetMacroInfo(index)
        if icon == 134400 then
            pcall(EditMacro, index, nil, Native.Icon)
            icon = select(2, GetMacroInfo(index))
        end
        app.db.masterMacroIconUpdated = icon ~= nil and icon ~= 134400 or nil
    end
end

function Native.Confirm()
    local pending = Native.pending
    if not pending or InCombatLockdown() then return end
    local ready = pending.ready
    if Core.SearchMacroMatches(ready.entry, ready.macro)
        or (pending.keep and Core.ValidCurrentTarget(ready.entry)) then pending.selected = true end
end

-- A zero-delay callback can run before the shared source timer. Rebuild
-- from still-valid snapshots before writing any cached candidate back.
local function syncCurrent(app, refreshSources)
    if refreshSources or NS.SourceRegistry.pending then NS.TargetActions.Sync(app)
    else Native.Sync(app, NS.UI.master.entry) end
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
        else syncCurrent(app, sources) end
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
    if generation ~= ready.generation then return end
    local live = ready.live
    ready.live = nil
    if live and live.click ~= Core.lastClick then return end
    local pending = {ready=ready, click=Core.lastClick,
        keep=live and not ready.macro:find("/targetexact", 1, true)}
    Native.pending = pending
    if live then NS.UI.CompleteMaster(app, live.attempt) end
    Native.Confirm()
    C_Timer.After(0, function()
        if Native.pending ~= pending then return end
        Native.Confirm()
        Native.pending = nil
        if Native.ready ~= ready or pending.click ~= Core.lastClick or app.dirty or InCombatLockdown() then return end
        local names = {}
        for line in (ready.macro .. "\n"):gmatch("/targetexact ([^\n]+)\n") do
            names[#names + 1] = (line:gsub("^%[[^%]]+%] ", ""))
        end
        Native.lastResult = {selected=pending.selected == true, commands=table.concat(names, ", ")}
        -- A live search already advanced in UI.CompleteMaster. Only a pre-armed
        -- page executed without preparation needs to register a miss here.
        if pending.selected then
            NS.UI.master.searchPass = nil
        elseif not live then
            Core.SetSearchStart(ready.entry, NS.UI.master, ready.nextIndex, ready.nextFinisher, ready.macro)
        end
        syncCurrent(app)
    end)
end
