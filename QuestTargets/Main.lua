local addonName, NS = ...
local Core, UI, Scanner = NS.Core, NS.UI, NS.Scanner
local app = {scrollOffset = 0, entries = {}, metadata = {unresolved = 0, objectives = 0}, dirty = true,
    zoneDirty = true}
NS.app = app

local function message(text)
    print("|cffffd100" .. NS.L("title") .. ":|r " .. text)
end

local QUESTIEDB_URL = "https://github.com/Questie/QuestieDB/releases/"
local function selectDatabaseLink(self)
    local box = self.GetEditBox and self:GetEditBox() or self.editBox or self.EditBox
    if box then
        box:SetText(QUESTIEDB_URL)
        box:HighlightText()
        box:SetFocus()
    end
    return true -- Keep the popup open for the native copy shortcut.
end
local function showMissingDatabase()
    if Core.IsRetail() or NS.Database.HasProvider() then return end
    local isLoaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    if app.db and app.db.masterAllModules ~= false and app.db.openXPIntegration ~= false
        and NS.OpenXP.Available() then return end
    if isLoaded and not isLoaded("RXPGuides")
        and (isLoaded("Polestar") or NS.RestedXP.FollowTheArrowAvailable()
            or NS.RestedXP.GuidelimeAvailable()) then return end
    -- Forever's StaticPopupGamepad changes the protected input stack. A popup
    -- opened with the mouse can still be active when the player switches to pad.
    if NS.Gamepad.Forever() then
        if InCombatLockdown() then app.databaseNoticePending = true; return end
        UI.ShowDatabaseNotice(QUESTIEDB_URL)
        return
    end
    if not StaticPopupDialogs or not StaticPopup_Show then return end
    local key = "QUESTTARGETS_MISSING_QUESTIEDB"
    local interface = GetBuildInfo and select(4, GetBuildInfo())
    local expansion = type(interface) == "number" and
        ((interface >= 20500 and interface < 20600 and "TBC")
            or (interface >= 50500 and interface < 50600 and "Mists"))
    local title = expansion and (NS.L("dbMissing") .. " (" .. expansion .. ")")
        or NS.L("dbInstallTitle")
    local detail = expansion and NS.L("dbInstallExpansionText"):format("QuestieDB-" .. expansion .. ".zip")
        or NS.L("dbInstallText")
    StaticPopupDialogs[key] = {
        text = title .. "\n\n" .. detail,
        button1 = NS.L("selectLink"),
        button2 = OKAY or "OK",
        hasEditBox = true,
        editBoxWidth = 320,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
        OnShow = selectDatabaseLink,
        OnAccept = selectDatabaseLink,
    }
    StaticPopup_Show(key)
end

local function rebuildEntries(app)
    local collectIDs = NS.ShortestPath.Available() ~= nil
    app.entries, app.metadata = Core.BuildEntries(app.quests, app.learned, app.resolutionCache, collectIDs)
    app.allEntries = app.quests == app.allQuests and app.entries
        or Core.BuildEntries(app.allQuests, app.learned, app.resolutionCache, collectIDs)
end

local function sampleVisibleQuestLists(app)
    if NS.TargetPicker.QuestListVisible()
        or (app.db.trackerNearbyOnly and UI.frame:IsVisible()) then
        NS.Proximity.Sample()
    end
end

local function renderEntries(app)
    UI.Render(app)
    UI.RenderMaster(app)
    app.renderedProximityRevision = NS.Proximity.QuestRevision()
end

local function syncIntegrations(app, idle)
    NS.QuestieTracker.Sync(app, idle)
    NS.EllesmereTracker.Sync(app, idle)
    NS.FlareUITracker.Sync(app, idle)
    NS.OneMoreQuestTracker.Sync(app, idle)
    NS.DaylightUITracker.Sync(app, idle)
    NS.QuestonTracker.Sync(app, idle)
    NS.ItemTree.Sync(app)
    NS.MyTargets.SyncButton(app)
    NS.MyTargets.SyncMacro(app)
    local rareEntry = NS.RareScanner.SyncMark(app)
    NS.RestedXP.Sync(app, rareEntry)
    NS.TargetPicker.Prepare(app)
