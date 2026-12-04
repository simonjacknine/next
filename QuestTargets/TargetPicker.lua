local _, NS = ...
local Core, L = NS.Core, NS.L
local Picker = {}
NS.TargetPicker = Picker

local WIDTH, ROWS, ROW_HEIGHT = 268, 8, 23
local TAB_WIDTH = (WIDTH - 28) / 2
local function lower(text)
    return (strlower or string.lower)(text or "")
end

local function label(parent, font)
    local text = parent:CreateFontString(nil, "OVERLAY", font)
    text:SetJustifyH("LEFT")
    return text
end

local function button(parent, width, caption, click)
    local control = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    control:SetSize(width, 21)
    control:SetText(caption)
    control:SetScript("OnClick", function()
        if not InCombatLockdown() then click() end
    end)
    return control
end

local function expanded(panel, quest)
    local value = panel.expanded[quest.questID]
    if value == nil then return not lower(quest.title):find(panel.query, 1, true) end
    return value
end

local function preparedMacro(app, row)
    local settings = Core.TargetFeedbackSettings(app.db, row.feedback)
    settings.explicitTarget = true
    -- The model already ordered this snapshot. Keep its displayed mob list
    -- stable if another button samples a new position while the menu is open.
    if row.entry and row.entry.nameList then row.entry.fixedOrder = true end
    return (Core.EntryMacro(row.entry, settings))
end

