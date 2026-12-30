-- Only the last 1.9.x build announces the switch. No dependency on Connect or a guide.
local _, NS = ...
local L, Notes = NS.L, NS.PatchNotes
local Notice = {}
NS.ConnectNotice = Notice

local VERSION, CAMPAIGN = "1.9.23", "pre2-connect-v1"
local TEXT, INSET = 560, 34
local WIDTH = TEXT + 2 * INSET
local ACTION_WIDTH = 132
local window, returningTo

-- The keys are installation folders. Probe only known names and never load a
-- host, call its API or save a player's addon list. Alternate modules share a row.
local plugins = {
    {"Questie", "NextQuestie"},
    {"RXPGuides", "NextRestedXP", "RestedXP"},
    {"OpenXP", "NextOpenXP"},
    {"Polestar", "NextPolestar"},
    {"FollowTheArrow", "NextFollowTheArrow", "Follow The Arrow"},
    {"Guidelime", "NextGuidelime"},
    {"AdventureGuideForever", "NextAdventureGuide", "Adventure Guide Forever"},
    {"WoWPro", "NextWoWPro", "WoW-Pro Guides", "WoWPro_Leveling"},
    {"EllesmereUIQuestTracker", "NextEllesmere", "EllesmereUI"},
    {"FlareUI", "NextFlareUI"},
    {"OneMoreQuest", "NextOneMoreQuest"},
    {"DaylightUI_Quests", "NextDaylightUI", "DaylightUI", "DaylightUI"},
    {"QuestonForever", "NextQueston", "Queston Forever"},
    {"RareScanner", "NextRareScanner"},
    {"SilverDragon", "NextSilverDragon"},
    {"ItemTree", "NextItemTree"},
    {"Bartender4", "NextBartender4"},
    {"ShortestPathForever", "NextShortestPathForever", "Shortest Path Forever"},
}

local function query(fn, name, ...)
    if type(fn) ~= "function" then return end
    local ok, value, complete = pcall(fn, name, ...)
    if not ok or not NS.Core.Readable(value) or not NS.Core.Readable(complete) then return end
    return value, complete
end

-- Prefer a running addon to one enabled for loading later. An unavailable
-- API must not be interpreted as a successful scan with no matches.
local function activity(name, character)
    -- Modern clients return loadedOrLoading, loaded. Prefer the completed state.
    local loaded, complete = query(C_AddOns and C_AddOns.IsAddOnLoaded, name)
    if type(complete) == "boolean" then loaded = complete end
    if loaded == nil then loaded = query(IsAddOnLoaded, name) end
    if loaded == true then return 2 end
    if C_AddOns then
        local exists = query(C_AddOns.DoesAddOnExist, name)
        if exists == false then return 0 end
        local state = query(C_AddOns.GetAddOnEnableState, name, character)
        -- Without the current GUID, Some (1) may only refer to another character.
        if not character and state == 1 then return end
        if type(state) == "number" then return state > 0 and 1 or 0 end
    end
    if loaded == false then return 0 end
end

