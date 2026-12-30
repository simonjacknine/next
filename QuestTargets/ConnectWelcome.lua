-- Only the modular package loads this file. ConnectRequired owns recovery
-- when the companion is missing, disabled or incompatible.
local _, NS = ...
if NS.engineBlocked then return end

local L, Notes = NS.L, NS.PatchNotes
local Welcome = {}
NS.ConnectWelcome = Welcome
local WIDTH, INSET = 650, 30
local TEXT = WIDTH - 2 * INSET
local PAGE_SIZE = 6
local window, version, pending, loading

-- The words carry the status even if two colors look alike to the player.
local statuses = {
    missing     = {"welcomeMissing", 1, .52, .43},
    active      = {"welcomeActive", .55, .91, .72},
    disabled    = {"welcomeDisabled", 1, .80, .43},
    installed   = {"welcomeInstalled", .69, .84, 1},
    builtin     = {"welcomeBuiltin", .60, .91, .82},
    unavailable = {"welcomeUnavailable", .78, .81, .86},
    unknown     = {"welcomeUnknown", .78, .81, .86},
}

-- Validate the snapshot before placing addon names in WoW font strings.
-- An older Connect without the inventory API cannot certify an empty list.
local function inventory()
    local peer = NS.connectReaders or NextConnectAPI
    local get = peer and peer.GetIntegrationInventory
    if type(get) ~= "function" then return end
    local ok, items = pcall(get)
    local readable = NS.Core.Readable
    if not ok or not readable(items) or type(items) ~= "table" or getmetatable(items) then return end
    local count = 0
    for i, item in next, items do
        if not readable(i) or type(i) ~= "number" or i < 1 or i > 20 or i % 1 ~= 0
            or not readable(item) or type(item) ~= "table" or getmetatable(item)
            or not readable(item.title) or type(item.title) ~= "string" or #item.title == 0
            or #item.title > 80 or item.title:find("[%c|]")
            or not readable(item.status) or not statuses[item.status] then return end
        count = count + 1
    end
    if count == #items then return items end
end

local function label(w, font, width, align)
    local text = w:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    text:SetWidth(width or TEXT)
    text:SetJustifyH(align or "LEFT")
    text:SetSpacing(3)
    return text
end

local function cells(w, font)
    local stripe = w:CreateTexture(nil, "BORDER")
    return {stripe=stripe, host=label(w, font, 175), plugin=label(w, font, 246),
        status=label(w, font, TEXT - 469, "RIGHT")}
end

local function cellsShown(row, visible)
    row.stripe:SetShown(visible)
    row.host:SetShown(visible)
    row.plugin:SetShown(visible)
    row.status:SetShown(visible)
end

local function drawRow(w, row, y, first, second, third)
    local function cell(text, value, x)
        text:SetText(value)
        text:SetPoint("TOPLEFT", w, "TOPLEFT", INSET + x, -y - 6)
        return math.ceil(text:GetStringHeight() or 0)
    end
    local height = math.max(cell(row.host, first, 10), cell(row.plugin, second, 199),
        cell(row.status, third, 459)) + 12
    row.stripe:SetPoint("TOPLEFT", w, "TOPLEFT", INSET, -y)
    row.stripe:SetSize(TEXT, height)
    return height
end

local function drawInventory(w, y)
    local total = w.items and #w.items or 0
    local pages = math.ceil(total / PAGE_SIZE)
    w.page = math.max(1, math.min(w.page, pages))
    local paging = pages > 1
    w:EnableMouseWheel(paging)
    w.prevPage:SetShown(paging)
    w.nextPage:SetShown(paging)
    w.pageNumber:SetShown(paging)
    if paging then
        w.pageNumber:SetText(w.page .. " / " .. pages)
        w.prevPage:SetEnabled(w.page > 1)
        w.nextPage:SetEnabled(w.page < pages)
    end
    cellsShown(w.columns, total > 0)
    local rowHeight = 0
    if total > 0 then
        rowHeight = drawRow(w, w.columns, y, L("welcomeHost"), L("welcomePlugin"), L("welcomeStatus"))
        y = y + rowHeight
    end
    for i, row in ipairs(w.rows) do
        local item = w.items and w.items[(w.page - 1) * PAGE_SIZE + i]
        cellsShown(row, item ~= nil)
        if item then
            local spec = statuses[item.status]
            local name = item.status == "builtin" and "—" or "NEXT! for " .. item.title
            row.status:SetTextColor(spec[2], spec[3], spec[4])
            y = y + drawRow(w, row, y, item.title, name, L(spec[1]))
        elseif paging then
            -- Keep the navigation buttons and footer still on the last page.
            y = y + rowHeight
        end
    end
    return y + (total > 0 and 14 or 0)
