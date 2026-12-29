local _, NS = ...
local Core = {}
NS.Core = Core
-- Conservative client-compatible byte budget. Never let the client truncate
-- a condition or a localized NPC name in the middle of a command.
Core.MACRO_BYTES = 255
local function readable(value)
    return not (issecretvalue and issecretvalue(value))
end
Core.Readable = readable

-- FileDataID of Sound/Interface/iDeselectTarget.ogg, not a SoundKit ID.
-- Keep this outside macrotext: only our hardware-click preparation opts in.
local DEAD_TARGET_SOUND = 567520
local soundSerial, soundMuted = 0, false
function Core.ReleaseDeadTargetSound()
    soundSerial = soundSerial + 1
    if soundMuted then pcall(UnmuteSoundFile, DEAD_TARGET_SOUND) end
    soundMuted = false
end
function Core.SetClickMacro(button, macro, settings)
    if InCombatLockdown() then return end
    button:SetAttribute("macrotext1", macro)
    Core.PrepareDeadTargetSound(macro, settings)
end

function Core.PrepareDeadTargetSound(macro, settings)
    if not settings or not settings.muteDeadTargetSound
        or type(macro) ~= "string" or not macro:find("/targetexact", 1, true)
        or type(MuteSoundFile) ~= "function" or type(UnmuteSoundFile) ~= "function"
        or not C_Timer or type(C_Timer.After) ~= "function" then return end
    local exists, dead, player = UnitExists("target"), UnitIsDeadOrGhost("target"), UnitIsPlayer("target")
    if not readable(exists) or not readable(dead) or not readable(player)
        or player then return end
    -- A search can acquire and clear a corpse in the same secure action, even
    -- when PreClick sees no target (or a living one). Inspect the action too.
    if not macro:find("/cleartarget", 1, true) and (not exists or not dead) then return end
    soundSerial = soundSerial + 1
    local serial = soundSerial
    -- Target-frame events can arrive after PostClick. A short bounded window
    -- covers those events without toggling global audio CVars or frame scripts.
    -- A repeated click renews the window; an older timer must not unmute it.
    local scheduled = pcall(C_Timer.After, 0.1, function()
        if serial ~= soundSerial or not soundMuted then return end
        Core.ReleaseDeadTargetSound()
    end)
    if scheduled and not soundMuted then
        soundMuted = pcall(MuteSoundFile, DEAD_TARGET_SOUND)
    elseif not scheduled and soundMuted then
        Core.ReleaseDeadTargetSound()
    end
end

function Core.IsRetail()
    if WOW_PROJECT_ID and WOW_PROJECT_MAINLINE then
        return WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
    end
    local interface = GetBuildInfo and select(4, GetBuildInfo())
    return type(interface) == "number" and interface >= 120000 and interface < 130000
end

function Core.NameplateUnit(plate)
    local function valid(unit)
        return readable(unit) and type(unit) == "string" and unit:match("^nameplate%d+$") and unit or nil
    end
    -- Forever's NamePlateBaseMixin exposes GetUnit()/unitToken; older clients
    -- used namePlateUnitToken. A released modern frame must not reuse old fields.
    if type(plate.GetUnit) == "function" then
        local ok, unit = pcall(plate.GetUnit, plate)
        return ok and valid(unit) or nil
    end
    return valid(plate.unitToken) or valid(plate.namePlateUnitToken)
end

function Core.Clean(text)
    if not readable(text) or type(text) ~= "string" then return "" end
    return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):match("^%s*(.-)%s*$"))
end

-- Preserve display spelling and exact targeting names. Some clients and
-- Lua 5.1 hosts lowercase ASCII only. Never lowercase individual UTF-8 bytes.
local fold = strlower
local lowerPairs = {}
if not fold or fold("ÄЯ") ~= "äя" then
    fold = nil
    local upper = "ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙÚÛÜÝÞŸŒŠŽĞŞİЁАБВГДЕЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"
    local lower = "àáâãäåæçèéêëìíîïðñòóôõöøùúûüýþÿœšžğşiёабвгдежзийклмнопрстуфхцчшщъыьэюя"
    local nextLower = lower:gmatch("[^\128-\191][\128-\191]*")
    for letter in upper:gmatch("[^\128-\191][\128-\191]*") do lowerPairs[letter] = nextLower() end
end

function Core.NameKey(text)
    if not readable(text) or type(text) ~= "string" then return "" end
    if fold then return fold(text) end
    return (text:gsub("[A-Z]", string.lower):gsub("[\194-\223][\128-\191]", lowerPairs))
end

function Core.SafeName(name)
    if not readable(name) or type(name) ~= "string" then return end
    name = Core.Clean(name)
    -- Never allow objective text or saved variables to inject macro commands/options.
    if name == "" or #name > 180 or name:find("[%c%[%];/|]") then return end
    return name
end