end

local function nativeQuestID()
    local getQuestID = C_SuperTrack and C_SuperTrack.GetSuperTrackedQuestID
    if type(getQuestID) ~= "function" then return end
    local questID = getQuestID()
    if not Core.Readable(questID) then return end
    return type(questID) == "number" and questID > 0 and questID or 0
end

local function syncNativeQuestFocus(app, active)
    local questID = nativeQuestID()
    local previous = app.nativeFocusQuestID
    if questID == nil or questID == previous then return end
    app.nativeFocusQuestID = questID
    if active[questID] then
        app.db.focusQuestID = questID
    elseif app.db.focusQuestID == previous then
        app.db.focusQuestID = nil
    end
end

function app:Refresh(forceResolution, zoneOnly)
    if not self.loggedIn or not self.db then return end
    if InCombatLockdown() then self.dirty = true; UI.UpdateStatus(self); return end
    if UI.moving or UI.resizing then self.dirty = true; return end
    if not UI.frame then UI.Create(self) end
    local provider = NS.Database and NS.Database.Provider()
    local force = forceResolution ~= false or provider ~= self.resolutionProvider
    if force or self.zoneDirty then
        local checkOnly = not force and self.zoneDirty == "check"
        local invalidate, sameView = true, false
        if NS.Database then invalidate, sameView = NS.Database.RefreshZone(checkOnly) end
        self.zoneDirty = false
        if invalidate then
            NS.Proximity.BeginRefresh()
            self.resolutionCache = {}
        elseif zoneOnly and sameView then
            -- No quest event in this batch. Still sample nearby targets and guides.
            self:Poll()
            return
        end
    end
    self.resolutionProvider = provider
    sampleVisibleQuestLists(self)
    local quests, err, pending, allQuests = Core.ReadQuests(self.db.watchedOnly, true,
        self.lastQuests, self.removedQuests)
    if not pending or not err or allQuests then self.lastQuests = allQuests or quests end
    if pending then
        self.readDelay = math.min((self.readDelay or 0) * 2 + 1, 15)
        self.retryReadAt = self.readDelay > 1 and GetTime() + self.readDelay or nil
    else
        self.removedQuests, self.readDelay, self.retryReadAt = nil, nil, nil
    end
    allQuests = allQuests or quests
    self.allQuests = allQuests
    self.pendingData = pending
    self.quests = quests
    if not (err or pending) and #allQuests > 0 then
        Scanner.Prune(allQuests, self.learned)
    end
    self.scanPending = false
    Scanner.Scan(allQuests, self.learned, Core.RefreshSearchPlates(UI.master))
    self.resolutionCache = self.resolutionCache or {}
    rebuildEntries(self)
    if not (err or pending) then
        local active = {}
        for _, quest in ipairs(allQuests) do active[quest.id] = true end
        syncNativeQuestFocus(self, active)
        if self.db.focusQuestID and not active[self.db.focusQuestID] then self.db.focusQuestID = nil end
        for questID in pairs(self.resolutionCache) do
            if not active[questID] then self.resolutionCache[questID] = nil end
        end
    end
    self.error = err
    self.dirty = false
    renderEntries(self)
    UI.SyncFocusBinding(self)
    syncIntegrations(self)
    NS.PickerLaunchers.Sync(self)
    if self.pendingVisibility ~= nil then
        UI.frame:SetShown(self.pendingVisibility)
        self.db.hidden = not self.pendingVisibility
        self.pendingVisibility = nil
    end
end

function app:Schedule(scanOnly)
    if scanOnly then self.scanPending = true else self.dirty = true end
    if not self.loggedIn or self.scheduled then return end
    self.scheduled = true
    C_Timer.After(0.15, function()
        self.scheduled = false
        if self.dirty or self.zoneDirty then
            self:Refresh(false, not self.dirty)
        elseif self.scanPending then
            local rendered, plates = self:Scan()
            if rendered then
                syncIntegrations(self)
            elseif plates then
                -- Known names can appear without changing any quest data.
                NS.RestedXP.SyncMaster(self)
            end
        end
    end)