local function detect()
    local character = query(UnitGUID, "player")
    if type(character) ~= "string" or character == "" then character = nil end
    local result = {matches = {}, builtIn = {}, character = character}
    local best = 0
    for _, plugin in ipairs(plugins) do
        local score = activity(plugin[1], character)
        if plugin[4] and score ~= 2 then
            local alias = activity(plugin[4], character)
            if alias and alias > 0 then
                score = math.max(score or 0, alias)
            elseif not alias and score == 0 then
                score = nil
            end
        end
        if not score then
            result.unknown = true
        elseif score > 0 then
            local name = plugin[3] or plugin[1]
            result.matches[#result.matches + 1] = {name = name, folder = plugin[2]}
            if score > best then best, result.example = score, name end
        end
    end
    if (activity("QuestieDB", character) or 0) > 0 then result.builtIn[#result.builtIn + 1] = "QuestieDB" end
    if (activity("AddonGazette", character) or 0) > 0 then result.builtIn[#result.builtIn + 1] = "Addon Gazette" end
    return result
end

local gold, mint = {1, .83, .51}, {.60, .91, .82}
local brass, teal = {.59, .45, .24}, {.26, .55, .50}
local rule = {.31, .29, .25}

local function label(parent, width, align, color, font)
    local text = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    text:SetWidth(width)
    text:SetJustifyH(align or "LEFT")
    text:SetSpacing(3)
    if color then text:SetTextColor(unpack(color)) end
    return text
end

local function texture(parent, color, layer)
    local region = parent:CreateTexture(nil, layer or "BACKGROUND")
    region:SetColorTexture(color[1], color[2], color[3], 1)
    return region
end

-- Reuse the same anchors when switching language or page.
local function place(region, x, y, width, height)
    region:SetPoint("TOPLEFT", region:GetParent(), "TOPLEFT", x, -y)
    if width then region:SetSize(width, height) end
end

local function write(text, value, x, y)
    text:SetText(Notes.Highlight(value))
    place(text, x, y)
    text:Show()
    return math.ceil(text:GetStringHeight() or 0)
end

-- Center arrows on the nodes, independently of the caption's translated height.
local function leftArrow(parent, tip, tail)
    if not parent.CreateLine then
        local text = label(parent, tail - tip, "CENTER", gold)
        text:SetPoint("CENTER", parent, "LEFT", (tip + tail) / 2, 0)
        text:SetText("<--")
        return
    end
    local function stroke(x, y)
        local line = parent:CreateLine(nil, "ARTWORK")
        line:SetColorTexture(1, .83, .51, 1)
        line:SetThickness(2)
        line:SetStartPoint("LEFT", parent, tip, 0)
        line:SetEndPoint("LEFT", parent, x, y)
    end
    stroke(tail, 0)
    stroke(tip + 7, 6)
    stroke(tip + 7, -6)
end

local NODE, GAP = 162, 37
local STRIDE = NODE + GAP
local TIP, TAIL = 2 * STRIDE - GAP + 5, 2 * STRIDE - 5

local function diagram(parent)
    local d = CreateFrame("Frame", nil, parent)
    d.glow, d.tiles = {}, {}
    local function node(index)
        local x = (3 - index) * STRIDE
        local tile = {outline = texture(d, rule), face = texture(d, {.065, .085, .105}, "BORDER")}
        local glow = texture(d, index == 1 and teal or brass, "ARTWORK")
        glow:SetAlpha(0)
        d.glow[index], d.tiles[index] = glow, tile
        return label(d, NODE - 12, "CENTER")
    end
    d.plugin, d.connect, d.core = node(1), node(2), node(3)
    d.core:SetText("Next!")
    d.connect:SetText("Next! Connect")
    d.target = label(d, NODE - 12, "CENTER", gold)
    d.bridge = label(d, NODE - 12, "CENTER", gold)
    d.required = label(d, NODE + STRIDE, "CENTER", gold)
    d.example = label(d, NODE, "CENTER", mint)
    d.required:SetPoint("BOTTOM", d, "TOPLEFT", (NODE + STRIDE) / 2, 7)
    d.example:SetPoint("BOTTOM", d, "TOPRIGHT", -NODE / 2, 7)
    d.plus = label(d, GAP, "CENTER", gold, "GameFontNormalLarge")
    d.plus:SetPoint("CENTER", d, "LEFT", NODE + GAP / 2, 0)
    d.plus:SetText("+")
    d.arrow = CreateFrame("Frame", nil, d)
    d.arrow:SetAllPoints(d)
    leftArrow(d.arrow, TIP, TAIL)
    d.pulse = texture(d, {1, .98, .83}, "OVERLAY")
    d.pulse:SetSize(9, 3)
    d.pulse:Hide()
    return d
end

local function stop(d)
    d:SetScript("OnUpdate", nil)
    d.pulse:Hide()
    for _, glow in ipairs(d.glow) do glow:SetAlpha(0) end
end

local function play(d)
    if not d.arrow:IsShown() then return end
    local get = C_CVar and C_CVar.GetCVarBool or GetCVarBool
    if type(get) == "function" and get("CameraReduceUnexpectedMovement") then return end
    local elapsed = 0
    d:SetScript("OnUpdate", function(self, dt)
        elapsed = elapsed + dt
        if elapsed >= 2 then stop(self); return end
        local phase = (elapsed - .72) / .55
        if phase >= 0 and phase <= 1 then
            self.pulse:SetPoint("CENTER", self, "LEFT", TAIL + (TIP - TAIL) * phase, 0)
            self.pulse:Show()
        else
            self.pulse:Hide()
        end
        local alpha = .58 * math.abs(math.sin(elapsed * math.pi))
        self.glow[1]:SetAlpha(elapsed < 1 and alpha or 0)
        self.glow[2]:SetAlpha(elapsed >= 1 and alpha or 0)
        self.glow[3]:SetAlpha(elapsed >= 1 and alpha or 0)
    end)
end

local function height(text)
    return math.ceil(text:GetStringHeight() or 0)
end

local function overview(w, setup)
    local y = 0
    for i, key in ipairs({"noticeHello", "noticeWhy", "noticeChange", "noticeTarget"}) do
        y = y + write(w.lines[i], L(key), 0, y) + 10
    end
    local d = w.diagram
    local example = setup.example or (setup.unknown and "RestedXP")
    d.required:SetText(L("noticeRequired"))
    d.example:SetText(example and L("noticeExample"):format(example) or L("noticeSetup"))
    d.plugin:SetText(example and "Next! for " .. example or L("noticeEmpty"))
    d.arrow:SetShown(not not example)
    d.target:SetText(L("noticeTargeting"))
    d.bridge:SetText(L("noticeBridge"))
    local h = math.max(54, height(d.plugin) + 16, height(d.core) + height(d.target) + 20,
        height(d.connect) + height(d.bridge) + 20)
    y = y + 9 + math.max(height(d.required), height(d.example)) + 7
    place(d, 0, y, TEXT, h)
    for i, tile in ipairs(d.tiles) do
        local x = (3 - i) * STRIDE
        place(tile.outline, x, 0, NODE, h)
        place(tile.face, x + 1, 1, NODE - 2, h - 2)
        place(d.glow[i], x + 1, 1, NODE - 2, h - 2)
    end
    local function pair(title, subtitle, x)
        local center = x + NODE / 2
        title:SetPoint("CENTER", d, "LEFT", center, (height(subtitle) + 4) / 2)
        subtitle:SetPoint("CENTER", d, "LEFT", center, -(height(title) + 4) / 2)
    end
    pair(d.core, d.target, 0)
    pair(d.connect, d.bridge, STRIDE)
    d.plugin:SetPoint("CENTER", d, "LEFT", 2 * STRIDE + NODE / 2, 0)
    return y + h
end

local function checklist(w, setup)
    local y, count = 0, 0
    local function row(name, detail)
        count = count + 1
        local r = w.rows[count]
        local width = detail and 268 or TEXT - 20
        r.name:SetWidth(width)
        local content = write(r.name, name, 10, y + 7)
        if detail then content = math.max(content, write(r.detail, detail, 288, y + 7)) end
        r.detail:SetShown(detail ~= nil)
        place(r.stripe, 0, y, TEXT, content + 14)
        r.stripe:Show()
        y = y + content + 14
    end
    local function entry(name, folder, note)
        local present = (activity(folder, setup.character) or 0) > 0
        row((present and "[x] " or "[ ] ") .. name, present and L("noticeInstalled") or note)
    end
    y = write(w.base, L("noticeBase"), 0, 0) + 7
    row("[x] Next!", L("noticeInstalled"))
    entry("Next! Connect", "NextConnect", L("noticeCompanion"))
    y = y + 14
    y = y + write(w.list, L("noticeList"), 0, y) + 7
    for _, item in ipairs(setup.matches) do
        entry("Next! for " .. item.name, item.folder, L("noticeDetected"):format(item.name))
    end
    if #setup.matches == 0 then row(L(setup.unknown and "noticeUnknown" or "noticeNone")) end
    w.builtIn:SetShown(#setup.builtIn > 0)
    if #setup.builtIn > 0 then
        y = y + 14
        y = y + write(w.builtIn, L("noticeBuiltIn"), 0, y) + 7
        for _, name in ipairs(setup.builtIn) do row(name) end
    end
    for i = count + 1, #w.rows do
        local r = w.rows[i]
        r.name:Hide()
        r.detail:Hide()
        r.stripe:Hide()
    end
    y = y + 16
    return y + write(w.install, L("noticeInstall"), 0, y)
end

local function layout(w, showDetails, offset)
    stop(w.diagram)
    w.details = showDetails
    w.TitleContainer.TitleText:SetText(L("noticeImportant"))
    w.more:SetText(L(showDetails and "tutorialBack" or "noticeMore"))
    w.ok:SetText(L(showDetails and "noticeClose" or "noticeOK"))
    w.more:SetWidth(showDetails and ACTION_WIDTH or 270)
    for _, region in ipairs(w.summaryOnly) do region:SetShown(not showDetails) end
    w.checklist:SetShown(showDetails)
    local top = 38
    top = top + write(w.heading, L(showDetails and "noticeMore" or "noticeTitle"), INSET, top) + 16
    local setup = detect()
    local body = (showDetails and checklist(w, setup) or overview(w, setup)) + 3
    -- Keep the reassurance and both actions on screen even with a long list.
    local footer = 60
    if not showDetails then
        w.today:SetText(L("noticeToday"))
        local band = height(w.today) + 16
        w.band:SetSize(TEXT, band)
        footer = 56 + band + 14
    end
    w.scroll:SetPoint("TOPLEFT", w, "TOPLEFT", INSET, -top)
    w.scroll:SetPoint("BOTTOMRIGHT", w, "BOTTOMRIGHT", -INSET, footer)
    if not w.minimalScroll then
        w.scrollbar:SetPoint("TOPRIGHT", w, "TOPRIGHT", -24, -top - 16)
        w.scrollbar:SetPoint("BOTTOMRIGHT", w, "BOTTOMRIGHT", -24, footer + 16)
    end
    local width, screenHeight = UIParent:GetWidth(), UIParent:GetHeight()
    local limit = 460
    if screenHeight and screenHeight > 0 then
        limit = math.max(160, math.min(limit, screenHeight - top - footer - 24))
    end
    local viewport = math.min(limit, body)
    local total = top + footer + viewport
    w:SetHeight(total)
    if width and screenHeight and width > 0 and screenHeight > 0 then
        w:SetScale(math.min(1, width / (WIDTH + 24), screenHeight / (total + 24)))
    end
    Notes.SetContentHeight(w, body, viewport)
    Notes.ScrollTo(w, offset or 0)
end

local function dismiss()
    if not window or not window:IsShown() or InCombatLockdown() then return end
    if QuestTargetsNewsDB.connectNoticeSeen ~= CAMPAIGN then
        QuestTargetsNewsDB.connectNoticeSeen = CAMPAIGN
        print("|cffffd100[Next!]|r " .. L("noticeHint"))
    end
    Notice.pending = nil
    stop(window.diagram)
    window:Hide()
    if returningTo then
        returningTo:Show()
        returningTo = nil
    end
end

local function editing()
    return NS.UI.bindingCapture or (type(GetCurrentKeyBoardFocus) == "function" and GetCurrentKeyBoardFocus())
        or (type(StaticPopup_IsAnyDialogShown) == "function" and StaticPopup_IsAnyDialogShown())
end

local function keyDown(self, key)
    if InCombatLockdown() then return end
    local close = (key == "ESCAPE" or key == "PAD2") and not editing()
    self:SetPropagateKeyboardInput(not close)
    if close then dismiss() end
end

-- Leave the border, hover effect and font changes to the native button.
local function footerButton(parent, point, inset, onClick)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(ACTION_WIDTH, 22)
    button:SetPoint(point, parent, point, inset, 19)
    button:SetScript("OnClick", onClick)
    return button
end

local function create()
    local w = CreateFrame("Frame", "QuestTargetsConnectNotice", UIParent, "DefaultPanelFlatTemplate")
    w:Hide()
    w:SetSize(WIDTH, 540)
    w:SetPoint("CENTER")
    w:SetFrameStrata("DIALOG")
    w:SetClampedToScreen(true)
    w:SetMovable(true)
    w:EnableMouse(true)
    NineSliceUtil.ApplyLayoutByName(w.NineSlice, "ButtonFrameTemplateNoPortrait")
    local title = w.TitleContainer
    title:EnableMouse(true)
    title:RegisterForDrag("LeftButton")
    title:SetScript("OnDragStart", function() w:StartMoving() end)
    title:SetScript("OnDragStop", function() w:StopMovingOrSizing() end)
    if w.Bg then w.Bg:Hide() end
    w.backdrop = texture(w, {.085, .10, .125})
    w.backdrop:SetPoint("TOPLEFT", 5, -24)
    w.backdrop:SetPoint("BOTTOMRIGHT", -5, 5)
    w.heading = label(w, TEXT, "CENTER", gold, "GameFontNormalLarge")
    w.band = texture(w, {.065, .18, .16}, "BORDER")
    w.band:SetPoint("BOTTOM", w, "BOTTOM", 0, 56)
    w.today = label(w, TEXT - 18, "CENTER", mint)
    w.today:SetPoint("CENTER", w.band, "CENTER", 0, 0)
    w.scroll = CreateFrame("ScrollFrame", nil, w)
    local body = CreateFrame("Frame", nil, w.scroll)
    w.content = body
    body:SetSize(TEXT, 1)
    w.scroll:SetScrollChild(body)
    Notes.CreateScrollbar(w, w.scroll, "QuestTargetsNoticeScrollBar", 64, 60)
    w.diagram = diagram(body)
    w.summaryOnly = {w.diagram, w.today, w.band}
    w.lines = {}
    for i = 1, 4 do
        w.lines[i] = label(body, TEXT)
        w.summaryOnly[#w.summaryOnly + 1] = w.lines[i]
    end
    local page = CreateFrame("Frame", nil, body)
    w.checklist = page
    page:SetAllPoints(body)
    w.base = label(page, TEXT, "LEFT", gold)
    w.list = label(page, TEXT, "LEFT", gold)
    w.builtIn = label(page, TEXT, "LEFT", gold)
    w.install = label(page, TEXT)
    w.rows = {}
    for i = 1, #plugins + 4 do
        local shade = i % 2 == 1 and {.115, .16, .19} or {.095, .13, .16}
        w.rows[i] = {stripe = texture(page, shade), name = label(page, 268), detail = label(page, TEXT - 298, "LEFT", mint)}
    end
    w.more = footerButton(w, "BOTTOMLEFT", INSET, function() layout(w, not w.details) end)
    w.ok = footerButton(w, "BOTTOMRIGHT", -INSET, dismiss)
    w.close = CreateFrame("Button", nil, w, "UIPanelCloseButtonNoScripts")
    w.close:SetSize(22, 22)
    w.close:SetPoint("TOPRIGHT", -5, -1)
    w.close:SetScript("OnClick", dismiss)
    w:SetScript("OnHide", function(self)
        self:StopMovingOrSizing()
        stop(self.diagram)
    end)
    w:EnableKeyboard(true)
    w:SetScript("OnKeyDown", keyDown)
    if w.EnableGamePadButton then
        w:EnableGamePadButton(true)
        w:SetScript("OnGamePadButtonDown", keyDown)
    end
    return w
end

local function show(resuming)
    if not window then window = create() end
    layout(window, resuming and window.details or false, resuming and window.scrollOffset)
    window:SetPropagateKeyboardInput(true)
    window:Show()
    Notice.pending = nil
end

function Notice.Open()
    if not Notice.enabled or InCombatLockdown() or Notice.loading or NS.Tutorial.IsActive() then return end
    if window and window:IsShown() then return end
    local notes = Notes.ShownWindow()
    if notes then
        returningTo = notes
        notes:Hide()
    end
    -- A manual request replaces a queued login notice but waits for the same dialogs.
    Notice.pending = "manual"
    Notice.TryPending()
end

function Notice.RefreshLanguage()
    if window and window:IsShown() then layout(window, window.details, window.scrollOffset) end
end

function Notice.Suspend()
    if not window or not window:IsShown() then return end
    stop(window.diagram)
    window:Hide()
    Notice.pending = "resume"
end

function Notice.TryPending()
    if not Notice.pending or Notice.loading or InCombatLockdown() or not NS.MasterMacro.DataReady(NS.app)
        or not UIParent:IsVisible() or NS.Tutorial.IsActive() or NS.Preferences.promptPending
        -- Forever shows its QuestieDB notice outside the native popup stack.
        or NS.app.databaseNoticePending or (NS.UI.databaseNotice and NS.UI.databaseNotice:IsShown())
        or editing() or Notes.ShownWindow() then return end
    local request = Notice.pending
    show(request == "resume")
    if request == "login" then play(window.diagram) end
end

function Notice.OnLogin(installed)
    -- Only this edition replaces the automatic notes. Keep the opt-in and seenVersion intact.
    Notice.enabled = installed and installed:match("^[^-]+") == VERSION
    if not Notice.enabled then return false end
    if QuestTargetsNewsDB.connectNoticeSeen ~= CAMPAIGN then
        C_Timer.After(1.5, function()
            if not NS.app.loggedIn or QuestTargetsNewsDB.connectNoticeSeen == CAMPAIGN
                or (window and window:IsShown()) or Notice.pending then return end
            Notice.pending = "login"
            Notice.TryPending()
        end)
    end
    return true
end