local function escape(text)
    return (text:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"))
end

-- Compile Blizzard's localized printf format, including positional placeholders.
-- Captures only the name; progress numbers deliberately are not captures.
function Core.NameFromFormat(text, formatText)
    if type(formatText) ~= "string" or formatText == "" then return end
    local pattern, position, names = "^", 1, 0
    while position <= #formatText do
        local first, last, token = formatText:find("(%%[sd])", position)
        local pf, pl, pt = formatText:find("(%%%d+%$[sd])", position)
        if pf and (not first or pf < first) then first, last, token = pf, pl, pt end
        if not first then pattern = pattern .. escape(formatText:sub(position)); break end
        pattern = pattern .. escape(formatText:sub(position, first - 1))
        if token:sub(-1) == "s" then
            names = names + 1
            pattern = pattern .. "(.-)"
        else
            pattern = pattern .. "%d+"
        end
        position = last + 1
    end
    if names ~= 1 then return end
    return Core.SafeName(text:match(pattern .. "$"))
end

function Core.MobName(objective)
    if objective.type ~= "monster" then return end
    local text = Core.Clean(objective.text)
    local name = Core.NameFromFormat(text, QUEST_MONSTERS_KILLED)
    if name then return name end
    -- Some clients expose raw objective labels rather than the formatted leaderboard.
    -- Restrict fallbacks to known kill formats; never use an item/event as an NPC name.
    name = Core.NameFromFormat(text, "%s getötet: %d/%d")
        or Core.NameFromFormat(text, "%s slain: %d/%d")
    if name then return name end
    -- Modern quest/tooltip formats also put the count first or omit it entirely.
    local label = Core.ObjectiveLabel(text)
    name = Core.NameFromFormat(label, "%s getötet")
        or Core.NameFromFormat(label, "%s slain")
        or Core.NameFromFormat(text, "%s: %d/%d")
    return name
end

function Core.ObjectiveLabel(text)
    text = Core.Clean(text):gsub("\194\160", " ")
    text = text:gsub("^%s*%d+%s*/%s*%d+%s*[:%-]?%s*", "")
        :gsub("%s*:?%s*%d+%s*/%s*%d+%s*$", "")
    return (Core.Clean(text):gsub("%s+", " "))
end

-- Master searches keep a living hostile in combat. An explicit picker selection
-- spends the player's click on switching to the chosen quest or mob.
local function combatTargetGuard(settings, compact)
    if settings and settings.explicitTarget then return "" end
    if compact then return "/stopmacro [combat,harm,nodead]\n" end
    return "/stopmacro [combat,exists,harm,nodead]\n"
end

-- An armed page can survive into combat after another target was selected.
-- With no leading clear, never risk marking that living target on a miss.
Core.EMPTY_TARGET_GUARD = "/stopmacro [combat,exists,nodead]"

local function searchPrefix(settings)
    if settings and settings.startEmpty then return Core.EMPTY_TARGET_GUARD end
    return combatTargetGuard(settings) .. "/cleartarget"
end

function Core.Macro(name, settings, allowFriendly, budget, hostileOnly)
    name = Core.SafeName(name)
    if not name then return end
    -- Let the client's targeting rules choose the match. No scan, attack, or cast.
    -- Discard a dead match; this cannot search past a corpse or cycle same-name mobs.
    local cleanup = hostileOnly and "\n/cleartarget [dead][noharm]" or "\n/cleartarget [dead]"
    local text = searchPrefix(settings) .. "\n/targetexact " .. name .. cleanup
    budget = budget or Core.MACRO_BYTES
    local fullSearch = #text <= budget
    if not fullSearch then
        -- An unusually long name gets a complete command of its own. Preserve
        -- the previous target on a miss instead of clearing it beforehand.
        text = combatTargetGuard(settings, true) .. "/targetexact " .. name .. cleanup
        if #text > budget then return nil end
    end
    local ping = Core.PingEnabled(settings)
    local marker = (fullSearch or (not ping and not allowFriendly))
        and Core.MarkerMacro(settings, false, allowFriendly) or ""
    if #text + #marker <= budget then text = text .. marker end
    return text
end

function Core.PingAvailable()
    return C_Ping and type(C_Ping.SendMacroPing) == "function"
end

function Core.PingCommand()
    local alias = SLASH_PING1
    -- Check ASCII separators explicitly so UTF-8 continuation bytes are allowed.
    if type(alias) == "string" and alias:match("^/[^%z\1-\32\127%[%];/|]+$") then return alias end
    return "/ping"
end

function Core.PingEnabled(settings)
    return settings and settings.autoPing and Core.PingAvailable()
end

function Core.TargetFeedbackMode(settings, button)
    local mode = settings.targetFeedback and settings.targetFeedback[button]
    if mode == 1 or mode == 2 then return mode end
    if mode == 3 then return Core.PingAvailable() and 3 or 1 end
    if button == "myTargets" then return 2 end
    if button == "rare" then return Core.PingAvailable() and 3 or 1 end
    if Core.PingEnabled(settings) then return 3 end
    return settings.autoMark and 2 or 1
end

function Core.TargetFeedbackSettings(settings, button)
    local mode = Core.TargetFeedbackMode(settings, button)
    return {autoMark = mode == 2, autoPing = mode == 3, markerIcon = settings.markerIcon}
end

function Core.MarkerMacro(settings, outsideCombat, allowFriendly)
    if Core.PingEnabled(settings) then
        -- Blizzard's native slash command runs inside the player's secure click.
        return "\n" .. Core.PingCommand() .. " [@target," .. (outsideCombat and "nocombat," or "")
            .. "exists," .. (allowFriendly and "" or "harm,") .. "nodead]"
    end
    if not settings or not settings.autoMark then return "" end
    local icon = settings.markerIcon
    if type(icon) ~= "number" or icon < 1 or icon > 8 or icon % 1 ~= 0 then return "" end
    -- Native ! syntax sets the marker without toggling an existing identical mark.
    return "\n/tm [" .. (outsideCombat and "nocombat," or "")
        .. "exists," .. (allowFriendly and "" or "harm,") .. "nodead] !" .. icon
end

-- nil means the client cannot currently confirm either tap state.
function Core.TapDenied(unit)
    if type(UnitIsTapDenied) ~= "function" then return end
    local ok, denied = pcall(UnitIsTapDenied, unit)
    if ok and readable(denied) and type(denied) == "boolean" then return denied end
end

function Core.TapAvailable(unit)
    return Core.TapDenied(unit) == false
end

local function personalName(entry, name)
    return entry.personal or (entry.personalNames and entry.personalNames[name])
end

-- Use identical eligibility rules for live clicks and the out-of-combat
-- fallback. Only keep names, never a plate token that can be recycled.
local function plateTarget(entry, unit, names)
    if not unit then return end
    local name = Core.SafeName(UnitName(unit))
    if not name or not names[name] then return end
    local exists, dead = UnitExists(unit), UnitIsDeadOrGhost(unit)
    local player, hostile = UnitIsPlayer(unit), UnitCanAttack("player", unit)
    if not readable(exists) or not exists or not readable(dead) or dead
        or not readable(player) or player or not readable(hostile) then return end
    if hostile or (entry.finisherNames and entry.finisherNames[name])
        or (hostile == false and personalName(entry, name)) then return name, hostile end
end

-- Rebuild on each hardware click: nameplate tokens can disappear or be reused.
-- Never retain a token for combat targeting or estimate distance from list order.
function Core.NextUnit(entry, entries, requireTap, rejectedName, visible)
    if InCombatLockdown() or not entry or not entry.name or not C_NamePlate
        or not C_NamePlate.GetNamePlates then return end
    local keys, names, candidates, seen, rank = {}, {}, {}, {}, {}
    if entry.distanceOrder then
        for index, name in ipairs(entry.nameList) do rank[name] = index end
    end
    for _, ref in ipairs(entry.refs) do keys[ref.key] = true end
    for name in pairs(entry.names or {}) do names[name] = true end
    if requireTap and not entry.names then names[entry.name] = true end
    for _, candidate in ipairs(entry.names and {} or entries) do
        if candidate.name then
            for _, ref in ipairs(candidate.refs) do
                if keys[ref.key] then names[candidate.name] = true end
            end
        end
    end
    local plateCount, closestDenied = 0, false
    for _, plate in pairs(C_NamePlate.GetNamePlates() or {}) do
        plateCount = plateCount + 1
        local unit = Core.NameplateUnit(plate)
        local name, hostile = plateTarget(entry, unit, names)
        if name then
            local guid = UnitGUID and UnitGUID(unit)
            local identity = readable(guid) and type(guid) == "string" and guid or unit
            if not seen[identity] then
                if not requireTap or Core.TapAvailable(unit) then
                    seen[identity] = true
                    if visible then visible[name] = true end
                    candidates[#candidates + 1] = {unit = unit, guid = readable(guid) and guid or nil,
                        friendly = not hostile, rank = rank[name], retryName = name == rejectedName}
                elseif name == entry.name then
                    closestDenied = true
                end
            end
        end
    end
    table.sort(candidates, function(a, b)
        -- /targetexact can return the same denied namesake. Try a different
        -- eligible name first when one is visible for this picker row.
        if a.retryName ~= b.retryName then return not a.retryName end
        if a.rank and b.rank and a.rank ~= b.rank then return a.rank < b.rank end
        if a.friendly ~= b.friendly then return not a.friendly end
        return tonumber(a.unit:match('%d+$')) < tonumber(b.unit:match('%d+$'))
    end)
    Core.lastCycle = {plates = plateCount, candidates = #candidates}
    local current = UnitGUID and UnitGUID("target")
    for index, candidate in ipairs(candidates) do
        local same = UnitIsUnit and UnitIsUnit(candidate.unit, "target")
        if (readable(same) and same) or (readable(current) and current and candidate.guid == current) then
            if #candidates == 1 then return end
            local nextCandidate = candidates[index % #candidates + 1]
            return nextCandidate.unit, nextCandidate.friendly, closestDenied
        end
    end
    return candidates[1] and candidates[1].unit, candidates[1] and candidates[1].friendly, closestDenied
end

local MIXED_STEP_YARDS = 15
local SEARCH_IDLE_SECONDS, SEARCH_STEP_YARDS = 10, 40

local function continuingPass(entry, state)
    local pass = state.searchPass
    if not pass or pass.key ~= entry.searchKey or state.fallbackMobCount ~= entry.mobCount
        or GetTime() - pass.lastPress >= SEARCH_IDLE_SECONDS then return end
    local old, now = state.fallbackPosition, NS.Proximity and NS.Proximity.position
    if old == now or (old and now and old.mapID == now.mapID and old.continent == now.continent) then
        return pass
    end
end

-- Share the existing scan's plate list, including guide-only sessions. A
-- passive refresh can change what is armed, never which names were tried.
function Core.RefreshSearchPlates(state)
    local entry = state and state.entry
    if not entry or InCombatLockdown() then return end
    local pass = continuingPass(entry, state)
    if not pass then return end
    pass.visible = {}
    if not C_NamePlate or type(C_NamePlate.GetNamePlates) ~= "function" then return end
    local plates = C_NamePlate.GetNamePlates() or {}
    for _, plate in pairs(plates) do
        local name = plateTarget(entry, Core.NameplateUnit(plate), entry.names)
        if name then pass.visible[name] = true end
    end
    return plates
end

-- One positional retry per pass, even when two nearby names repeatedly
-- trade places. A read-only preview never consumes this allowance.
local function retryFirst(entry, state, pass, live)
    if pass.rechecked or not entry.distanceOrder or not pass.tried[entry.name] then return false end
    if not live and pass.first ~= entry.name then return true end
    return not entry.mixedPersonal and NS.Proximity
        and NS.Proximity.MovedFrom(state.fallbackPosition, SEARCH_STEP_YARDS)
end

-- Reading the next page (e.g. to pre-arm a slot) must not spend a click.
function Core.SearchStart(entry, state, visible)
    if not state or not entry or state.fallbackMobCount ~= entry.mobCount then return end
    local proximity = NS.Proximity
    if proximity then
        proximity.Order(entry)
        local pass = continuingPass(entry, state)
        if state.searchPass and not pass then return end
        if pass then
            -- A visible name missed while off-plate gets one extra chance per
            -- pass. A still-visible miss must not trap the search on page one.
            local plates = visible or pass.visible
            for i, name in ipairs(entry.nameList) do
                if plates[name] and not pass.seen[name] and (i == 1 or pass.tried[name]) then
                    if entry.distanceOrder then return nil, nil, pass.tried, name end
                    -- Without spawn distances, use the existing split cursor.
                    -- A negative finisher index reserves the next click for it.
                    if entry.mobCount and i > entry.mobCount then
                        return state.fallbackIndex, -(i - entry.mobCount)
                    end
                    return i
                end
            end
        end
        if pass and entry.distanceOrder then
            if retryFirst(entry, state, pass, visible) then return nil, nil, pass.tried, entry.name end
            -- Only a stable ordering can reuse the cursor after a page wraps.
            local cursor = state.proximityKey == entry.proximityKey and state.fallbackIndex or nil
            return cursor, nil, pass.tried
        end
        if state.proximityKey ~= entry.proximityKey then return end
        if not pass and proximity.MovedFrom(state.fallbackPosition, entry.mixedPersonal and MIXED_STEP_YARDS) then return end
    end
    return state.fallbackIndex, state.fallbackFinisherIndex
end

function Core.SetSearchStart(entry, state, index, finisher, macro, visible)
    local pass
    if entry.searchKey and macro and index and #entry.nameList > 1 then
        pass = continuingPass(entry, state)
        if not pass then
            pass = {key=entry.searchKey, tried={}, seen={}, count=0}
        elseif retryFirst(entry, state, pass, visible) then
            pass.rechecked = true
        end
        pass.first, pass.lastPress = entry.name, GetTime()
        pass.visible = visible or pass.visible or {}
        -- Only count commands that fit the actual secure page, including the
        -- gamepad's unconditional first name and compact single-name fallback.
        for target in macro:gmatch("/targetexact ([^\n]+)") do
            local name = target:gsub("^%[noexists%] ", "")
            if pass.visible[name] then pass.seen[name] = true end
            if entry.names[name] and not pass.tried[name] then
                pass.tried[name] = true
                pass.count = pass.count + 1
            end
        end
        if pass.count >= #entry.nameList then pass = nil end
    end
    state.searchPass = pass
    state.proximityKey = entry.proximityKey
    state.fallbackMobCount = entry.mobCount
    state.fallbackPosition = NS.Proximity and NS.Proximity.position
    state.fallbackIndex, state.fallbackFinisherIndex = index, finisher
end

-- Only an executed page can count as a miss. Master inputs acknowledge it
-- in PostClick or the matching macro callback. A stale edit never spends it.
function Core.BeginSearch(attempt)
    if not attempt or attempt.click ~= Core.lastClick then return end
    Core.SetSearchStart(attempt.entry, attempt.state, attempt.nextIndex,
        attempt.nextFinisher, attempt.macro, attempt.visible)
    Core.pendingSearch = attempt
end

-- Only called for a verified current target. Check its role, not the whole list.
local function currentTargetFeedback(entry, settings)
    local name = Core.SafeName(UnitName("target"))
    local allowFriendly = personalName(entry, name) or (entry.finisherNames and entry.finisherNames[name])
    return Core.MarkerMacro(settings, true, allowFriendly)
end

function Core.ClickMacro(entry, entries, settings, state, preserveEntry, positionSampled, keepCurrent)
    Core.ConfirmSearchResult()
    Core.pendingSearch = nil -- a new hardware click supersedes the previous attempt
    Core.lastCycle = nil
    Core.lastClick = {path = "Keine Mobnamen", combat = InCombatLockdown()}
    if not entry or not entry.name then return end
    local budget = settings and settings.macroBudget or Core.MACRO_BYTES
    local proximity = NS.Proximity
    if proximity and not Core.lastClick.combat and not positionSampled then proximity.Sample() end
    -- Prefer a concrete visible quest unit on the first click. If no valid
    -- nameplate token exists, fall back to name search for distant targets.
    local validCurrent = Core.ValidCurrentTarget(entry)
    local requireTap = settings and settings.explicitTarget
    local rejectedName
    if requireTap and validCurrent and not Core.TapAvailable("target") then
        rejectedName = Core.SafeName(UnitName("target"))
        validCurrent = false
    end
    local visible = entry.searchKey and {} or nil
    local unit, friendly, closestDenied
    if not (keepCurrent and validCurrent) then
        unit, friendly, closestDenied = Core.NextUnit(entry, entries, requireTap, rejectedName, visible)
    end
    -- Keep distance priority on acquisition. During a pass use the ordered
    -- search even for the first name so a visible miss cannot reset progress.
    if entry.distanceOrder and not validCurrent and unit and not (rejectedName or closestDenied)
        and (Core.SafeName(UnitName(unit)) ~= entry.name or (state and continuingPass(entry, state))) then
        unit, friendly = nil, nil
    end
    Core.lastClick.validCurrent = validCurrent
    Core.lastClick.unit = unit
    Core.lastClick.path = unit and "Namensplaketten-Wechsel" or (validCurrent and "Ziel behalten" or "Namenssuche")
    if validCurrent and not unit then
        -- A distant valid target may have no nameplate. Never clear it merely
        -- because there are no visible alternatives to cycle to.
        if state then state.searchPass = nil end
        return currentTargetFeedback(entry, settings)
    end
    if not validCurrent and not unit and preserveEntry
        and Core.ValidCurrentTarget(preserveEntry) then
        -- Even /targetexact can drop the old target when the next guide name
        -- cannot be found. Keep it until another visible candidate exists.
        Core.lastClick.path = "Ziel behalten"
        Core.lastClick.validCurrent = true
        return currentTargetFeedback(preserveEntry, settings)
    end
    if not validCurrent and not unit then
        local startIndex, finisherIndex, tried, retry = Core.SearchStart(entry, state, visible)
        if rejectedName and entry.nameList and entry.nameList[startIndex or 1] == rejectedName then
            startIndex = (startIndex or 1) % #entry.nameList + 1
        end
        local macro, nextIndex, nextFinisher, pageStart =
            Core.EntryMacro(entry, settings, startIndex, finisherIndex, budget, tried, retry)
        if state then
            local attempt = {state = state, entry = entry, macro = macro, visible = visible,
                startIndex = pageStart or startIndex, finisherIndex = finisherIndex,
                nextIndex = nextIndex, nextFinisher = nextFinisher,
                proximityKey = entry.proximityKey, click = Core.lastClick, requireTap = requireTap}
            if settings and settings.deferSearch then return macro, attempt end
            Core.BeginSearch(attempt)
        end
        return macro
    end
    if state then state.fallbackIndex, state.fallbackFinisherIndex, state.searchPass = nil, nil, nil end
    -- A readable nameplate token is useful for detection, but direct secure
    -- targeting of that token fails on the tested client. Use its verified name.
    -- This is a name search, NOT selection of a particular same-name instance.
    local name = Core.SafeName(UnitName(unit))
    if not name then return (Core.EntryMacro(entry, settings, nil, nil, budget)) end
    local personal = personalName(entry, name)
    if requireTap or personal then
        Core.lastClick.name = name
        local restore = validCurrent and "\n/targetlasttarget [nocombat,noexists]" or ""
        local macro = Core.Macro(name, settings, personal, budget - #restore, not personal)
        return macro and macro .. restore or nil
    end
    Core.lastClick.path = "Namenssuche aus Namensplakette"
    Core.lastClick.name = name
    -- Do not clear an existing valid target if the visible unit disappears.
    local ping = Core.PingEnabled(settings)
    if ping then
        local clear = (validCurrent or (preserveEntry and Core.ValidCurrentTarget(preserveEntry)))
            and "" or "/cleartarget [nocombat]\n"
        local macro = clear .. "/targetexact [nocombat] " .. name
        local marker = Core.MarkerMacro(settings, true, friendly)
        if #macro + #marker <= budget then return macro .. marker end
        if #macro <= budget then return macro end
        return "/targetexact [nocombat] " .. name
    end
    local search = "/targetexact [nocombat] " .. name
    if not friendly then
        local marked = search .. Core.MarkerMacro(settings, true)
        return #marked <= budget and marked or search
    end
    local marker = Core.MarkerMacro(settings, true, true)
    if marker == "" then return search end
    -- A missed search must not mark the previous target. Restore a verified
    -- previous quest target only after the guarded marker command has run.
    local macro = "/cleartarget [nocombat]\n" .. search .. marker
    if validCurrent or (preserveEntry and Core.ValidCurrentTarget(preserveEntry)) then
        macro = macro .. "\n/targetlasttarget [nocombat,noexists]"
    end
    return #macro <= budget and macro or search
end

function Core.PrepareQuestRowClick(button, app, feedback, explicitTarget)
    -- A quest row selects a target once. Repeating /targetexact can drop
    -- the current unit when the next nameplate shares its name or disappears.
    local settings = Core.TargetFeedbackSettings(app.db, feedback)
    -- Picker rows use their already sampled display order and require an available tap.
    settings.explicitTarget = explicitTarget
    Core.SetClickMacro(button, Core.ClickMacro(button.entry, {}, settings, button, nil, explicitTarget, true), app.db)
end

function Core.ValidCurrentTarget(entry, allowFriendly)
    if InCombatLockdown() then return false end
    local exists, dead = UnitExists("target"), UnitIsDeadOrGhost("target")
    local player, hostile = UnitIsPlayer("target"), UnitCanAttack("player", "target")
    if not readable(exists) or not exists or not readable(dead) or dead
        or not readable(player) or player or not readable(hostile) then return false end
    local name = Core.SafeName(UnitName("target"))
    if not name then return false end
    if entry.finisherNames and entry.finisherNames[name] then return true end
    if not hostile and not allowFriendly and not (hostile == false and personalName(entry, name)) then return false end
    return entry.names and entry.names[name] == true or (not entry.names and entry.name == name)
end

function Core.SearchMacroMatches(entry, macro)
    if not Core.ValidCurrentTarget(entry) then return false end
    local name = Core.SafeName(UnitName("target"))
    if not name then return false end
    -- Only credit a living, valid target actually included in this attempt.
    -- Also covers the single-name fallback for unusually long NPC names.
    local text = macro .. "\n"
    return text:find("/targetexact [noexists] " .. name .. "\n", 1, true) ~= nil
        or text:find("/targetexact [nocombat] " .. name .. "\n", 1, true) ~= nil
        or text:find("/targetexact " .. name .. "\n", 1, true) ~= nil
end

function Core.ConfirmSearchResult()
    local attempt = Core.pendingSearch
    if not attempt or not attempt.macro or InCombatLockdown() then return end
    local entry = attempt.state.entry or attempt.entry
    if entry.questID ~= attempt.entry.questID
        or entry.mobCount ~= attempt.state.fallbackMobCount
        or entry.proximityKey ~= attempt.proximityKey
        or (attempt.requireTap and not Core.TapAvailable("target"))
        or not Core.SearchMacroMatches(entry, attempt.macro) then return end
    attempt.state.fallbackIndex = attempt.startIndex
    attempt.state.fallbackFinisherIndex = attempt.finisherIndex
    attempt.state.searchPass = nil
    attempt.click.selected = "true"
    Core.pendingSearch = nil
end

function Core.RecordClickResult()
    Core.ConfirmSearchResult()
    local click = Core.lastClick
    if click and click.name and not InCombatLockdown() then
        local name = Core.SafeName(UnitName("target"))
        local dead, player = UnitIsDeadOrGhost("target"), UnitIsPlayer("target")
        click.selected = tostring(name == click.name and readable(dead) and not dead
            and readable(player) and not player)
        return
    end
    if not click or not click.unit or not UnitIsUnit or InCombatLockdown() then return end
    local same = UnitIsUnit(click.unit, "target")
    click.selected = readable(same) and tostring(same) or "nicht lesbar"
end

-- Reserve only the objectives that would have fit on the first click without
-- My Targets. Keep distance order everywhere else, including visible units.
local function macroNames(entry, room, targetLine)
    local names = entry.nameList
    if not entry.mixedPersonal then return names end
    -- The guard for a live target can change the space left for names.
    if entry.macroOrderKey ~= entry.proximityKey or not entry.macroOrders then
        entry.macroOrderKey, entry.macroOrders = entry.proximityKey, {}
    end
    if entry.macroOrders[room] then return entry.macroOrders[room] end

    local first, left, personalBytes = {}, room, 0
    local displaced = false
    for _, name in ipairs(names) do
        if entry.personalNames[name] then
            if personalBytes <= room then personalBytes = personalBytes + #targetLine(name) end
        else
            local cost = #targetLine(name)
            -- A long first name can still use the single-name fallback.
            if cost > left and #first > 0 then break end
            first[#first + 1] = name
            left = left - cost
            if personalBytes > 0 and personalBytes > left then displaced = true end
        end
    end
    if displaced then
        local remaining = #first
        for _, name in ipairs(names) do
            if remaining > 0 and not entry.personalNames[name] then
                remaining = remaining - 1
            else
                first[#first + 1] = name
            end
        end
        names = first
    end
    entry.macroOrders[room] = names
    return names
end

local function entryPage(entry, settings, startIndex, finisherIndex, budget, tried, retry)
    if not entry or not entry.name then return end
    if not entry.names then return Core.Macro(entry.name, settings, entry.personal, budget) end
    budget = budget or Core.MACRO_BYTES
    -- Combat does not permit validating arbitrary current target names. Preserve
    -- any living hostile target rather than risk losing an already valid one.
    local commands = searchPrefix(settings)
    local hasFinishers = entry.finisherNames and next(entry.finisherNames) ~= nil
    local tail = Core.MarkerMacro(settings, false, entry.personal or hasFinishers)
    -- Leave no dead match blocking subsequent alternatives. Keep within the
    -- secure macro text budget; the visible-unit cycle still includes all names.
    if NS.Proximity then NS.Proximity.Order(entry) end
    local count = #entry.nameList
    if count == 0 then return end
    local function targetLine(name)
        -- Legacy Master pages are still rebuilt to verify ownership at login.
        local cleanup = entry.hostileOnlyNames and entry.hostileOnlyNames[name] and "[dead][noharm]" or "[dead]"
        return "\n/targetexact [noexists] " .. name .. "\n/cleartarget " .. cleanup
    end
    local mobCount = entry.mobCount or 0
    if hasFinishers and not entry.distanceOrder and mobCount >= 0 and mobCount < count then
        local finisherCount = count - mobCount
        local firstFinisher = type(finisherIndex) == "number"
            and ((math.abs(finisherIndex) - 1) % finisherCount + 1) or 1
        local reserved = targetLine(entry.nameList[mobCount + firstFinisher])
        local mobIndex = mobCount > 0 and
            (type(startIndex) == "number" and ((startIndex - 1) % mobCount + 1) or 1) or 1
        -- If both roles cannot fit in one macro, try the mob first and the NPC
        -- on the next unsuccessful click. A negative cursor records that debt.
        -- Never let the reserved NPC line permanently starve a long mob name.
        if type(finisherIndex) == "number" and finisherIndex < 0 then
            return Core.Macro(entry.nameList[mobCount + firstFinisher], settings, true, budget),
                mobIndex, firstFinisher % finisherCount + 1
        end
        if mobCount > 0 and #commands + #targetLine(entry.nameList[mobIndex])
            + #reserved + #tail > budget then
            for _ = 1, mobCount do
                local name = entry.nameList[mobIndex]
                local macro = Core.Macro(name, settings, personalName(entry, name), budget)
                mobIndex = mobIndex % mobCount + 1
                if macro then return macro, mobIndex, -firstFinisher end
            end
            -- No objective fits. Try each remaining NPC once, then stop.
            for _ = 1, finisherCount do
                local macro = Core.Macro(entry.nameList[mobCount + firstFinisher], settings, true, budget)
                firstFinisher = firstFinisher % finisherCount + 1
                if macro then return macro, mobIndex, firstFinisher end
            end
            return nil
        end
        -- Always leave room for a ready quest NPC. Otherwise many mob names
        -- push every finisher past the 255-byte secure macro limit.
        for _ = 1, mobCount do
            local line = targetLine(entry.nameList[mobIndex])
            if #commands + #line + #reserved + #tail > budget then break end
            commands = commands .. line
            mobIndex = mobIndex % mobCount + 1
        end
        if #commands + #reserved + #tail > budget then
            return Core.Macro(entry.nameList[mobCount + firstFinisher], settings, true, budget),
                mobIndex, firstFinisher % finisherCount + 1
        end
        commands = commands .. reserved
        local nextFinisher = firstFinisher % finisherCount + 1
        for _ = 2, finisherCount do
            local line = targetLine(entry.nameList[mobCount + nextFinisher])
            if #commands + #line + #tail > budget then break end
            commands = commands .. line
            nextFinisher = nextFinisher % finisherCount + 1
        end
        return commands .. tail, mobIndex, nextFinisher
    end
    local index = type(startIndex) == "number" and ((startIndex - 1) % count + 1) or 1
    local names = macroNames(entry, budget - #commands - #tail, targetLine)
    if tried then
        for offset = 0, count - 1 do
            local i = (index + offset - 1) % count + 1
            local name = names[i]
            if name == retry or (not retry and not tried[name]) then
                -- An unrepresentable name is never in the executed macro.
                -- Do not let it restart every page at the same successor.
                if #commands + #targetLine(name) + #tail <= budget or Core.Macro(name, settings,
                    personalName(entry, name), budget, entry.hostileOnlyNames and entry.hostileOnlyNames[name]) then
                    index = i
                    break
                end
            end
        end
    end
    -- If this page succeeds, reacquire from where the re-ranked search began.
    local pageStart = tried and index or nil
    local retryClosest, triedPersonal = false, false
    if entry.retryClosest and index ~= 1 then
        local closest = targetLine(names[1])
        -- Keep at least one slot for the next candidate, even with long names.
        if #commands + #closest + #targetLine(names[index]) + #tail <= budget then
            commands = commands .. closest
            retryClosest = true
        end
    end
    for offset = 1, count do
        if not retryClosest or index ~= 1 then
            local name = names[index]
            local line = targetLine(name)
            if #commands + #line + #tail > budget then
                if offset == 1 then return Core.Macro(name, settings,
                    personalName(entry, name) or (entry.finisherNames and entry.finisherNames[name] == true), budget,
                    entry.hostileOnlyNames and entry.hostileOnlyNames[name]), index % count + 1, nil, pageStart end
                break
            end
            commands = commands .. line
            if entry.personalNames and entry.personalNames[name] then triedPersonal = true end
        end
        index = index % count + 1
    end
    -- A page of quest mobs alone must still require harm for pings and marks.
    if triedPersonal and not hasFinishers then tail = Core.MarkerMacro(settings, false, true) end
    return commands .. tail, index, nil, pageStart
end

function Core.EntryMacro(entry, settings, startIndex, finisherIndex, budget, tried, retry)
    -- A single name can exceed the remaining bytes even in compact mode.
    -- Follow the same cursors as a missed page, including alternating roles.
    -- Bound retries when no complete candidate fits; never split a UTF-8 name.
    local remaining
    repeat
        local macro, nextIndex, nextFinisher, pageStart = entryPage(entry, settings, startIndex, finisherIndex, budget, tried, retry)
        tried, retry = nil, nil
        if macro and settings and settings.startEmpty then
            -- The first name on this page is unconditional. Later names must
            -- still respect a successful match, including on rotated pages.
            macro = macro:gsub("\n/targetexact %[noexists%] ", "\n/targetexact ", 1)
        end
        if macro or not nextIndex then return macro, nextIndex, nextFinisher, pageStart end
        remaining = (remaining or #entry.nameList * (nextFinisher and 2 or 1)) - 1
        startIndex, finisherIndex = nextIndex, nextFinisher
    until remaining <= 0
    return nil
end

-- Preserve objective-level source data, but display each quest exactly once.
function Core.QuestEntries(entries)
    local result, byID = {}, {}
    for _, source in ipairs(entries) do
        for _, ref in ipairs(source.refs) do
            local quest = byID[ref.questID]
            if not quest then
                quest = {questID = ref.questID, title = ref.title, refs = {}, names = {},
                    nameList = {}, keys = {}, done = 0, total = 0}
                byID[ref.questID] = quest
                result[#result + 1] = quest
            end
            if not quest.keys[ref.key] then
                quest.keys[ref.key] = true
                quest.refs[#quest.refs + 1] = ref
                quest.done = quest.done + ref.done
                quest.total = quest.total + ref.total
            end
            if source.name and not quest.names[source.name] then
                quest.names[source.name] = true
                quest.nameList[#quest.nameList + 1] = source.name
            end
        end
    end
    for _, quest in ipairs(result) do
        table.sort(quest.nameList)
        table.sort(quest.refs, function(a, b) return a.key < b.key end)
        quest.name = quest.nameList[1]
        local outsideZoneNames
        for _, ref in ipairs(quest.refs) do
            if ref.outsideZoneNames then
                for name in pairs(ref.outsideZoneNames) do
                    if not quest.names[name] then
                        outsideZoneNames = outsideZoneNames or {}
                        outsideZoneNames[name] = true
                    end
                end
            end
        end
        if outsideZoneNames then
            local list = {}
            for name in pairs(outsideZoneNames) do list[#list + 1] = name end
            table.sort(list)
            quest.outsideZoneNameList = list
        end
    end
    return result
end

function Core.TrackerButtonsEnabled(db, key)
    -- Tracker integrations have their own switches, independent of the target bar.
    return db[key] ~= false
end

function Core.QuestEntriesFor(app, all)
    local source = (all and app.allEntries or app.entries) or {}
    if all and source == app.entries then return Core.QuestEntriesFor(app, false) end
    local valueKey = all and "allQuestEntries" or "questEntries"
    local sourceKey = all and "allQuestEntriesSource" or "questEntriesSource"
    if app[sourceKey] ~= source then
        app[valueKey] = Core.QuestEntries(source)
        app[sourceKey] = source
    end
    return app[valueKey]
end

function Core.ObjectiveKey(questID, index)
    return tostring(questID) .. ":" .. tostring(index)
end

function Core.Signature(objective)
    return tostring(objective.type) .. ":" .. Core.ObjectiveLabel(objective.text)
end

local function classicQuestInfo(index)
    local title, _, _, isHeader, _, complete, _, questID = GetQuestLogTitle(index)
    return {title=title, isHeader=isHeader, questID=questID, complete=complete}
end

local function logReaders(api)
    local classic = type(GetNumQuestLogEntries) == "function" and type(GetQuestLogTitle) == "function"
    if api and type(api.GetNumQuestLogEntries) == "function" and type(api.GetInfo) == "function" then
        return api.GetNumQuestLogEntries, api.GetInfo, true, classic
    end
    if classic then return GetNumQuestLogEntries, classicQuestInfo, false, true end
end

function Core.ReadQuests(watchedOnly, includeAll, previous, removed)
    local api = C_QuestLog
    local size, infoAt, modern, classic = logReaders(api)
    if not api or type(api.GetQuestObjectives) ~= "function" or not size then
        return {}, NS.L("apiMissing")
    end
    -- The master and filtered list share quest objects from one log traversal.
    local all = watchedOnly and includeAll and {} or nil
    local filterError
    if watchedOnly and not (modern and type(api.GetQuestWatchType) == "function")
        and not (classic and type(IsQuestWatched) == "function") then
        filterError = NS.L("filterMissing")
        if not all then return {}, filterError end
    end
    local result, seen, pending = {}, {}, false
    local byID, missing = {}, 0
    for _, old in ipairs(previous or {}) do byID[old.id] = old end
    local count = size()
    if not readable(count) or type(count) ~= "number" then return {}, filterError or NS.L("logPending"), true end
    local zone
    for index = 1, count do
        local info = infoAt(index)
        if not readable(info) or not info or not readable(info.isHeader)
            or (not info.isHeader and (not readable(info.questID) or not info.questID)) then
            pending, missing = true, missing + 1
        elseif info.isHeader then
            local heading = Core.Clean(info.title)
            zone = heading ~= "" and heading or nil
        elseif removed and removed[info.questID] then
            -- The removal event can precede multiple stale quest log updates.
            -- Wait for the row to disappear or for an explicit new acceptance.
            pending = true
        elseif type(info.questID) == "number" and info.questID > 0 and not seen[info.questID] then
            seen[info.questID] = true
            local included = not filterError
            if watchedOnly and included then
                if modern and type(api.GetQuestWatchType) == "function" then
                    local watch = api.GetQuestWatchType(info.questID)
                    included = readable(watch) and watch ~= nil
                else
                    local watch = IsQuestWatched(index)
                    included = readable(watch) and (watch == true or watch == 1)
                end
            end
            if included or all then
                local objectives = api.GetQuestObjectives(info.questID)
                local ready = not modern and readable(info.complete) and info.complete == 1
                if type(api.ReadyForTurnIn) == "function" then
                    local ok, value = pcall(api.ReadyForTurnIn, info.questID)
                    ready = ok and readable(value) and value == true
                elseif type(api.IsComplete) == "function" then
                    local ok, value = pcall(api.IsComplete, info.questID)
                    ready = ok and readable(value) and value == true
                end
                local quest = {id = info.questID, title = Core.Clean(info.title), zone = zone,
                    objectives = {}, typeCounts = {}, ready = ready}
                if quest.title == "" then quest.title = "Quest " .. info.questID end
                local incomplete = not readable(objectives) or type(objectives) ~= "table"
                if not incomplete then
                    for objectiveIndex, source in ipairs(objectives) do
                        if readable(source.type) and type(source.type) == "string" then
                            quest.typeCounts[source.type] = (quest.typeCounts[source.type] or 0) + 1
                        end
                        if readable(source.text) and source.text == nil then incomplete = true end
                        if readable(source.finished) and readable(source.type) and readable(source.text)
                            and readable(source.numFulfilled) and readable(source.numRequired)
                            and not ready and not source.finished and type(source.type) == "string"
                            and type(source.text) == "string" then
                            local done = type(source.numFulfilled) == "number" and source.numFulfilled or 0
                            local total = type(source.numRequired) == "number" and source.numRequired or 0
                            if total <= 0 or done < total then
                                quest.objectives[#quest.objectives + 1] = {
                                    index = objectiveIndex, text = source.text, type = source.type,
                                    done = done, total = total,
                                }
                            end
                        end
                    end
                end
                if incomplete and not ready then
                    pending = true
                    -- Preserve this quest alone. Other quests can still advance.
                    quest = byID[quest.id] or quest
                end
                quest.included = watchedOnly and included or nil
                if included then result[#result + 1] = quest end
                if all then all[#all + 1] = quest end
            end
        end
    end
    -- A missing row can also be a header. Never duplicate a moved quest or
    -- resurrect a confirmed turn-in while Blizzard is rebuilding the log.
    if missing > 0 then
        for _, old in ipairs(previous or {}) do
            if not seen[old.id] and not (removed and removed[old.id]) then
                local included = not watchedOnly or old.included
                if watchedOnly and modern and type(api.GetQuestWatchType) == "function" then
                    local watch = api.GetQuestWatchType(old.id)
                    included = readable(watch) and watch ~= nil
                end
                if not filterError and included then result[#result + 1] = old end
                if all then all[#all + 1] = old end
                missing = missing - 1
                if missing == 0 then break end
            end
        end
    end
    return result, filterError, pending, all
end

function Core.SameQuestInput(snapshot, quest)
    if not snapshot or snapshot.title ~= quest.title or snapshot.id ~= quest.id
        or #snapshot.objectives ~= #quest.objectives then return false end
    for index, objective in ipairs(quest.objectives) do
        local previous = snapshot.objectives[index]
        if previous.index ~= objective.index or previous.type ~= objective.type
            or previous.text ~= objective.text then return false end
    end
    for kind, count in pairs(quest.typeCounts or {}) do
        if (snapshot.typeCounts or {})[kind] ~= count then return false end
    end
    for kind, count in pairs(snapshot.typeCounts or {}) do
        if (quest.typeCounts or {})[kind] ~= count then return false end
    end
    return true
end

local function resolutionSnapshot(quest, names, outsideZoneNames, npcIDs)
    local snapshot = {id = quest.id, title = quest.title, objectives = {}, typeCounts = {},
        names = names, outsideZoneNames = outsideZoneNames, npcIDs = npcIDs}
    for index, objective in ipairs(quest.objectives) do
        snapshot.objectives[index] = {index = objective.index, type = objective.type, text = objective.text}
    end
    for kind, count in pairs(quest.typeCounts or {}) do snapshot.typeCounts[kind] = count end
    return snapshot
end

function Core.BuildEntries(quests, learned, resolutionCache, collectIDs)
    local entries, byName, activeKeys = {}, {}, {}
    local unresolved, objectives = 0, 0
    for _, quest in ipairs(quests) do
        local cached = resolutionCache and resolutionCache[quest.id]
        local databaseNames, outsideZoneNames
        if Core.SameQuestInput(cached, quest) and (not collectIDs or cached.npcIDs) then
            databaseNames, outsideZoneNames = cached.names, cached.outsideZoneNames
        else
            local resolve = NS.Resolvers and NS.Resolvers.Resolve or NS.Database and NS.Database.Resolve
            local npcIDs = collectIDs and {} or nil
            if resolve then databaseNames, outsideZoneNames = resolve(quest, npcIDs) end
            databaseNames = databaseNames or {}
            if resolutionCache then
                resolutionCache[quest.id] = resolutionSnapshot(quest, databaseNames, outsideZoneNames, npcIDs)
            end
        end
        for _, objective in ipairs(quest.objectives) do
            objectives = objectives + 1
            local key = Core.ObjectiveKey(quest.id, objective.index)
            local signature = Core.Signature(objective)
            local saved = learned[key]
            local names, unique, observed = {}, {}, {}
            local dbNames = databaseNames[objective.index] or {}
            for name in pairs(dbNames) do
                if Core.SafeName(name) == name then unique[name] = true end
            end
            if type(saved) == "table" and saved.signature == signature and type(saved.names) == "table" then
                for name, confirmed in pairs(saved.names) do
                    local outside = outsideZoneNames and outsideZoneNames[objective.index]
                    if confirmed == true and Core.SafeName(name) == name
                        and (not (outside and outside[name]) or NS.Scanner.ObservedHere(saved, name)) then
                        unique[name], observed[name] = true, true
                    end
                end
            end
            for name in pairs(unique) do names[#names + 1] = name end
            table.sort(names)
            if #names == 0 and not (NS.Database and NS.Database.BlockedByZone(quest.id, objective.index)) then
                local parsed = Core.MobName(objective)
                if parsed then names[1] = parsed end
            end
            local ref = {key = key, signature = signature, questID = quest.id, title = quest.title,
                text = Core.Clean(objective.text), done = objective.done, total = objective.total,
                outsideZoneNames = outsideZoneNames and outsideZoneNames[objective.index],
            }
            activeKeys[key] = ref
            if #names == 0 then
                unresolved = unresolved + 1
                entries[#entries + 1] = {refs = {ref}, done = ref.done, total = ref.total}
            end
            for _, name in ipairs(names) do
                local entry = byName[name]
                if not entry then
                    entry = {name = name, refs = {}, done = 0, total = 0}
                    entries[#entries + 1] = entry
                    byName[name] = entry
                end
                local displayRef = {}
                for field, value in pairs(ref) do displayRef[field] = value end
                displayRef.detected = observed[name] == true
                displayRef.database = dbNames[name] == true
                entry.refs[#entry.refs + 1] = displayRef
                entry.done = entry.done + ref.done
                entry.total = entry.total + ref.total
            end
        end
    end
    -- Keep questlog order within each group, but put usable target buttons first.
    local sorted = {}
    for _, entry in ipairs(entries) do if entry.name then sorted[#sorted + 1] = entry end end
    for _, entry in ipairs(entries) do if not entry.name then sorted[#sorted + 1] = entry end end
    return sorted, {unresolved = unresolved, objectives = objectives, activeKeys = activeKeys}
end
