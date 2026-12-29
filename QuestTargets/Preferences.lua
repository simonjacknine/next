local _, NS = ...
local Preferences = {}
NS.Preferences = Preferences
NS.DEFAULT_QUEST_CONTRAST_INTENSITY = 91
NS.DEFAULT_MASTER_SPACING = 10

-- Only keys in this schema can enter account storage. All other app.db
-- fields continue to belong to the current character.
local schema = {}
local function booleans(names, default)
    for name in names:gmatch("%S+") do
        schema[name] = function(value)
            if type(value) == "boolean" then return value end
            return default
        end
    end
end

booleans([[hidden groupQuestZones masterBackground masterBorder masterDividers rareScannerZone
    showTooltips showPickerArrow showPickerMacroArrow pickerCloseOutside muteDeadTargetSound
    autoMark myTargetsIntegration]], true)
booleans([[transparencyMode watchedOnly masterHidden questHighContrast masterLocked minimapHidden autoPing
    pickerOpenDown pickerOpenLeft pickerOpenRight]], false)
booleans([[openXPIntegration wowProIntegration adventureGuideIntegration daylightUITrackerButtons questonTrackerButtons ellesmereTrackerButtons flareUITrackerButtons
    followTheArrowIntegration guidelimeIntegration hotkeysOnly itemTreeButton itemTreeIntegration masterAllModules
    myTargetsButton myTargetsCollapsed oneMoreQuestTrackerButtons polestarIntegration questieTrackerButtons
    rareScannerButton rareScannerIntegration rareScannerSource silverDragonSource restedXPIntegration trackerNearbyOnly]])

local function finite(value)
    return type(value) == "number" and value > -math.huge and value < math.huge
end

local function number(minimum, maximum, default, round)
    return function(value)
        if not finite(value) then return default end
        if round then value = math.floor(value + 0.5) end
        return math.max(minimum, math.min(maximum, value))
    end
end

schema.questContrastIntensity = function(value)
    local intensity = tonumber(value)
    if not finite(intensity) then return NS.DEFAULT_QUEST_CONTRAST_INTENSITY end
    return math.floor(math.max(0, math.min(100, intensity)))
end
schema.masterSpacing = number(0, 32, NS.DEFAULT_MASTER_SPACING, true)
schema.ellesmereTrackerOffset = number(-240, 240, 0, true)
schema.questieTrackerOffset = number(-240, 240, 35, true)
schema.menuWidth = number(282, 700)
schema.menuHeight = number(198, 900)
schema.menuScale = number(0.5, 1.5, 1)
schema.masterModernScale = number(0.3, 2, 1)
schema.masterDividerStyle = function(value)
    return NS.UI.dividerStyles[value] and value or 1
end
schema.markerIcon = function(value)
    return finite(value) and value >= 1 and value <= 8 and value % 1 == 0 and value or 8
end
schema.language = NS.LanguageCode
schema.masterOrientation = function(value)
    return value == "vertical" and "vertical" or "horizontal"
end
schema.position = function(value)
    if type(value) == "table" and finite(value.x) and finite(value.y) then
        return {x=value.x, y=value.y}
    end
end
schema.masterPosition = schema.position
schema.targetFeedback = function(value)
    local result = {}
    if type(value) == "table" then
        for _, name in ipairs({"master", "restedXP", "itemTree", "rare", "focus", "questList", "myTargets", "questie", "ellesmere"}) do
            local mode = value[name]
            if mode == 1 or mode == 2 or mode == 3 then result[name] = mode end
        end
    end
    return result
end
schema.minimap = function(value)
    if type(value) ~= "table" then return end
    return {minimapPos=finite(value.minimapPos) and value.minimapPos or 225,
        hide=value.hide == true, lock=value.lock == true or nil,
        showInCompartment=value.showInCompartment == true or nil}
end

