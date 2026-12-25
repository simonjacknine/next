local addonName, NS = ...
local D = {}
NS.Diagnostics = D
local firstCaptured = false

local globals = {"SpellFlyout", "UseAction", "GetActionInfo", "SecureActionButton_OnClick",
    "SecureButton_GetModifiedAttribute", "pairs", "next", "Settings", "SettingsPanel"}
local fields = {"action", "popup", "CalculateAction", "TriggerSecureClick", "OnClick", "Hide"}
local bars = {"ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
    "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button",
    "MultiBar7Button"}

local function snapshot(shallow)
    local result, count = {}, 0
    local probes = {available=type(issecurevariable) == "function", attempted=0, failed=0,
        settingsMapAvailable=false, settingsEntriesScanned=0, settingsScanTruncated=false}
    if not probes.available then return result, probes end
    local function read(object, key)
        if type(object) == "table" then return rawget(object, key) end
        if type(object) ~= "userdata" then return end
        local ok, value = pcall(function() return object[key] end)
        if ok then return value end
    end
    local function inspect(object, key, label)
        if not object or count >= 64 then return end
        probes.attempted = probes.attempted + 1
        local ok, secure, owner = pcall(issecurevariable, object, key)
        if not ok then probes.failed = probes.failed + 1 end
        if ok and secure == false then
            result[label] = type(owner) == "string" and owner:sub(1, 100) or "unknown"
            count = count + 1
        end
    end
    for _, name in ipairs(globals) do inspect(_G, name, name) end
    local settings, panel = read(_G, "Settings"), read(_G, "SettingsPanel")
    for _, key in ipairs({"GetValue", "GetSetting"}) do
        inspect(settings, key, "Settings." .. key)
        inspect(panel, key, "SettingsPanel." .. key)
    end
    inspect(panel, "settings", "SettingsPanel.settings")
    if shallow then return result, probes end
    local map = read(panel, "settings")
    if type(map) == "table" then
        probes.settingsMapAvailable = true
        local setting
        -- Do not call Settings.GetSetting or any addon/native setting getter:
        -- the shared registry traversal is the execution path being diagnosed.
        for index = 1, 2048 do
            local ok, nextSetting = pcall(next, map, setting)
            if not ok then probes.failed = probes.failed + 1; break end
            setting = nextSetting
            if setting == nil then break end
            probes.settingsEntriesScanned = index
            local variable = read(setting, "variable")
            local label = type(variable) == "string" and variable:sub(1, 100)
                or ("entry" .. index)
            inspect(map, setting, "SettingsPanel.settings[" .. label .. "]")
            if variable == "lockActionBars" then
                for _, key in ipairs({"variable", "GetVariable", "GetValue", "GetValueDerived",
                    "pendingValue", "locked"}) do
                    inspect(setting, key, "Settings.lockActionBars." .. key)
                end
            end
        end
        if probes.settingsEntriesScanned == 2048 then
            local ok, remaining = pcall(next, map, setting)
            probes.settingsScanTruncated = not ok or remaining ~= nil
        end
    end
    for _, name in ipairs({"SpellFlyout", "ActionBarActionButtonMixin", "ActionBarActionButtonDerivedMixin"}) do
        local object = _G[name]
        for _, key in ipairs(fields) do inspect(object, key, name .. "." .. key) end
    end
    for _, prefix in ipairs(bars) do
        for i = 1, 12 do
            local name = prefix .. i
            local object = _G[name]
            if object then
                for _, key in ipairs(fields) do inspect(object, key, name .. "." .. key) end
            end
        end
    end
    return result, probes
end

