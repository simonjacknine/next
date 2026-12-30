local addonName, NS = ...
local Notes = {}
NS.PatchNotes = Notes

local WIDTH, HEIGHT, CARD_WIDTH = 624, 498, 547
local SCROLL_TOP, SCROLL_BOTTOM = 112, 36
local VIEWPORT = HEIGHT - SCROLL_TOP - SCROLL_BOTTOM
local GREETING_TEXTURE = "Interface\\AddOns\\" .. addonName .. "\\Textures\\PatchNotesGreetings"
local frame, pending

local function autoOpenEnabled()
    return type(QuestTargetsNewsDB) == "table" and QuestTargetsNewsDB.showAutomatic == true
end

local function version()
    local get = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
    local value = get and get(addonName, "Version")
    return type(value) == "string" and value ~= "" and value or nil
end

local function label(parent, font, x, y)
    local text = parent:CreateFontString(nil, "ARTWORK", font)
    text:SetPoint("TOPLEFT", x, y)
    text:SetJustifyH("LEFT")
    return text
end

function Notes.ScrollTo(window, offset)
    local range = window.scrollRange or 0
    offset = math.max(0, math.min(range, offset))
    window.scrollOffset = offset
    window.scroll:SetVerticalScroll(offset)
    if window.minimalScroll then
        window.scrollbar:SetScrollPercentage(range > 0 and offset / range or 0, true)
    else
        window.scrollbar:SetValue(offset)
    end
end

function Notes.CreateScrollbar(window, scroll, name, top, bottom)
    local minimal = C_XMLUtil and C_XMLUtil.GetTemplateInfo
        and C_XMLUtil.GetTemplateInfo("MinimalScrollBar") ~= nil
    local bar
    if minimal then
        bar = CreateFrame("EventFrame", nil, window, "MinimalScrollBar")
        bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 6, 0)
        bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 6, 0)
        bar:RegisterCallback("OnScroll", function(_, position)
            local offset = position * (window.scrollRange or 0)
            window.scrollOffset = offset
            scroll:SetVerticalScroll(offset)
        end, window)
    else
        bar = CreateFrame("Slider", name, window, "UIPanelScrollBarTemplate")
        bar:SetPoint("TOPRIGHT", -24, -top - 16)
        bar:SetPoint("BOTTOMRIGHT", -24, bottom + 16)
        bar:SetScript("OnValueChanged", function(_, offset)
            window.scrollOffset = offset
            scroll:SetVerticalScroll(offset)
        end)
        bar:SetValueStep(1)
    end
    window.scrollbar, window.minimalScroll = bar, minimal
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        Notes.ScrollTo(window, (window.scrollOffset or 0) - delta * 44)
    end)
end

local function createGreeting(window, side, inward, left, right)
    local art = window:CreateTexture(nil, "ARTWORK")
    art:SetTexture(GREETING_TEXTURE)
    art:SetTexCoord(left, right, 0, 1)
    art:SetSize(144, 72)
    art:SetPoint(side, window, side, 22 * inward, -23)

    local caption = window:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    caption:SetPoint("CENTER", art, "TOP", 20 * inward, -25)
    caption:SetWidth(80)
    caption:SetJustifyH("CENTER")
    caption:SetTextColor(0.20, 0.09, 0.03)
    caption:SetShadowColor(0, 0, 0, 0)
    return caption
end

local function createWindow()
    local window = CreateFrame("Frame", "QuestTargetsPatchNotes", UIParent, "DefaultPanelFlatTemplate")
    window:SetSize(WIDTH, HEIGHT)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:EnableMouse(true)
    window:SetClampedToScreen(true)
    NineSliceUtil.ApplyLayoutByName(window.NineSlice, "ButtonFrameTemplateNoPortrait")
    window:Hide()

    -- Keep the notes out of UISpecialFrames so closing Options leaves them open.
    window:SetMovable(true)
    local title = window.TitleContainer
    title:EnableMouse(true)
    title:RegisterForDrag("LeftButton")
    title:SetScript("OnDragStart", function() window:StartMoving() end)
    local function stopMoving() window:StopMovingOrSizing() end
    title:SetScript("OnDragStop", stopMoving)
    title:SetScript("OnHide", stopMoving)

    window.dwarfGreeting = createGreeting(window, "TOPLEFT", 1, 0, 0.5)
    window.murlocGreeting = createGreeting(window, "TOPRIGHT", -1, 0.5, 1)
    window.subtitle = label(window, "GameFontHighlightSmall", 24, -96)

    local scroll = CreateFrame("ScrollFrame", nil, window)
    scroll:SetPoint("TOPLEFT", 24, -SCROLL_TOP)
    scroll:SetPoint("BOTTOMRIGHT", -45, SCROLL_BOTTOM)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(CARD_WIDTH, 1)
    scroll:SetScrollChild(content)
    window.scroll, window.content, window.cards = scroll, content, {}
    Notes.CreateScrollbar(window, scroll, "QuestTargetsPatchNotesScrollBar", SCROLL_TOP, SCROLL_BOTTOM)

    local close = CreateFrame("Button", nil, window, "UIPanelCloseButtonNoScripts")
    close:SetSize(20, 20)
    close:SetPoint("TOPRIGHT", -6, -1)
    close:SetScript("OnClick", function() window:Hide() end)
    window.close = close
    window.footer = label(window, "GameFontDisableSmall", 24, -HEIGHT + 23)
    local check = CreateFrame("CheckButton", nil, window, "UICheckButtonTemplate")
    check:SetSize(22, 22)
    check:SetPoint("BOTTOMRIGHT", -19, 7)
    check:SetScript("OnClick", function(self)
        QuestTargetsNewsDB.showAutomatic = not not self:GetChecked()
        if not QuestTargetsNewsDB.showAutomatic then pending = nil end
    end)
    check.caption = check:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    check.caption:SetPoint("RIGHT", check, "LEFT", -4, 0)
    window.autoOpenToggle = check
    if NS.ConnectNotice.enabled then
        local read = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
        read:SetSize(250, 26)
        read:SetPoint("TOP", 0, -49)
        read:SetScript("OnClick", NS.ConnectNotice.Open)
        window.noticeButton = read
    end
    return window