end

function app:Toggle()
    if not self.db then return end
    if InCombatLockdown() or not UI.frame then
        local currentlyShown = self.pendingVisibility
        if currentlyShown == nil then currentlyShown = not self.db.hidden end
        self.pendingVisibility = not currentlyShown
        self.dirty = true
        message(NS.L("windowDeferred"))
        return
    end
    self.db.hidden = UI.frame:IsShown()
    UI.frame:SetShown(not self.db.hidden)
end

function QuestTargets_ToggleTargetTracker()
    app:Toggle()
end

function app:ToggleFilter()
    if InCombatLockdown() then message(NS.L("filterCombat")); return end
    self.db.watchedOnly = not self.db.watchedOnly
    self.scrollOffset = 0
    self:Refresh()
end

function app:Scan()
    if not self.loggedIn or not self.allQuests or InCombatLockdown() or UI.moving or UI.resizing then return end
    self.scanPending = false
    local revision = NS.Proximity.QuestRevision()
    local plates = Core.RefreshSearchPlates(UI.master)
    local changed = Scanner.Scan(self.allQuests, self.learned, plates)
    if changed then
        rebuildEntries(self)
        renderEntries(self)
        return true
    end
    if self.db.trackerNearbyOnly and UI.frame:IsVisible() and self.renderedProximityRevision ~= revision then
        UI.Render(self)
        self.renderedProximityRevision = revision
    end
    UI.UpdateStatus(self)
    return false, plates ~= nil
end

function app:Poll()
    -- Reuse the regular tick only while another dialog or a text input is blocking the notice.
    if NS.ConnectNotice.pending then NS.ConnectNotice.TryPending() end
    if not self.loggedIn or not self.db or not UI.frame or InCombatLockdown() then return end
    if not self.masterMacroInitialized then NS.MasterMacro.Initialize(self) end
    UI.UpdateDefaultMasterPosition(self)
    if NS.Proximity.RetryDue() then
        local retry = NS.Proximity.RetrySpawns(self.resolutionCache, NS.Database.Provider())
        if retry then self:Refresh(retry == "full"); return end
    end
    if NS.Database.RetryAreas(self.resolutionCache) or self.dirty
        or (self.pendingData and (not self.retryReadAt or GetTime() >= self.retryReadAt)) then
        self:Refresh(false)
        return
    end
    sampleVisibleQuestLists(self)
    local rendered = self:Scan()
    if rendered ~= nil then syncIntegrations(self, not rendered) end
end

function app:Help()
    for index = 1, 7 do message(NS.L("help" .. index)) end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("VARIABLES_LOADED")