local function filterRows(panel, app)
    local rows = {}
    local query = panel.query
    local function match(value) return lower(value):find(query, 1, true) ~= nil end
    local function mob(name, personal)
        rows[#rows + 1] = {name=name, refs={}, personal=personal}
    end
    if panel.personal then
        for _, name in ipairs(app.db.myTargets) do
            if match(name) then mob(name, true) end
        end
    else
        for _, quest in ipairs(panel.quests) do
            local titleMatches = match(quest.title)
            local matches = {}
            for _, name in ipairs(quest.nameList) do
                if titleMatches or match(name) then matches[#matches + 1] = name end
            end
            if #matches > 0 then
                rows[#rows + 1] = quest
                if expanded(panel, quest) then
                    for _, name in ipairs(matches) do mob(name, false) end
                end
            end
        end
    end
    return rows
end

local function render(panel, app)
    if InCombatLockdown() then return end
    local entries = filterRows(panel, app)
    local pages = math.max(1, math.ceil(#entries / ROWS))
    panel.page = math.max(1, math.min(pages, panel.page))
    local offset = (panel.page - 1) * ROWS
    local saved = {}
    local listTop = 56 + (panel.options and 27 or 0) + ((panel.options or panel.personal) and 26 or 0)
    for _, name in ipairs(app.db.myTargets) do saved[lower(name)] = true end
    for i, row in ipairs(panel.rows) do
        if panel.rowTop ~= listTop then
            local y = -listTop - (i - 1) * ROW_HEIGHT
            row:SetPoint("TOPLEFT", 33, y)
            row.arrow:SetPoint("TOPLEFT", 10, y - 1)
            row.save:SetPoint("TOPRIGHT", -10, y - 1)
        end
        local entry = entries[offset + i]
        if row.entry ~= entry then
            row.fallbackIndex, row.fallbackFinisherIndex, row.proximityKey = nil, nil, nil
        end
        row.entry = entry
        row.feedback = entry and entry.personal and "myTargets" or "questList"
        row:SetAttribute("macrotext1", preparedMacro(app, row))
        row:SetShown(entry ~= nil)
        row.arrow:SetShown(entry ~= nil and entry.questID ~= nil)
        row.save:SetShown(entry ~= nil and entry.personal == false and not saved[lower(entry.name)])
        if entry then
            row.caption:SetText(entry.title or entry.name)
            row.caption:SetPoint("LEFT", entry.personal == false and 13 or 2, 0)
            if entry.questID then
                for _, texture in ipairs({row.arrow:GetNormalTexture(), row.arrow:GetPushedTexture()}) do
                    if expanded(panel, entry) then texture:SetTexCoord(0, 1, 0, 1)
                    else texture:SetTexCoord(1, 0, 0, 0, 1, 1, 0, 1) end
                end
                row.caption:SetTextColor(1, 0.82, 0)
            else
                row.caption:SetTextColor(1, 1, 1)
            end
        end
    end
    panel.rowTop = listTop
    panel.title:SetText(L("pickerTitle"))
    panel.questsTab:SetText(L("pickerQuests"))
    panel.personalTab:SetText(L("myTargetsTitle"))
    panel.questsTab:SetEnabled(panel.personal)
    panel.personalTab:SetEnabled(not panel.personal)
    panel.hint:SetText(L("pickerSearch"))
    panel.search:SetShown(panel.options)
    panel.hint:SetShown(panel.query == "" and not panel.search:HasFocus())
    panel.area:SetChecked(panel.otherAreas)
    panel.area.caption:SetText(L("pickerOtherAreas"))
    panel.area:SetShown(panel.options and not panel.personal)
    panel.byName:SetText(L("myTargetsAddByName"))
    panel.byName:SetShown(panel.personal)
    panel.byName:SetPoint("TOPLEFT", 12, panel.options and -83 or -55)
    panel.current:SetText(L("myTargetsAddCurrent"))
    panel.current:SetShown(panel.personal)
    panel.empty:SetText(L("pickerEmpty"))
    panel.empty:SetPoint("TOPLEFT", 15, -listTop - 5)
    panel.empty:SetShown(#entries == 0)
    panel.combatHint:SetText(L("pickerCombat"))
    panel.pageText:SetText(("%d / %d"):format(panel.page, pages))
    panel.pageText:SetShown(pages > 1)
    panel.prev:SetShown(pages > 1)
    panel.next:SetShown(pages > 1)
    panel.prev:SetEnabled(panel.page > 1)
    panel.next:SetEnabled(panel.page < pages)
    local count = math.max(1, math.min(ROWS, #entries - offset))
    panel:SetHeight(listTop + count * ROW_HEIGHT + (pages > 1 and 34 or 10))
end

local function reset(panel, app)
    panel.otherAreas, panel.options, panel.page = false, false, 1
    panel.query, panel.expanded = "", {}
    panel.search:ClearFocus()
    panel.search:SetText("")
    panel.quests = NS.PickerModel.Quests(app, false)
    panel.personal = #app.db.myTargets > 0 and (panel.preferPersonal == true or #panel.quests == 0)
    panel.source, panel.revision = app.allEntries, NS.Proximity.revision
    panel.language = NS.Language()
    render(panel, app)
end

local function changePage(panel, app, delta)
    if InCombatLockdown() then return end
    panel.page = panel.page + delta
    render(panel, app)
end

local function addRow(panel, app)
    local row = CreateFrame("Button", nil, panel, "SecureActionButtonTemplate")
    row:SetSize(WIDTH - 47, ROW_HEIGHT)
    row:RegisterForClicks("LeftButtonUp")
    row:SetAttribute("useOnKeyDown", false)
    row:SetAttribute("type1", "macro")
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.caption = label(row, "GameFontHighlight")
    row.caption:SetPoint("LEFT", 3, 0)
    row.caption:SetPoint("RIGHT", -23, 0)
    row.caption:SetHeight(ROW_HEIGHT)
    if row.caption.SetWordWrap then row.caption:SetWordWrap(false) end
    row:SetScript("PreClick", function(self, mouse, down)
        if mouse ~= "LeftButton" or down or not self.entry then return end
        if InCombatLockdown() then
            Core.PrepareDeadTargetSound(self:GetAttribute("macrotext1"), app.db)
        else
            Core.PrepareQuestRowClick(self, app, self.feedback, true)
        end
    end)
    row:SetScript("PostClick", function(self, mouse, down)
        if mouse ~= "LeftButton" or down or InCombatLockdown() then return end
        Core.RecordClickResult()
        -- The panel may next open in combat, before another query is possible.
        self:SetAttribute("macrotext1", preparedMacro(app, self))
        if not SecureHandlerWrapScript then panel:Hide() end
    end)
    if SecureHandlerWrapScript then
        SecureHandlerWrapScript(row, "PostClick", panel,
            [[if button == "LeftButton" and not down then return nil, true end]], [[control:Hide()]])
    end
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", function(_, delta) changePage(panel, app, -delta) end)
    row:SetScript("OnEnter", function(self)
        if not app.db.showTooltips or not self.entry then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.entry.title or self.entry.name)
        for _, name in ipairs(self.entry.nameList or {}) do GameTooltip:AddLine(name, 1, 1, 1) end
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    row.arrow = CreateFrame("Button", nil, panel.controls)
    row.arrow:SetSize(22, 22)
    row.arrow:SetNormalTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
    row.arrow:SetPushedTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Down")
    row.arrow:SetScript("OnClick", function()
        if InCombatLockdown() then return end
        panel.expanded[row.entry.questID] = not expanded(panel, row.entry)
        render(panel, app)
    end)
    row.save = button(panel.controls, 21, "+", function() NS.MyTargets.Add(app, row.entry.name) end)
    row.save:SetScript("OnEnter", function(self)
        if not app.db.showTooltips then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L("pickerSaveTarget"))
        GameTooltip:Show()
    end)
    row.save:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return row
end

local function create(app)
    local panel = CreateFrame("Frame", "QuestTargetsTargetPicker", UIParent, "SecureHandlerStateTemplate")
    Picker.frame = panel
    panel:Hide()
    panel:SetWidth(WIDTH)
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:EnableMouse(true)
    local background = CreateFrame("Frame", nil, panel, "BackdropTemplate")
    background:SetAllPoints(panel)
    background:SetBackdrop({bgFile="Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", edgeSize=14,
        insets={left=3,right=3,top=3,bottom=3}})
    background:SetBackdropColor(0.04, 0.04, 0.06, 0.97)
    background:SetBackdropBorderColor(0.66, 0.55, 0.35, 1)
    panel.title = label(background, "GameFontNormal")
    panel.title:SetPoint("TOPLEFT", 12, -10)
    local controls = CreateFrame("Frame", nil, panel)
    panel.controls = controls
    controls:SetAllPoints(panel)
    controls:SetFrameLevel(panel:GetFrameLevel() + 3)
    local function tab(personal)
        panel.preferPersonal = personal
        panel.personal, panel.page = personal, 1
        panel.query, panel.expanded = "", {}
        panel.search:SetText("")
        render(panel, app)
    end
    panel.questsTab = button(controls, TAB_WIDTH, "", function() tab(false) end)
    panel.questsTab:SetPoint("TOPLEFT", 12, -29)
    panel.personalTab = button(controls, TAB_WIDTH, "", function() tab(true) end)
    panel.personalTab:SetPoint("LEFT", panel.questsTab, "RIGHT", 4, 0)
    panel.search = CreateFrame("EditBox", nil, controls, "InputBoxTemplate")
    panel.search:SetSize(WIDTH - 36, 21)
    panel.search:SetPoint("TOPLEFT", 18, -56)
    panel.search:SetAutoFocus(false)
    panel.search:SetMaxLetters(120)
    panel.hint = label(panel.search, "GameFontDisableSmall")
    panel.hint:SetPoint("LEFT", 2, 0)
    panel.search:SetScript("OnEditFocusGained", function() panel.hint:Hide() end)
    panel.search:SetScript("OnEditFocusLost", function() panel.hint:SetShown(panel.query == "") end)
    panel.search:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
        if not InCombatLockdown() then panel:Hide() end
    end)
    panel.search:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    panel.search:SetScript("OnTextChanged", function(self)
        local query = lower(self:GetText()):match("^%s*(.-)%s*$")
        if query == panel.query or InCombatLockdown() then return end
        panel.query, panel.page, panel.expanded = query, 1, {}
        render(panel, app)
    end)
    local options = CreateFrame("Button", nil, controls)
    panel.optionsButton = options
    options:SetSize(21, 21)
    options:SetPoint("TOPRIGHT", -33, -5)
    options:SetNormalTexture("Interface\\Common\\UI-Searchbox-Icon")
    options:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    options:SetScript("OnClick", function()
        if InCombatLockdown() then return end
        panel.options = not panel.options
        if not panel.options then
            panel.search:ClearFocus()
            panel.query = ""
            panel.search:SetText("")
        end
        render(panel, app)
    end)
    options:SetScript("OnEnter", function(self)
        if not app.db.showTooltips then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L("pickerSearch"))
        GameTooltip:AddLine(L("pickerOtherAreas"), 1, 1, 1)
        GameTooltip:Show()
    end)
    options:SetScript("OnLeave", function() GameTooltip:Hide() end)
    panel.area = CreateFrame("CheckButton", nil, controls, "UICheckButtonTemplate")
    panel.area:SetSize(22, 22)
    panel.area:SetPoint("TOPLEFT", 10, -83)
    panel.area.caption = label(panel.area, "GameFontHighlightSmall")
    panel.area.caption:SetPoint("LEFT", panel.area, "RIGHT", 3, 0)
    panel.area:SetScript("OnClick", function()
        if InCombatLockdown() then return end
        panel.otherAreas, panel.page = not panel.otherAreas, 1
        panel.quests = NS.PickerModel.Quests(app, panel.otherAreas)
        render(panel, app)
    end)
    panel.byName = button(controls, TAB_WIDTH, "", function() NS.MyTargets.Prompt(app) end)
    panel.current = button(controls, TAB_WIDTH, "", QuestTargets_AddCurrentTarget)
    panel.current:SetPoint("LEFT", panel.byName, "RIGHT", 4, 0)
    panel.prev = button(controls, 32, "<", function() changePage(panel, app, -1) end)
    panel.prev:SetPoint("BOTTOM", -50, 8)
    panel.next = button(controls, 32, ">", function() changePage(panel, app, 1) end)
    panel.next:SetPoint("BOTTOM", 50, 8)
    panel.pageText = label(controls, "GameFontHighlightSmall")
    panel.pageText:SetPoint("BOTTOM", 0, 13)
    panel.empty = label(background, "GameFontDisable")
    panel.combatHint = label(background, "GameFontHighlightSmall")
    panel.combatHint:SetPoint("TOPLEFT", 13, -27)
    panel.combatHint:SetWidth(WIDTH - 26)
    panel.combatHint:Hide()
    local close = CreateFrame("Button", "QuestTargetsClosePicker", panel, "SecureActionButtonTemplate")
    close:SetSize(22, 22)
    close:SetPoint("TOPRIGHT", -7, -4)
    close:SetFrameLevel(controls:GetFrameLevel() + 1)
    close:RegisterForClicks("LeftButtonUp")
    close:SetAttribute("useOnKeyDown", false)
    close:SetNormalTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
    close:SetPushedTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Down")
    close:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight", "ADD")
    if SecureHandlerWrapScript then
        SecureHandlerWrapScript(close, "OnClick", panel, [[if not down then control:Hide() end]])
        SecureHandlerWrapScript(panel, "OnShow", panel,
            [[self:SetBindingClick(true, "ESCAPE", "QuestTargetsClosePicker", "LeftButton")]])
        SecureHandlerWrapScript(panel, "OnHide", panel, [[self:ClearBindings()]])
    else
        close:SetScript("PostClick", function() if not InCombatLockdown() then panel:Hide() end end)
    end
    panel.rows = {}
    for index = 1, ROWS do panel.rows[index] = addRow(panel, app) end
    panel:HookScript("OnHide", function()
        -- Restore the default page while protected buttons can still be changed.
        panel.source = nil
        if not InCombatLockdown() then reset(panel, app) end
    end)
    panel:RegisterEvent("PLAYER_REGEN_DISABLED")
    panel:RegisterEvent("PLAYER_REGEN_ENABLED")
    panel:SetScript("OnEvent", function(_, event)
        local locked = event == "PLAYER_REGEN_DISABLED"
        if locked then panel.search:ClearFocus() end
        controls:SetShown(not locked)
        panel.combatHint:SetShown(locked)
        if not locked and not panel:IsShown() then reset(panel, app) end
    end)
    local opener = CreateFrame("Button", "QuestTargetsOpenPicker", UIParent, "SecureActionButtonTemplate")
    opener:SetAllPoints(UIParent)
    opener:EnableMouse(false)
    opener:RegisterForClicks("LeftButtonUp")
    opener:SetAttribute("useOnKeyDown", false)
    if SecureHandlerSetFrameRef then SecureHandlerSetFrameRef(panel, "screen", opener) end
    Picker.BindLauncher(app, opener)
    return panel
end

function Picker.Prepare(app)
    if InCombatLockdown() or not app.db or not NS.PickerModel then return end
    local panel = Picker.frame or create(app)
    if not panel:IsShown() and (not panel.quests or panel.source ~= app.allEntries
        or panel.revision ~= NS.Proximity.revision or panel.language ~= NS.Language()) then reset(panel, app) end
end

function Picker.PersonalChanged(app)
    local panel = Picker.frame
    if InCombatLockdown() or not panel then return end
    if panel:IsShown() then render(panel, app) else reset(panel, app) end
end

function Picker.Toggle(app, anchor)
    if InCombatLockdown() or not app.db then return end
    local panel = Picker.frame or create(app)
    if panel:IsShown() then panel:Hide(); return end
    NS.Proximity.Sample()
    reset(panel, app)
    panel:ClearAllPoints()
    local scale = UIParent:GetEffectiveScale()
    if anchor then
        local top = anchor:GetTop()
        if top and top * anchor:GetEffectiveScale() / scale + panel:GetHeight() + 3 > UIParent:GetHeight() then
            panel:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -3)
        else
            panel:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, 3)
        end
    else
        local x, y = GetCursorPosition()
        local point = y / scale + panel:GetHeight() > UIParent:GetHeight() and "TOPLEFT" or "BOTTOMLEFT"
        panel:SetPoint(point, UIParent, "BOTTOMLEFT", x / scale, y / scale)
    end
    if not SecureHandlerWrapScript and UISpecialFrames and not panel.escapeRegistered then
        UISpecialFrames[#UISpecialFrames + 1] = "QuestTargetsTargetPicker"
        panel.escapeRegistered = true
    end
    panel:Show()
end

function Picker.BindLauncher(app, launcher, anchor)
    if launcher.pickerBound or InCombatLockdown() then return end
    local panel = Picker.frame or create(app)
    launcher.pickerBound = true
    launcher:SetScript("PreClick", function(self, mouse, down)
        if InCombatLockdown() or mouse ~= "LeftButton" or down then return end
        if self.isPickerSlotCurrent and not self:isPickerSlotCurrent() then return end
        if not SecureHandlerWrapScript then Picker.Toggle(app, anchor)
        elseif not panel:IsShown() then
            NS.Proximity.Sample()
            reset(panel, app)
        end
    end)
    if SecureHandlerWrapScript then
        -- Use the protected launcher itself for anchoring, including standalone action-bar arrows.
        local position = anchor and [[
                local screen = control:GetFrameRef("screen")
                local left, bottom, width, height = self:GetRect()
                local top = bottom and (bottom + height) * self:GetEffectiveScale() / screen:GetEffectiveScale()
                if top and top + control:GetHeight() + 3 > screen:GetHeight() then
                    control:SetPoint("TOPLEFT", self, "BOTTOMLEFT", 0, -3)
                else
                    control:SetPoint("BOTTOMLEFT", self, "TOPLEFT", 0, 3)
                end]]
            or [[local x, y = self:GetMousePosition()
                x, y = (x or 0.5) * self:GetWidth(), (y or 0.5) * self:GetHeight()
                local point = y + control:GetHeight() > self:GetHeight() and "TOPLEFT" or "BOTTOMLEFT"
                control:SetPoint(point, self, "BOTTOMLEFT", x, y)]]
        SecureHandlerWrapScript(launcher, "OnClick", panel,
            [[if button ~= "LeftButton" or down then return end
              if control:IsShown() then control:Hide() else
                control:ClearAllPoints()
            ]] .. position .. [[
                control:Show()
              end]])
    end
end