end

local function createCard(parent)
    local card = CreateFrame("Frame", nil, parent, "InsetFrameTemplate")
    card:SetWidth(CARD_WIDTH)
    card.heading = label(card, "GameFontNormalLarge", 16, -12)
    card.date = card:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    card.date:SetPoint("TOPRIGHT", -16, -16)
    card.sections = {}
    return card
end

function Notes.Highlight(text)
    return (text:gsub("%*%*(.-)%*%*", "|cffffd100%1|r"))
end

local function textHeight(text)
    return math.ceil(text:GetStringHeight() or 0)
end

local function updateCard(card, entry)
    card.heading:SetText(entry.version)
    card.date:SetText(entry.date)
    local y = 41
    for index, section in ipairs(entry.sections) do
        local row = card.sections[index]
        if not row then
            row = {
                heading = card:CreateFontString(nil, "ARTWORK", "GameFontNormalSmall"),
                notes = card:CreateFontString(nil, "ARTWORK", "GameFontHighlight"),
            }
            row.notes:SetJustifyH("LEFT")
            row.notes:SetWidth(CARD_WIDTH - 32)
            row.notes:SetSpacing(3)
            card.sections[index] = row
        end
        row.heading:SetPoint("TOPLEFT", 16, -y)
        row.heading:SetText(section.title)
        row.heading:Show()
        local notes = row.notes
        notes:SetPoint("TOPLEFT", 16, -y - 17)
        local bullets = "• " .. table.concat(section.items, "\n• ")
        if section.items.paragraph then bullets = bullets .. "\n\n" .. section.items.paragraph end
        -- The native patch notes font may not contain the Unicode right arrow.
        local text = bullets:gsub("→", ">")
        notes:SetText(Notes.Highlight(text))
        notes:Show()
        y = y + 17 + textHeight(notes) + 11
    end
    for index = #entry.sections + 1, #card.sections do
        card.sections[index].heading:Hide()
        card.sections[index].notes:Hide()
    end
    card:SetHeight(y + 3)
end

-- Reuse the measured release cards when the reader expands the question.
local function layout(window, expanded)
    local help = window.readerHelp
    help.icon:SetTexture(expanded and "Interface\\Buttons\\UI-MinusButton-Up" or "Interface\\Buttons\\UI-PlusButton-Up")
    help.answer:SetShown(expanded)
    local y = 0
    for slot = 1, window.cardCount do
        local card = window.cards[slot]
        card:SetPoint("TOPLEFT", 0, -y)
        y = y + (card:GetHeight() or 0) + 10
        if slot == 1 then
            help:SetPoint("TOPLEFT", 0, -y)
            help.top = y
            y = y + (help:GetHeight() or 0)
            if expanded then y = y + textHeight(help.answer) + 6 end
            help.bottom = y
            y = y + 10
        end
    end
    local height = math.max(1, y - 10)
    Notes.SetContentHeight(window, height, VIEWPORT)
end

function Notes.SetContentHeight(window, height, viewport)
    window.content:SetHeight(height)
    window.scrollRange = math.max(0, height - viewport)
    if window.minimalScroll then
        window.scrollbar:SetVisibleExtentPercentage(math.min(1, viewport / height))
        window.scrollbar:SetPanExtentPercentage(math.min(1, 44 / math.max(1, window.scrollRange)))
    else
        window.scrollbar:SetMinMaxValues(0, window.scrollRange)
    end
    window.scrollbar:SetShown(window.scrollRange > 0)
end