events:RegisterEvent("UPDATE_BINDINGS")
events:RegisterEvent("UPDATE_MACROS")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_LEAVING_WORLD")
events:RegisterEvent("PLAYER_TARGET_CHANGED")
events:RegisterEvent("PLAYER_LOGOUT")
events:RegisterEvent("QUEST_LOG_UPDATE")
events:RegisterEvent("QUEST_WATCH_LIST_CHANGED")
events:RegisterEvent("QUEST_ACCEPTED")
events:RegisterEvent("QUEST_REMOVED")
events:RegisterEvent("QUEST_TURNED_IN")
events:RegisterEvent("QUEST_WATCH_UPDATE")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("NAME_PLATE_UNIT_ADDED")
events:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
events:RegisterEvent("ZONE_CHANGED")
events:RegisterEvent("ZONE_CHANGED_NEW_AREA")
events:RegisterEvent("ZONE_CHANGED_INDOORS")
events:SetScript("OnEvent", function(_, event, loadedName, acceptedID)
    if event == "ADDON_LOADED" then
        if loadedName ~= addonName then
            if app.loggedIn then UI.RegisterSettings(app) end
            if app.db and (loadedName == "QuestieDB" or loadedName == "SilverDragon" or loadedName == "RareScanner"
                or loadedName == "Questie" or loadedName == "RXPGuides" or loadedName == "ItemTree"
                or loadedName == "Polestar" or loadedName == "FollowTheArrow" or loadedName == "Guidelime"
                or loadedName == "OpenXP" or loadedName == "AdventureGuideForever" or loadedName == "WoWPro" or loadedName == "WoWPro_Leveling"
                or loadedName == "EllesmereUIQuestTracker" or loadedName == "FlareUI" or loadedName == "OneMoreQuest"
                or loadedName == "QuestonForever" or loadedName == "DaylightUI" or loadedName == "DaylightUI_Quests") then
                app:Schedule()
            end
            return
        end
        local existingCharacter = type(QuestTargetsDB) == "table" and next(QuestTargetsDB) ~= nil
        -- Capture account history before the tutorial creates its news table.
        local freshInstall = not existingCharacter and type(QuestTargetsNewsDB) ~= "table"
        if type(QuestTargetsDB) ~= "table" then QuestTargetsDB = {} end
        app.db = NS.Preferences.Load(QuestTargetsDB, freshInstall)
        NS.Diagnostics.Prune(app)
        NS.Tutorial.Initialize(existingCharacter)
        NS.MyTargets.Load(app.db)
        app.db.masterMacroSetupPending = nil
        -- Manual overrides from 0.1 remain untouched but are never used for detection.
        local locale = GetLocale()
        if type(app.db.autoTargets) ~= "table" or app.db.autoTargets.locale ~= locale
            or type(app.db.autoTargets.entries) ~= "table" then
            app.db.autoTargets = {locale = locale, entries = {}}
        end
        app.learned = app.db.autoTargets.entries
        if type(app.db.collapsedQuestZones) ~= "table" then app.db.collapsedQuestZones = {} end
        app.db.actionBarMode, app.db.minimapStyle = nil, nil
        app.db.masterAppearance, app.db.masterTexture, app.db.masterText = nil, nil, nil
        app.db.masterScaleX, app.db.masterScaleY = nil, nil
        app.db.focusMarkEnabled = nil -- focused quests are always highlighted
        app.db.focusHotkeyEnabled = nil -- removed setting; an assigned key always works
        if type(app.db.focusQuestID) ~= "number" then app.db.focusQuestID = nil end
        if type(app.db.focusHotkeyKey) ~= "string" then app.db.focusHotkeyKey = nil end
        if type(app.db.focusHotkeyKey2) ~= "string" then app.db.focusHotkeyKey2 = nil end
        NS.UpdateBindingLabels()
        NS.RegisterGazette()
    elseif event == "UPDATE_MACROS" then
        NS.MasterMacro.MacrosUpdated()
    elseif event == "UPDATE_BINDINGS" then
        UI.RefreshMasterTooltip()
        if app.db and app.focusBindingsInitialized then
            app.db.focusHotkeyKey, app.db.focusHotkeyKey2 = GetBindingKey("CLICK QuestTargetsFocused:LeftButton")
            app:Schedule()
        end
    elseif event == "PLAYER_LEAVING_WORLD" then
        NS.ConnectNotice.loading = true
        NS.ConnectNotice.Suspend()
    elseif event == "VARIABLES_LOADED" or event == "PLAYER_ENTERING_WORLD" then
        if event == "PLAYER_ENTERING_WORLD" then
            app.enteredWorld = true
            NS.ConnectNotice.loading = nil
            app.zoneDirty = true
        else
            app.blizzardVariablesLoaded = true
            events:UnregisterEvent("VARIABLES_LOADED")
        end
        if app.loggedIn then
            NS.MasterMacro.Initialize(app)
            NS.ConnectNotice.TryPending()
            app:Schedule()
        end
    elseif event == "PLAYER_LOGIN" then
        app.loggedIn = true
        NS.Tutorial.OnLogin(app, showMissingDatabase)
        if not app.ticker then app.ticker = C_Timer.NewTicker(1, function() app:Poll() end) end
        if C_SuperTrack and type(C_SuperTrack.GetSuperTrackedQuestID) == "function"
            and (not (C_EventUtils and C_EventUtils.IsEventValid) or C_EventUtils.IsEventValid("SUPER_TRACKING_CHANGED")) then
            events:RegisterEvent("SUPER_TRACKING_CHANGED")
        end
        UI.RegisterSettings(app)
        NS.MasterMacro.Initialize(app)
        NS.PatchNotes.OnLogin()
        NS.Preferences.Prompt(false)
        app:Schedule()
    elseif event == "PLAYER_LOGOUT" then
        app.loggedIn = false
        NS.ConnectNotice.Suspend()
        NS.Diagnostics.Prune(app)
        Core.ReleaseDeadTargetSound()
    elseif event == "ZONE_CHANGED" or event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED_INDOORS" then
        -- A following subzone event must not downgrade a pending world/area refresh.
        app.zoneDirty = event == "ZONE_CHANGED_NEW_AREA" or app.zoneDirty or "check"
        app:Schedule(app.zoneDirty == "check")
    elseif not app.loggedIn then
        return
    elseif event == "SUPER_TRACKING_CHANGED" then
        -- Moving navigation waypoints share this event with quest focus.
        -- Only a changed quest needs the normal deferred refresh.
        local questID = nativeQuestID()
        if questID == nil or questID ~= app.nativeFocusQuestID then app:Schedule() end
    elseif event == "QUEST_REMOVED" or event == "QUEST_TURNED_IN" then
        if Core.Readable(loadedName) and type(loadedName) == "number" then
            app.removedQuests = app.removedQuests or {}
            app.removedQuests[loadedName] = true
            if app.db.focusQuestID == loadedName then app.db.focusQuestID = nil end
        end
        app:Schedule()
    elseif event == "QUEST_ACCEPTED" then
        local id = Core.Readable(acceptedID) and type(acceptedID) == "number" and acceptedID or loadedName
        if app.removedQuests and Core.Readable(id) and id then app.removedQuests[id] = nil end
        app:Schedule()
    elseif event == "PLAYER_TARGET_CHANGED" then
        -- Observe delayed secure target results without rescanning quests or
        -- writing any protected attributes from the event handler.
        Core.ConfirmSearchResult()
        NS.Tutorial.TargetChanged()
        NS.MasterMacro.TargetChanged(app)
        NS.ItemTree.TargetChanged(app)
        NS.MyTargets.TargetChanged(app)
    elseif event == "PLAYER_REGEN_DISABLED" then
        NS.QuestieTracker.Suspend()
        NS.OneMoreQuestTracker.Suspend()
        UI.CancelBindingAssignment()
        NS.ConnectNotice.Suspend()
        NS.Tutorial.OnCombat()
        UI.EndMasterMove(app, true)
        UI.StopResizing(app)
        UI.StopMoving(app.db)
        app.dirty = true
        UI.UpdateStatus(app)
    elseif event == "PLAYER_REGEN_ENABLED" then
        UI.RegisterSettings(app)
        NS.MasterMacro.Initialize(app)
        NS.PatchNotes.TryPending()
        UI.StopResizing(app)
        UI.StopMoving(app.db)
        app:Refresh(false)
        NS.Tutorial.OnRegen(app)
        if app.databaseNoticePending then
            app.databaseNoticePending = nil
            showMissingDatabase()
        end
        if NS.Preferences.promptPending then NS.Preferences.Prompt(false) end
        NS.ConnectNotice.TryPending()
    elseif event == "NAME_PLATE_UNIT_ADDED" or event == "NAME_PLATE_UNIT_REMOVED" then
        Scanner.Invalidate(loadedName)
        if app.db and Scanner.Available() and not InCombatLockdown() then app:Schedule(true) end
    else
        app:Schedule()
    end
end)

