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

local function report(app)
    local saved = app.db.taintDiagnostics
    if type(saved) ~= "table" or type(saved.events) ~= "table" then
        saved = {schema=1, events={}}
        app.db.taintDiagnostics = saved
    end
    return saved
end

function D.Sample(app, phase, shallow)
    if not app or not app.db then return end
    if firstCaptured then return end
    local values, probes = snapshot(shallow)
    if next(values) then
        report(app).first = {phase=phase, elapsed=GetTime and GetTime() or 0,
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
    local saved = report(app)
    local values, probes = snapshot()
    local entry = {event=event, func=type(func) == "string" and func:sub(1, 200) or "unknown",
        elapsed=GetTime and GetTime() or 0, stack=stack, fields=values, probes=probes,
        restedXP=NS.RestedXP and NS.RestedXP.active == true,
        questieButtons=NS.QuestieTracker and #NS.QuestieTracker.buttons or 0,
        clickPath=NS.Core.lastClick and NS.Core.lastClick.path}
    if not firstCaptured and next(entry.fields) then
        saved.first = {phase=event, elapsed=entry.elapsed, fields=entry.fields, probes=probes}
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
    "AdventureGuideForever", "RareScanner", "SilverDragon", "ItemTree", "EllesmereUIQuestTracker",
    "FlareUI", "OneMoreQuest", "DaylightUI_Quests", "QuestonForever"}
local moduleIDs = {RestedXP="RXPGuides", Polestar="Polestar", ["Follow The Arrow"]="FollowTheArrow",
    Guidelime="Guidelime", ["Adventure Guide Forever"]="AdventureGuideForever", RareScanner="RareScanner",
    SilverDragon="SilverDragon", ItemTree="ItemTree"}
local trackers = {Questie="QuestieTracker", EllesmereUIQuestTracker="EllesmereTracker",
    FlareUI="FlareUITracker", OneMoreQuest="OneMoreQuestTracker", DaylightUI_Quests="DaylightUITracker", QuestonForever="QuestonTracker"}

local function safeCall(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, a, b, c, d = pcall(fn, ...)
    if ok then return a, b, c, d end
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
    field("combat", InCombatLockdown() and "1" or "0")
    for _, key in ipairs({"masterAllModules", "myTargetsIntegration", "restedXPIntegration",
        "rareScannerIntegration", "itemTreeIntegration", "polestarIntegration", "followTheArrowIntegration",
        "guidelimeIntegration", "adventureGuideIntegration", "rareScannerZone", "showPickerArrow",
        "showTooltips"}) do
        field(key, db[key] == false and "0" or "1")
    end
    for _, key in ipairs({"hidden", "hotkeysOnly", "masterHidden", "watchedOnly", "trackerNearbyOnly"}) do
        field(key, db[key] == true and "1" or "0")
    end
    local picker = NS.TargetPicker.frame
    field("mode", picker and picker:IsShown() and "picker" or db.masterAllModules == false and "quests" or "modules")

    local active = {}
    for _, name in ipairs(safeCall(NS.RestedXP.MasterModules, app) or {}) do
        if moduleIDs[name] then active[moduleIDs[name]] = true end
    end
    for name, tracker in pairs(trackers) do
        for _, button in ipairs(NS[tracker].buttons or {}) do
            if button:IsShown() then active[name] = true; break end
        end
    end
    local provider = safeCall(NS.Database.Provider)
    for _, name in ipairs(addons) do
        local rawVersion = safeCall(metadata, name, "Version")
        local status = "missing"
        if active[name] or (name == "QuestieDB" and provider) then status = "active"
        elseif name == "QuestieDB" and not NS.Core.IsRetail() and NS.Database.HasProvider() then status = "incompatible"
        elseif rawVersion or safeCall(loaded, name) then status = "available" end
        field(name, status)
        field(name .. ".version", releaseNumber(rawVersion))
    end
    local click = NS.Core.lastClick or {}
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

function D.Print(app)
    local saved = app.db and app.db.taintDiagnostics
    local events = type(saved) == "table" and saved.events
    local latest = type(events) == "table" and events[#events]
    if not latest then return end
    print(NS.L("title") .. " taint capture: " .. latest.func)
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