local function settings(source, legacy)
    local result = {}
    for key, validate in pairs(schema) do result[key] = validate(source[key]) end
    if legacy then
        if source.masterScaleBaseline ~= 2 and finite(source.masterModernScale) then
            result.masterModernScale = schema.masterModernScale(math.floor(source.masterModernScale / 1.5 * 100 + 0.5) / 100)
        end
        if not source.targetButtonVisibilityMigrated and source.restedXPButton == nil and result.restedXPIntegration == false then
            result.restedXPIntegration = nil
        end
    end
    if not result.minimap then
        local angle = legacy and source.minimapAngle
        result.minimap = {hide=result.minimapHidden, minimapPos=finite(angle) and math.deg(angle % (2 * math.pi)) or 225}
    end
    result.minimapHidden = result.minimap.hide
    if result.autoPing then result.autoMark = false end
    if result.pickerOpenRight then result.pickerOpenLeft = false end
    return result
end

local function differs(values, defaults)
    for key, value in pairs(values) do
        local default = defaults[key]
        if type(value) == "table" and type(default) == "table" then
            if differs(value, default) then return true end
        elseif value ~= default then
            return true
        end
    end
    -- A missing key differs even if the default is false or a nested table.
    for key in pairs(defaults) do
        if values[key] == nil then return true end
    end
    return false
end

local character, active, eligible

-- app.db is an empty Lua 5.1 proxy. pairs/next only see its raw keys.
-- Enumerate this shallow view instead. Nested values still belong to their
-- original stores. Never persist or export the merged view.
function Preferences.Snapshot()
    local result = {}
    for key, value in pairs(character) do
        if not schema[key] then result[key] = value end
    end
    for key, value in pairs(active) do result[key] = value end
    return result
end

function Preferences.Load(saved, freshInstall)
    character = saved
    if type(QuestTargetsSettingsDB) ~= "table" then
        QuestTargetsSettingsDB = {preferences=freshInstall and {} or nil}
    end
    local account = QuestTargetsSettingsDB
    if type(account.preferences) == "table" then
        active = settings(account.preferences)
        account.preferences = active
        character.settingsDraft, character.settingsMigrationDeferred = nil, nil
    else
        -- Keep the original legacy fields untouched, including nested tables.
        -- Edits made while deciding survive logout in a separate draft.
        account.preferences = nil
        local original = settings(saved, true)
        eligible = differs(original, settings({}))
        local draft = character.settingsDraft
        if type(draft) == "table" then
            active = settings(draft)
        else
            active = original
        end
        character.settingsDraft = active
    end
    return setmetatable({}, {
        __index = function(_, key)
            if schema[key] then return active[key] end
            return saved[key]
        end,
        __newindex = function(_, key, value)
            if schema[key] then
                local previous = active[key]
                active[key] = value
                if NS.PilotChanged and value ~= previous then NS.PilotChanged(key) end
            else
                saved[key] = value
            end
        end,
    })
end

local dialog = "QUESTTARGETS_SHARE_SETTINGS"
function Preferences.Prompt(manual)
    Preferences.promptPending = nil
    if not character then return end
    if QuestTargetsSettingsDB.preferences then
        if manual then print(NS.L("shareActive")) end
        return
    end
    if not eligible and not (manual and differs(active, settings({}))) then
        if manual then print(NS.L("shareNoSettings")) end
        return
    end
    if character.settingsMigrationDeferred and not manual then return end
    if InCombatLockdown() then
        if manual then print(NS.L("commandCombat")) else Preferences.promptPending = true end
        return
    end
    if not manual and NS.ConnectWelcome and NS.UI.DatabaseNoticeActive() then
        Preferences.promptPending = true
        return
    end
    if not StaticPopupDialogs or not StaticPopup_Show then return end
    StaticPopupDialogs[dialog] = {
        text=NS.L("sharePrompt"), button1=NS.L("shareAccept"), button2=NS.L("shareLater"),
        timeout=0, whileDead=true, hideOnEscape=true,
        OnAccept=function()
            if QuestTargetsSettingsDB.preferences then return end
            active = settings(active)
            QuestTargetsSettingsDB.preferences = active
            character.settingsDraft, character.settingsMigrationDeferred = nil, nil
            if NS.UI.minimap then LibStub("LibDBIcon-1.0"):Refresh("QuestTargets", active.minimap) end
        end,
        OnCancel=function() character.settingsMigrationDeferred = true end,
    }
    StaticPopup_Show(dialog)
end