local function safeCall(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b, c, d = pcall(fn, ...)
    if ok then return a, b, c, d end
end

-- GetTime is session-relative. Use server time for expiry across logins.
local MAX_AGE = 7 * 86400
local function report(app, create)
    local db = app and app.db
    if not db then return end
    local saved = db.taintDiagnostics
    if not saved and not create then return end
    local now = safeCall(GetServerTime)
    local _, build = safeCall(GetBuildInfo)
    if not NS.Core.Readable(now) or type(now) ~= "number" or not (now > 0 and now < math.huge)
        or not NS.Core.Readable(build) or type(build) ~= "string" or not build:match("^%d+$") then
        db.taintDiagnostics = nil
        firstCaptured = false
        return
    end
    local function recent(item)
        return type(item) == "table" and type(item.timestamp) == "number"
            and item.timestamp <= now and now - item.timestamp < MAX_AGE
    end
    if type(saved) ~= "table" or saved.schema ~= 2 or saved.build ~= build or type(saved.events) ~= "table" then
        saved = {schema=2, build=build, events={}}
    end
    if not recent(saved.first) then
        saved.first = nil
        firstCaptured = false
    end
    local events = saved.events
    for i = #events, 1, -1 do
        if not recent(events[i]) then table.remove(events, i) end
    end
    while #events > 5 do table.remove(events, 1) end
    if not create and not saved.first and #events == 0 then saved = nil end
    db.taintDiagnostics = saved
    return saved, now
end

function D.Prune(app)
    report(app, false)
end

function D.Sample(app, phase, shallow)
    if not app or not app.db then return end
    if firstCaptured then return end
    local values, probes = snapshot(shallow)
    if next(values) then
        local saved, now = report(app, true)
        if not saved then return end
        saved.first = {phase=phase, timestamp=now, elapsed=GetTime and GetTime() or 0,
            fields=values, probes=probes}
        firstCaptured = true
    end
end

function D.Capture(app, event, func)
    if not app or not app.db then return end
    local stack = "Stack API unavailable"
    if type(debugstack) == "function" then
        local ok, value = pcall(debugstack, 2, 20, 10)
        if ok and type(value) == "string" then stack = value:sub(1, 8000) end
    end
    local saved, now = report(app, true)
    if not saved then return end
    local values, probes = snapshot()
    local entry = {event=event, timestamp=now, func=type(func) == "string" and func:sub(1, 200) or "unknown",
        elapsed=GetTime and GetTime() or 0, stack=stack, fields=values, probes=probes,
        restedXP=NS.TargetSources.boundSource and NS.TargetSources.boundSource.active == true,
        questieButtons=NS.TargetSources.trackers.Questie and #NS.TargetSources.trackers.Questie.adapter.buttons or 0,
        clickPath=NS.Core.lastClick and NS.Core.lastClick.path}
    if not firstCaptured and next(entry.fields) then
        saved.first = {phase=event, timestamp=now, elapsed=entry.elapsed, fields=entry.fields, probes=probes}
        firstCaptured = true
    end
    saved.events[#saved.events + 1] = entry
    while #saved.events > 5 do table.remove(saved.events, 1) end
end

-- Only export fields with a fixed key and a bounded numeric or enumerated value.
-- Keep SavedVariables, addon error messages and unit names out of the payload.
local locales = {enUS=true,enGB=true,deDE=true,frFR=true,esES=true,esMX=true,itIT=true,
    ptBR=true,ruRU=true,koKR=true,jaJP=true,zhCN=true,zhTW=true}
local clickPaths = {["Keine Mobnamen"]="empty", ["Namensplaketten-Wechsel"]="nameplate",
    ["Ziel behalten"]="keep", ["Namenssuche"]="name", ["Namenssuche aus Namensplakette"]="nameplateName"}
local addons = {"QuestieDB", "Questie", "RXPGuides", "Polestar", "FollowTheArrow", "Guidelime",
    "AdventureGuideForever", "WoWPro", "OpenXP", "RareScanner", "SilverDragon", "ItemTree", "EllesmereUIQuestTracker",
    "FlareUI", "OneMoreQuest", "DaylightUI_Quests", "QuestonForever"}
local moduleIDs = {RestedXP="RXPGuides", Polestar="Polestar", ["Follow The Arrow"]="FollowTheArrow",
    Guidelime="Guidelime", ["WoW-Pro"]="WoWPro", OpenXP="OpenXP", ["Adventure Guide Forever"]="AdventureGuideForever", RareScanner="RareScanner",
    SilverDragon="SilverDragon", ItemTree="ItemTree"}
local delegated = {Questie="tracker:questie", EllesmereUIQuestTracker="tracker:ellesmere", FlareUI="tracker:flareui",
    OneMoreQuest="tracker:onemorequest", DaylightUI_Quests="tracker:daylightui", QuestonForever="tracker:queston", RXPGuides="guide:restedxp", Polestar="guide:polestar",
    FollowTheArrow="guide:followthearrow", Guidelime="guide:guidelime", WoWPro="guide:wowpro",
    OpenXP="guide:openxp", AdventureGuideForever="guide:adventureguide",
    RareScanner="rare:rarescanner", SilverDragon="rare:silverdragon", ItemTree="farm:itemtree"}
if NS.connectAlpha then
    addons[#addons+1] = "Bartender4"
    addons[#addons+1] = "ShortestPathForever"
    delegated.Bartender4 = "launcher:bartender4"
    delegated.ShortestPathForever = "navigation:shortestpathforever"
end
local trackers = NS.TargetSources.trackers

local function trackerStatus(spec, db, loaded, installed, combat)
    local tracker = spec.adapter
    local shown, assigned
    for _, button in ipairs(tracker.buttons or {}) do
        if button:IsShown() then shown = true end
        -- Secure combat hiding retains the assignment. Recycling clears it.
        if button.entry then assigned = true end
    end
    if not loaded and not shown and not assigned then return installed and "available" or "missing" end
    if not NS.Core.TrackerButtonsEnabled(db, spec.setting) then return "disabled" end
    if shown then return "active" end
    if combat and assigned then return "hidden" end
    return "enabled"
end

local function releaseNumber(value)
    if NS.Core.Readable(value) and type(value) == "string" and #value <= 32
        and value:match("^v?%d+[%.%d]*$") and not value:find("..", 1, true)
        and not value:match("%.$") then return value end
end

function D.FeedbackSnapshot(app)
    local parts = {"NEXT2"}
    local function field(key, value)
        if value ~= nil then parts[#parts + 1] = key .. "=" .. value end
    end
    local function number(key, value)
        if NS.Core.Readable(value) and type(value) == "number" and value > 0
            and value <= 999999999 and value == math.floor(value) then field(key, tostring(value)) end
    end
    local db = app.db or {}
    local metadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
    local loaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    field("addon", releaseNumber(safeCall(metadata, addonName, "Version")))
    local version, build, _, interface = safeCall(GetBuildInfo)
    field("client", releaseNumber(version))
    if NS.Core.Readable(build) then number("build", tonumber(build)) end
    number("interface", interface)
    if NS.Core.Readable(interface) and type(interface) == "number" then
        local series = math.floor(interface / 100)
        local flavors = {[115]="era", [160]="forever", [205]="tbc", [505]="mists"}
        field("flavor", NS.Core.IsRetail() and "retail" or flavors[series])
    end
    local locale = safeCall(GetLocale)
    if NS.Core.Readable(locale) and locales[locale] then field("locale", locale) end
    number("focusQuest", db.focusQuestID)
    local combat = InCombatLockdown()
    field("combat", combat and "1" or "0")
    for _, key in ipairs({"masterAllModules", "myTargetsIntegration", "restedXPIntegration",
        "rareScannerIntegration", "itemTreeIntegration", "polestarIntegration", "followTheArrowIntegration",
        "guidelimeIntegration", "adventureGuideIntegration", "wowProIntegration", "openXPIntegration", "rareScannerZone", "showPickerArrow",
        "showTooltips"}) do
        field(key, db[key] == false and "0" or "1")
    end
    for _, key in ipairs({"hidden", "hotkeysOnly", "masterHidden", "watchedOnly", "trackerNearbyOnly"}) do
        field(key, db[key] == true and "1" or "0")
    end
    local picker = NS.TargetPicker.frame
    field("mode", picker and picker:IsShown() and "picker" or db.masterAllModules == false and "quests" or "modules")

    local active = {}
    for _, name in ipairs(safeCall(NS.TargetSources.MasterModules, app) or {}) do
        if moduleIDs[name] then active[moduleIDs[name]] = true end
    end
    local provider = safeCall(NS.Database.Provider)
    local wowProError = NS.TargetSources.Problem("wowPro", app)
    field("wowProError", wowProError)
    for _, name in ipairs(addons) do
        local slot = NS.connectAlpha and delegated[name]
        local plugin = slot and NS.PluginStatus(slot)
        local rawVersion
        if slot then rawVersion = plugin and plugin.hostVersion
        else rawVersion = safeCall(metadata, name, "Version") end
        local status = "missing"
        if slot then
            if plugin then
                if plugin.state == "ERROR" or plugin.state == "QUARANTINED"
                    or (slot == "farm:itemtree" and NS.ItemTree.AdapterProblem()) then status = "error"
                elseif plugin.state == "USER_DISABLED" then status = "disabled"
                elseif active[name] or (not slot:match("^guide:") and plugin.state == "ACTIVE") then status = "active"
                elseif plugin.state ~= "MISSING_HOST" then status = "available" end
            end
        elseif trackers[name] then status = trackerStatus(trackers[name], db, safeCall(loaded, name), rawVersion, combat)
        elseif name == "WoWPro" and wowProError then status = "error"
        elseif active[name] or (name == "QuestieDB" and provider) then status = "active"
        elseif name == "QuestieDB" and not NS.Core.IsRetail() and NS.Database.HasProvider() then status = "incompatible"
        elseif rawVersion or safeCall(loaded, name) then status = "available" end
        field(name, status)
        field(name .. ".version", releaseNumber(rawVersion))
    end
    local click = NS.Core.lastClick or {}
    if app.trackerError then field("trackerError", app.trackerError) end
    field("last.path", clickPaths[click.path])
    if click.selected == "true" or click.selected == "false" then
        field("last.result", click.selected == "true" and "matched" or "missed")
    end
    if type(click.combat) == "boolean" then field("last.combat", click.combat and "1" or "0") end
    for _, code in ipairs({"apiMissing", "filterMissing", "logPending"}) do
        if app.error == NS.L(code) then field("scanError", code); break end
    end
    return table.concat(parts, ";")
end

-- The deployed form uses the older NEXT2 allowlist. Keep newer integration
-- details in the full support report and derive both copies from one capture.
local supportOnly = {
    Bartender4=true, ["Bartender4.version"]=true, ShortestPathForever=true, ["ShortestPathForever.version"]=true,
    wowProIntegration=true, openXPIntegration=true, wowProError=true, trackerError=true,
    WoWPro=true, ["WoWPro.version"]=true, OpenXP=true, ["OpenXP.version"]=true,
}

function D.FeedbackFormText(snapshot)
    local parts = {}
    for field in snapshot:gmatch("[^;]+") do
        local key = field:match("^([^=]+)=")
        -- The deployed form cannot decode Connect-only error and disable states.
        local extended = NS.connectAlpha and delegated[key] and
            (field == key.."=error" or (field == key.."=disabled" and not delegated[key]:match("^tracker:")))
        if not extended and not supportOnly[key] and field ~= "locale=jaJP" then
            parts[#parts + 1] = field
        end
    end
    return table.concat(parts, ";")
end

-- Local /qt debug only. Count button deliveries, never raw input or key history.
local function printBindings(button, clicks)
    local command = "CLICK " .. button .. ":LeftButton"
    local first, second = safeCall(GetBindingKey, command)
    if not NS.Core.Readable(first) or not NS.Core.Readable(second) or not (first or second) then return end
    local status = {command, "PreClick=" .. (clicks or 0)}
    for _, key in pairs({first, second}) do
        if type(key) == "string" then
            local active = safeCall(GetBindingAction, key, true)
            if NS.Core.Readable(active) and type(active) == "string" then
                status[#status + 1] = key .. "=" .. (active == command and "OK" or active ~= "" and active or "-")
            end
        end
    end
    print(table.concat(status, "  "))
end

local nextRareReport = 0
function D.Print(app)
    printBindings("QuestTargetsMaster", app.masterClicks)
    printBindings("QuestTargetsOpenPicker", app.pickerClicks)
    local wowProError = NS.TargetSources.Problem("wowPro", app)
    if wowProError then print(NS.L("title") .. " " .. NS.L("wowProAdapterProblem"):format(wowProError)) end
    local problem = NS.TargetSources.Problem("rareScanner", app)
    if problem and GetTime() >= nextRareReport then
        nextRareReport = GetTime() + 30
        print(NS.L("title") .. " " .. NS.L("rareScannerAdapterProblem"):format(problem))
    end
    local saved = report(app, false)
    local events = type(saved) == "table" and saved.events
    local latest = type(events) == "table" and events[#events]
    if not latest then return end
    print(addonName .. " " .. (latest.event or "?") .. " " .. latest.func)
    if latest then
        local count = 0
        for key, owner in pairs(latest.fields or {}) do
            print("  " .. key .. " <- " .. owner)
            count = count + 1
            if count >= 5 then break end
        end
    end
end

-- Observe only: no hooks, native-frame writes, protected calls or automatic reload.
if NS.engineBlocked then return end
local frame, elapsed, samples = CreateFrame("Frame"), 0, 0
frame:RegisterEvent("ADDON_ACTION_BLOCKED")
frame:RegisterEvent("ADDON_ACTION_FORBIDDEN")
frame:SetScript("OnEvent", function(_, event, source, func)
    if source == addonName then D.Capture(NS.app, event, func) end
end)
-- Look for early global changes during startup. Full snapshots are event-driven.
frame:SetScript("OnUpdate", function(self, delta)
    elapsed = elapsed + delta
    if elapsed < 2 then return end
    elapsed = 0
    samples = samples + 1
    if not InCombatLockdown() then D.Sample(NS.app, "periodic", true) end
    if firstCaptured or samples >= 3 then self:SetScript("OnUpdate", nil) end
end)