local function createReaderHelp(window)
    local button = CreateFrame("Button", nil, window.content)
    button:SetWidth(CARD_WIDTH)
    button:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetSize(18, 18)
    button.icon:SetPoint("LEFT", 14, 0)
    button.question = label(button, "GameFontNormal", 38, -7)
    button.question:SetWidth(CARD_WIDTH - 54)
    button.answer = window.content:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    button.answer:SetPoint("TOPLEFT", button, "BOTTOMLEFT", 38, -2)
    button.answer:SetWidth(CARD_WIDTH - 54)
    button.answer:SetJustifyH("LEFT")
    button.answer:SetSpacing(3)
    button:SetScript("OnClick", function(self)
        local expanded = not self.answer:IsShown()
        local offset = window.scrollOffset or 0
        layout(window, expanded)
        if expanded then
            offset = math.min(self.top, math.max(offset, self.bottom - VIEWPORT))
        end
        Notes.ScrollTo(window, offset)
    end)
    return button
end

local function render(window, installedVersion, expanded)
    local locale = NS.LANGUAGES[NS.Language()]
    local base = installedVersion and installedVersion:match("^%d+%.%d+%.%d+")
    if window.locale == locale and window.release == base then
        if window.readerHelp.answer:IsShown() ~= expanded then layout(window, expanded) end
        return
    end
    window.locale, window.release = locale, base
    local entries = NS.PatchNotesData[locale] or NS.PatchNotesData.enUS
    local first = 1
    for index, entry in ipairs(entries) do
        if entry.version == base then first = index; break end
    end
    for index = first, #entries do
        local slot = index - first + 1
        local card = window.cards[slot] or createCard(window.content)
        window.cards[slot] = card
        updateCard(card, entries[index])
        card:Show()
    end
    window.cardCount = #entries - first + 1
    for slot = window.cardCount + 1, #window.cards do window.cards[slot]:Hide() end
    window.readerHelp = window.readerHelp or createReaderHelp(window)
    local help = window.readerHelp
    help.question:SetText(NS.L("patchNotesReaderQuestion"))
    help:SetHeight(math.max(26, textHeight(help.question) + 14))
    help.answer:SetText(Notes.Highlight(NS.L("patchNotesReaderAnswer")))
    help:SetShown(window.cardCount > 0)
    layout(window, expanded and window.cardCount > 0)
end

local function refreshText(installedVersion, expanded)
    frame.TitleContainer.TitleText:SetText(NS.L("title") .. " – " .. NS.L("patchNotes"))
    frame.subtitle:SetText(installedVersion and NS.L("patchNotesVersion"):format(installedVersion) or "")
    frame.dwarfGreeting:SetText(NS.L("patchNotesDwarfGreeting"))
    frame.murlocGreeting:SetText(NS.L("patchNotesMurlocGreeting"))
    frame.footer:SetText(NS.L("patchNotesFooter"))
    if frame.noticeButton then frame.noticeButton:SetText(NS.L("noticeRead")) end
    frame.autoOpenToggle.caption:SetText(NS.L("patchNotesShowAutomatic"))
    render(frame, installedVersion, expanded)
end

function Notes.RefreshLanguage()
    NS.RegisterGazette()
    NS.ConnectNotice.RefreshLanguage()
    if not frame or not frame:IsShown() then return end
    refreshText(version(), frame.readerHelp.answer:IsShown())
    Notes.ScrollTo(frame, frame.scrollOffset or 0)
end

function Notes.ShownWindow()
    return frame and frame:IsShown() and frame
end

function Notes.Open()
    NS.ConnectNotice.Suspend()
    if type(QuestTargetsNewsDB) ~= "table" then QuestTargetsNewsDB = {} end
    if not frame then frame = createWindow() end
    local installedVersion = version()
    local width, height = UIParent:GetWidth(), UIParent:GetHeight()
    if width and height and width > 0 and height > 0 then
        frame:SetScale(math.min(1, width / (WIDTH + 24), height / (HEIGHT + 24)))
    end
    refreshText(installedVersion, false)
    frame.autoOpenToggle:SetChecked(autoOpenEnabled())
    Notes.ScrollTo(frame, 0)
    frame:Show()
    if installedVersion then QuestTargetsNewsDB.seenVersion = installedVersion end
    pending = nil
end

function Notes.TryPending()
    if not autoOpenEnabled() then pending = nil; return end
    if not pending or InCombatLockdown() then return end
    if type(QuestTargetsNewsDB) ~= "table" or QuestTargetsNewsDB.seenVersion ~= pending then
        Notes.Open()
    else
        pending = nil
    end
end

function Notes.OnLogin()
    local installedVersion = version()
    if NS.ConnectNotice.OnLogin(installedVersion) or not autoOpenEnabled() then return end
    if not installedVersion or (type(QuestTargetsNewsDB) == "table"
        and QuestTargetsNewsDB.seenVersion == installedVersion) then return end
    C_Timer.After(2, function()
        pending = installedVersion
        Notes.TryPending()
    end)
end