end

local function layoutHome(w)
    local y = 40
    local function line(text, value, gap, inset)
        text:SetText(value)
        text:SetPoint("TOPLEFT", w, "TOPLEFT", INSET + (inset or 0), -y)
        local height = math.ceil(text:GetStringHeight() or 0)
        y = y + height + gap
        return height
    end
    line(w.heading, L("welcomeTitle"), 16)
    line(w.intro, L("welcomeThanks"), 16)
    w.band:SetPoint("TOPLEFT", w, "TOPLEFT", INSET, -y)
    y = y + 10
    local h = line(w.ready, L("welcomeReady"), 27, 12)
    w.band:SetSize(TEXT, h + 20)
    local paging = w.items and #w.items > PAGE_SIZE
    w.section:SetWidth(paging and TEXT - 140 or TEXT)
    line(w.section, L("welcomeOptional"), paging and 13 or 7)
    line(w.explain, L(not w.items and "welcomeNoData" or #w.items == 0 and "welcomeEmpty" or "welcomeChange"), 12)
    y = drawInventory(w, y)
    line(w.manage, L("welcomeManage"), 12)
    line(w.hint, L("welcomeReopen"), 0)
    w.more:SetText(L("welcomeMissed"))
    return y
end

local function layout(w)
    w.home:SetShown(not w.reading)
    if w.archive then w.archive:SetShown(w.reading) end
    local bottom
    if w.reading then
        w:EnableMouseWheel(false)
        w.TitleContainer.TitleText:SetText(L("welcomeArchive"))
        w.ok:SetText(L("tutorialBack"))
        bottom = 40 + w.archive:Layout(w.items)
    else
        w.TitleContainer.TitleText:SetText("Next!")
        w.ok:SetText(L("welcomeOK"))
        bottom = layoutHome(w)
    end
    local height = bottom + 56
    w:SetHeight(height)
    local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
    if sw and sh and sw > 0 and sh > 0 then
        w:SetScale(math.min(1, sw / (WIDTH + 24), sh / (height + 24)))
    end
end

local function dismiss()
    if not window or not window:IsShown() or InCombatLockdown() then return end
    if window.reading then
        window.archive:Stop()
        window.reading = false
        layout(window)
        return
    end
    -- A temporary hide (combat, world transfer, logout) never acknowledges
    -- the message. Keep the 1.9 announcement and patch-note flags independent.
    if not QuestTargetsNewsDB.connectWelcomeSeen then QuestTargetsNewsDB.connectWelcomeSeen = version end
    pending = nil
    window:Hide()
end

local function busy()
    return NS.UI.bindingCapture or (type(GetCurrentKeyBoardFocus) == "function" and GetCurrentKeyBoardFocus())
        or (type(StaticPopup_IsAnyDialogShown) == "function" and StaticPopup_IsAnyDialogShown())
end

local function keyDown(self, key)
    if InCombatLockdown() then return end
    local close = (key == "ESCAPE" or key == "PAD2") and not busy()
    self:SetPropagateKeyboardInput(not close)
    if close then dismiss() end
end

local function create()
    local w = CreateFrame("Frame", "QuestTargetsConnectWelcome", UIParent, "DefaultPanelFlatTemplate")
    w:Hide()
    w:SetWidth(WIDTH)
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
    local function stop() w:StopMovingOrSizing() end
    title:SetScript("OnDragStop", stop)
    title:SetScript("OnHide", stop)
    if w.Bg then w.Bg:Hide() end
    local bg = w:CreateTexture(nil, "BACKGROUND")
    bg:SetColorTexture(.085, .10, .125, 1)
    bg:SetPoint("TOPLEFT", 5, -24)
    bg:SetPoint("BOTTOMRIGHT", -5, 5)
    -- Group all home controls so neither the pager nor the list can
    -- intercept input when the archived announcement is visible.
    local home = CreateFrame("Frame", nil, w)
    home:SetAllPoints(w)
    w.home, w.reading = home, false
    w.heading = label(home, "GameFontNormalLarge", TEXT, "CENTER")
    w.heading:SetTextColor(1, .83, .51)
    w.intro = label(home)
    w.band = home:CreateTexture(nil, "BORDER")
    w.band:SetColorTexture(.065, .18, .16, 1)
    w.ready = label(home, nil, TEXT - 24, "CENTER")
    w.ready:SetTextColor(.60, .91, .82)
    w.section = label(home, "GameFontNormal")
    w.explain = label(home)
    w.columns = cells(home, "GameFontNormal")
    w.columns.stripe:SetColorTexture(.16, .19, .23, 1)
    w.page, w.rows = 1, {}
    for i = 1, PAGE_SIZE do
        local row = cells(home)
        local tone = i % 2 == 1 and .085 or .115
        row.stripe:SetColorTexture(tone, tone + .03, tone + .055, 1)
        w.rows[i] = row
    end
    local function turn(delta)
        if w.reading or InCombatLockdown() or not w.items then return end
        local page = w.page + delta
        if page < 1 or page > math.ceil(#w.items / PAGE_SIZE) then return end
        w.page = page
        layout(w)
    end
    local function pager(x, text, step)
        local button = CreateFrame("Button", nil, home, "UIPanelButtonTemplate")
        button:SetSize(30, 22)
        button:SetPoint("TOPRIGHT", w.section, "TOPRIGHT", x, 5)
        button:SetText(text)
        button:SetScript("OnClick", function() turn(step) end)
        return button
    end
    w.prevPage, w.nextPage = pager(50, "<", -1), pager(140, ">", 1)
    w.pageNumber = label(home, nil, 60, "CENTER")
    w.pageNumber:SetPoint("LEFT", w.prevPage, "RIGHT", 0, 0)
    w:SetScript("OnMouseWheel", function(_, delta)
        if delta ~= 0 then turn(delta > 0 and -1 or 1) end
    end)
    w.manage = label(home)
    w.hint = label(home, nil, TEXT, "CENTER")
    w.hint:SetTextColor(.72, .78, .85)
    w.more = CreateFrame("Button", nil, home, "UIPanelButtonTemplate")
    w.more:SetSize(320, 22)
    w.more:SetPoint("BOTTOMLEFT", w, "BOTTOMLEFT", INSET, 18)
    w.more:SetScript("OnClick", function()
        if w.reading or InCombatLockdown() then return end
        if not w.archive then w.archive = NS.CreateConnectAnnouncement(w) end
        w.reading = true
        layout(w)
        w.archive:Play()
    end)
    w.ok = CreateFrame("Button", nil, w, "UIPanelButtonTemplate")
    w.ok:SetSize(140, 22)
    w.ok:SetPoint("BOTTOMRIGHT", w, "BOTTOMRIGHT", -INSET, 18)
    w.ok:SetScript("OnClick", dismiss)
    w.close = CreateFrame("Button", nil, w, "UIPanelCloseButtonNoScripts")
    w.close:SetSize(22, 22)
    w.close:SetPoint("TOPRIGHT", -5, -1)
    w.close:SetScript("OnClick", dismiss)
    w:EnableKeyboard(true)
    w:SetScript("OnKeyDown", keyDown)
    if w.EnableGamePadButton then
        w:EnableGamePadButton(true)
        w:SetScript("OnGamePadButtonDown", keyDown)
    end
    return w
end

function Welcome.RefreshLanguage()
    if window and window:IsShown() and not InCombatLockdown() then layout(window) end
end

function Welcome.Suspend()
    if window and window:IsShown() then
        if window.reading then window.archive:Stop() end
        window:Hide()
        pending = true
    end
end

function Welcome.SetLoading(active)
    loading = active
    if active then Welcome.Suspend() end
end

function Welcome.TryPending()
    if not pending or loading or InCombatLockdown() or not NS.MasterMacro.DataReady(NS.app)
        or not UIParent:IsVisible() or NS.Tutorial.IsActive() or NS.Preferences.promptPending
        or NS.UI.DatabaseNoticeActive()
        or Notes.IsShown() or busy() then return end
    if not window then window = create() end
    window.items = inventory()
    layout(window)
    window:SetPropagateKeyboardInput(true)
    window:Show()
    pending = nil
end

function Welcome.Open()
    if window and window:IsShown() then return end
    if window then window.page = 1 end
    pending = true
    Welcome.TryPending()
end

function Welcome.OnLogin(installed)
    version = installed or "2.0.0"
    local seen = QuestTargetsNewsDB.connectWelcomeSeen
    -- Replace automatic notes only for the welcome build. Later updates
    -- follow the player's normal preference, including on other characters.
    if seen then return seen == version end
    C_Timer.After(1.5, function()
        if NS.app.loggedIn and not QuestTargetsNewsDB.connectWelcomeSeen then Welcome.Open() end
    end)
    return true
end