SLASH_QUESTTARGETS1 = "/qt"
SLASH_QUESTTARGETS2 = "/questtargets"
SLASH_QUESTTARGETSMASTER1 = "/nxt"
SlashCmdList.QUESTTARGETSMASTER = function(input)
    input = Core.Clean(input)
    if input == "prepare" then return NS.MasterMacro.Prepare(app) end
    local action, generation = input:match("^([cirp]) (%d+)$")
    if action == "c" then NS.MasterMacro.Completed(app, tonumber(generation))
    elseif action == "r" and app.db then NS.RareScanner.CompleteMacro(app, tonumber(generation))
    elseif action == "i" and app.db then NS.ItemTree.CompleteMacro(app, tonumber(generation))
    elseif action == "p" and app.db then NS.MyTargets.CompleteMacro(app, tonumber(generation)) end
end

SlashCmdList.QUESTTARGETS = function(input)
    -- Lua 5.1 string.lower can corrupt UTF-8 command aliases under the host
    -- locale. Lowercase ASCII letters only; keep accented and CJK bytes intact.
    local command = NS.Command((Core.Clean(input):gsub("[A-Z]", string.lower)))
    if command == "" then app:Toggle()
    elseif command == "debug" then
        local click, cycle = Core.lastClick or {}, Core.lastCycle or {}
        local function boolText(value)
            if value == nil then return NS.L("debugUnchecked") end
            return NS.L((value == true or value == "true") and "debugYes" or "debugNo")
        end
        local paths = {
            ["Keine Mobnamen"]="debugPathNone", ["Ziel behalten"]="debugPathKeep",
            ["Namenssuche"]="debugPathSearch", ["Namenssuche aus Namensplakette"]="debugPathPlate",
        }
        message(NS.L("debugState"):format(boolText(InCombatLockdown()),
            NS.L(paths[click.path] or "debugPathNone")))
        message(NS.L("debugCounts"):format(boolText(click.validCurrent), cycle.plates or 0,
            cycle.candidates or 0, click.unit or NS.L("debugNone")))
        message(NS.L("debugResult"):format(boolText(click.selected)))
        if click.name then message(NS.L("debugName"):format(click.name)) end
        local native = NS.MasterMacro.lastResult
        if native then message(NS.L("masterMacroDebug"):format(native.commands, boolText(native.selected))) end
        if NS.MasterMacro.problem then message(NS.L(NS.MasterMacro.problem)) end
        NS.Diagnostics.Print(app)
    elseif command == "picker" then
        if InCombatLockdown() then message(NS.L("commandCombat")); return end
        NS.TargetPicker.Toggle(app)
    elseif command == "macro position" and app.db then
        message(NS.L("masterMacroPositionRetired"))
    elseif command == "macro repair" and app.db then
        message(NS.L(NS.MasterMacro.Repair(app)))
    elseif (command == "macro" or command == "macro off") and app.db then
        message(NS.L(NS.MasterMacro.Toggle(app, command == "macro")))
    elseif command == "refresh" or command == "aktualisieren" then app:Refresh()
    elseif command == "share" then NS.Preferences.Prompt(true)
    elseif command == "2.0" then
        if InCombatLockdown() then message(NS.L("commandCombat")); return end
        NS.ConnectNotice.Open()
    elseif command == "intro" then
        if InCombatLockdown() then message(NS.L("commandCombat")); return end
        NS.Tutorial.Open(app)
    elseif command == "settings" or command == "einstellungen" then
        if InCombatLockdown() then message(NS.L("settingsCombat")); return end
        UI.Settings(app)
    elseif command == "help" or command == "hilfe" then app:Help()
    elseif command == "reset" or command == "clear" or command == "rescan" then
        if InCombatLockdown() then message(NS.L("commandCombat")); return end
        if not app.db then return end
        if command == "reset" then
            app.db.position = nil
            if UI.frame then UI.RestorePosition(app.db) end
        else
            app.db.autoTargets.entries = {}
            app.learned = app.db.autoTargets.entries
            message(NS.L("rescanDone"))
        end
        app:Refresh()
    else app:Help() end
end
