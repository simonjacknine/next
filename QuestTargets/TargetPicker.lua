local _, NS = ...
local Core, L = NS.Core, NS.L
local Pad = NS.Gamepad
local Picker = {}
NS.TargetPicker = Picker

local WIDTH, ROWS, ROW_HEIGHT = 268, 8, 23
local HEADER_HEIGHT = 31
local ICON_BUTTON_SIZE, HEADER_GAP = 23, 4
local BUTTONS = "Interface\\Buttons\\"

local lower = Core.NameKey

local function label(parent, font)
    local text = parent:CreateFontString(nil, "OVERLAY", font)
    text:SetJustifyH("LEFT")
    text:SetShadowColor(0, 0, 0, 1)
    text:SetShadowOffset(1, -1)
    return text
end

local function tooltip(control, app, key)
    control.tipKey = key
    control:SetScript("OnEnter", function(self)
        if not app.db.showTooltips then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L(self.tipKey))
        if self.hintKey then GameTooltip:AddLine(L(self.hintKey), 1, 1, 1, true) end
        GameTooltip:Show()
    end)
    control:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local function pickerButton(parent, app, key, click)
    local control = CreateFrame("Button", nil, parent)
    control:SetSize(ICON_BUTTON_SIZE, ICON_BUTTON_SIZE)
    tooltip(control, app, key)
    control:SetScript("OnClick", function()
        if InCombatLockdown() or app.tutorialPicker then return end
        click()
        if GameTooltip:IsOwned(control) then
            if control:IsVisible() then control:GetScript("OnEnter")(control) else GameTooltip:Hide() end
        end
    end)
    return control
end

local function iconButton(parent, app, key, asset, click)
    local control = pickerButton(parent, app, key, click)
    if not NS.MyTargets.StyleActionGlyph(control, asset) then
        control:SetNormalTexture(asset)
        control:SetPushedTexture(asset)
        local pressed = control:GetPushedTexture()
        pressed:ClearAllPoints()
        pressed:SetPoint("TOPLEFT", 1, -1)
        pressed:SetPoint("BOTTOMRIGHT", 1, -1)
        pressed:SetVertexColor(0.82, 0.82, 0.82)
        control:SetHighlightTexture(BUTTONS .. "UI-Common-MouseHilight", "ADD")
    end
    return control
end

local function setHeaderArt(button, normal, width, height, atlas, pushed)
    if atlas then
        button:SetNormalAtlas(normal)
        button:SetPushedAtlas(pushed or normal)
        button:SetHighlightAtlas(normal, "ADD")
    else
        button:SetNormalTexture(normal)
        button:SetPushedTexture(pushed or normal)
        button:SetHighlightTexture(normal, "ADD")
    end
    for _, region in ipairs({button:GetNormalTexture(), button:GetPushedTexture(), button:GetHighlightTexture()}) do
        region:ClearAllPoints()
        region:SetSize(width, height)
        region:SetPoint("CENTER", button, "CENTER", 0, 0)
    end
    if not pushed then button:GetPushedTexture():SetVertexColor(0.72, 0.72, 0.72) end
    button:GetHighlightTexture():SetAlpha(0.30)
end

local function setQuestHeaderArt(button, getAtlas)
    local interface = GetBuildInfo and select(4, GetBuildInfo())
    if type(interface) == "number" and interface >= 16000 and interface < 17000 then
        -- The up/down sprites occupy 64 x 82 texels on Forever's 1024 x 512 micro-menu sheet.
        local sheet = 8200846
        setHeaderArt(button, sheet, 21, 27, false, sheet)
        button:GetNormalTexture():SetTexCoord(397/1024, 461/1024, 169/512, 251/512)
        button:GetHighlightTexture():SetTexCoord(397/1024, 461/1024, 169/512, 251/512)
        button:GetPushedTexture():SetTexCoord(397/1024, 461/1024, 1/512, 83/512)
        return
    end
    local up, down = "UI-HUD-MicroMenu-Questlog-Up", "UI-HUD-MicroMenu-Questlog-Down"
    if getAtlas and getAtlas(up) and getAtlas(down) then
        setHeaderArt(button, up, 23, 30, true, down)
    else
        setHeaderArt(button, 132049, 20, 20) -- Interface/GossipFrame/AvailableQuestIcon
    end
end

local function markSelected(control, active)
    if not control.selection then
        local mark = control:CreateTexture(nil, "OVERLAY")
        mark:SetColorTexture(1, 0.79, 0.34, 1)
        mark:SetSize(17, 2)
        mark:SetPoint("BOTTOM", 0, -1)
        control.selection = mark
    end
    control.selection:SetShown(active)
end

local function expanded(panel, quest)
    local value = panel.expanded[quest.questID]
    if value == nil then return not lower(quest.title):find(panel.query, 1, true) end
    return value
end

local function preparedMacro(app, row)
    if not row.entry then return nil end
    if row.entry.tutorial then return app.tutorialMarkMacro or "/target [nocombat] player" end
    local settings = Core.TargetFeedbackSettings(app.db, row.feedback)
    settings.explicitTarget = true
    -- The model already ordered this snapshot. Keep its displayed mob list
    -- stable if another button samples a new position while the menu is open.
    if row.entry.nameList then row.entry.fixedOrder = true end
    return (Core.EntryMacro(row.entry, settings))
end

local function filterRows(panel, app)
    if panel.tutorial then return panel.quests end
    local rows = {}
    local query = panel.query
    local function match(value) return lower(value):find(query, 1, true) ~= nil end
    local navigation = NS.PickerNavigation.Available() ~= nil
    if navigation and #app.db.myTargets > 0 then NS.Proximity.PrepareNameIndex(app.resolutionProvider) end
    local function mob(name, personal, quest)
        rows[#rows + 1] = {name=name, refs={}, personal=personal, canRoute=navigation, routeQuest=quest}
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
                    for _, name in ipairs(matches) do mob(name, false, quest) end
                end
            end
        end
    end
    return rows
end

local function updateRowTooltip(entry)
    GameTooltip:SetText(entry.title or entry.name)
    for _, name in ipairs(entry.nameList or {}) do GameTooltip:AddLine(name, 1, 1, 1) end
    if entry.canRoute and not InCombatLockdown() and NS.PickerNavigation.Available() then
        GameTooltip:AddLine(L("pickerTargetHint"), 1, 1, 1, true)
        GameTooltip:AddLine(L("pickerRouteHint"), 1, 0.82, 0, true)
    end
    GameTooltip:Show()
end

local function render(panel, app)
    if InCombatLockdown() then return end
    local entries = filterRows(panel, app)
    local pages = math.max(1, math.ceil(#entries / ROWS))
    panel.page = math.max(1, math.min(pages, panel.page))
    local offset = (panel.page - 1) * ROWS
    local saved = {}
    local listTop = HEADER_HEIGHT + 3 + (panel.options and 27 or 0)
    for _, name in ipairs(app.db.myTargets) do saved[lower(name)] = true end
    for i, row in ipairs(panel.rows) do
        if panel.rowTop ~= listTop then
            local y = -listTop - (i - 1) * ROW_HEIGHT
            row:SetPoint("TOPLEFT", 6, y)
            row.arrow:SetPoint("TOPLEFT", 6, y)
            row.remove:SetPoint("TOPRIGHT", -6, y)
            row.save:SetPoint("TOPRIGHT", -6, y)
        end
        local entry = entries[offset + i]
        local key = entry and (entry.nameList and table.concat(entry.nameList, "\n") or entry.name)
        if not row.entry or not entry or row.entry.questID ~= entry.questID
            or row.entry.personal ~= entry.personal or row.entry.proximityKey ~= key then
            row.fallbackIndex, row.fallbackFinisherIndex, row.proximityKey = nil, nil, nil
        end
        if entry then entry.proximityKey = key end
        row.entry = entry
        row.feedback = entry and entry.personal and "myTargets" or "questList"
        local macro = preparedMacro(app, row)
        if row:GetAttribute("macrotext1") ~= macro then row:SetAttribute("macrotext1", macro) end
        -- Blizzard SecureTemplates: an empty modified type explicitly suppresses
        -- the secure action, including on failure or during combat lockdown.
        local shiftType = entry and entry.canRoute and "" or nil
        if row:GetAttribute("shift-type1") ~= shiftType then row:SetAttribute("shift-type1", shiftType) end
        row:SetShown(entry ~= nil)
        row.arrow:SetShown(entry ~= nil and entry.questID ~= nil)
        row.remove:SetShown(entry ~= nil and entry.personal == true)
        row.save:SetShown(entry ~= nil and entry.personal == false and not saved[lower(entry.name)])
        if GameTooltip:IsOwned(row) then
            if entry and row:IsVisible() and app.db.showTooltips then updateRowTooltip(entry) else GameTooltip:Hide() end
        end
        if entry then
            row.caption:SetText(entry.title or entry.name)
            local leftInset = entry.questID and 23 or ((entry.personal or entry.tutorial) and 5 or 36)
            local hasAction = row.save:IsShown() or row.remove:IsShown()
            row.caption:SetPoint("LEFT", leftInset, 0)
            row.caption:SetPoint("RIGHT", hasAction and -28 or -3, 0)
            row.branch:SetShown(entry.personal == false)
            if entry.questID then
                local open = expanded(panel, entry)
                row.arrow.tipKey = open and "pickerCollapseQuest" or "pickerExpandQuest"
                for _, texture in ipairs({row.arrow:GetNormalTexture(), row.arrow:GetPushedTexture()}) do
                    if open then texture:SetTexCoord(0, 1, 0, 1)
                    else texture:SetTexCoord(1, 0, 0, 0, 1, 1, 0, 1) end
                end
            end
            if entry.questID or entry.tutorial then row.caption:SetTextColor(1, 0.86, 0.52)
            else row.caption:SetTextColor(1, 1, 1) end
        end
    end
    panel.rowTop = listTop
    panel.title:SetText(L("pickerTitle"))
    panel.controls:SetShown(not panel.tutorial)
    markSelected(panel.questsTab, not panel.personal)
    markSelected(panel.personalTab, panel.personal)
    markSelected(panel.optionsButton, panel.options)
    panel.hint:SetText(L("pickerSearch"))
    panel.search:SetShown(panel.options)
    panel.hint:SetShown(panel.query == "" and not panel.search:HasFocus())
    markSelected(panel.area, panel.otherAreas)
    panel.area.tipKey = panel.otherAreas and "pickerLocalArea" or "pickerOtherAreas"
    panel.area:SetShown(panel.options and not panel.personal)
    panel.byName:SetShown(panel.personal)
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
    panel.prev:SetAlpha(panel.page > 1 and 1 or 0.4)
    panel.next:SetAlpha(panel.page < pages and 1 or 0.4)
    local count = math.max(1, math.min(ROWS, #entries - offset))
    local padHeight = Pad.Refresh(panel, math.min(ROWS, #entries - offset), pages)
    local height = listTop + count * ROW_HEIGHT + ((pages > 1 or panel.personal) and 27 or 3) + padHeight
    panel:SetHeight(height)
    -- Expanding a quest must not move the close tab under the pointer.
    if not panel:IsShown() and panel.closedHeight ~= height then
        panel.closedHeight = height
        NS.PickerLaunchers.RefreshLayout()
    end
end

-- Keep surviving quests and mobs in their displayed order under the pointer.
-- Use the new entries throughout so completed targets disappear immediately.
local function retainOrder(previous, fresh, questRows)
    local remaining, ordered = {}, {}
    local function key(entry) return questRows and entry.questID or entry end
    for _, entry in ipairs(fresh) do remaining[key(entry)] = entry end
    for _, old in ipairs(previous) do
        local id = key(old)
        local entry = remaining[id]
        if entry then
            if questRows then
                entry.nameList = retainOrder(old.nameList, entry.nameList)
                entry.name = entry.nameList[1]
            end
            ordered[#ordered + 1] = entry
            remaining[id] = nil
        end
    end
    for _, entry in ipairs(fresh) do
        if remaining[key(entry)] then ordered[#ordered + 1] = entry end
    end
    return ordered
end

local function viewRevision(panel)
    return panel:IsShown() and NS.Proximity.revision or NS.Proximity.QuestRevision()
end

local function updateQuests(panel, app, retain)
    local fresh = NS.PickerModel.Quests(app, panel.otherAreas)
    panel.quests = retain and retainOrder(panel.quests, fresh, true) or fresh
    panel.orderHeld = retain
    panel.source, panel.revision = app.allEntries, viewRevision(panel)
    panel.language = NS.Language()
end

local function setDirection(panel, key, value)
    if panel:GetAttribute(key) == value then return false end
    panel:SetAttribute(key, value)
    return true
end

-- An external slot can be on a different axis from the Next! bar. Prepare
-- both choices so a first click in combat needs no addon API calls.
function Picker.SyncDirection(app)
    local panel = Picker.frame
    if not panel or not app.db or InCombatLockdown() then return end
    local horizontal = app.db.pickerOpenDown and "down" or nil
    local vertical = app.db.pickerOpenRight and "right" or app.db.pickerOpenLeft and "left" or nil
    local direction, key = horizontal, "qtHorizontalDirection"
    if app.db.masterOrientation == "vertical" then direction, key = vertical, "qtVerticalDirection" end
    setDirection(panel, "qtDirection", direction)
    local changed = setDirection(panel, "qtLauncherKey", key)
    if setDirection(panel, "qtHorizontalDirection", horizontal) then changed = true end
    if setDirection(panel, "qtVerticalDirection", vertical or "auto") then changed = true end
    if changed then NS.PickerLaunchers.RefreshLayout() end
end

local function reset(panel, app, sample)
    Picker.SyncDirection(app)
    if panel.padHint then panel:SetAttribute("qtPadRow", nil) end
    panel.tutorial = app.tutorialPicker == true
    panel.selection = nil
    panel.otherAreas, panel.options, panel.page = false, false, 1
    panel.query, panel.expanded = "", {}
    panel.search:ClearFocus()
    panel.search:SetText("")
    if panel.tutorial then
        panel.quests = {
            {title=L("tutorialQuestCatch"), tutorial=true},
            {title=L("tutorialQuestSplash"), tutorial=true},
        }
        panel.personal = false
        panel.language, panel.tutorialMacro = NS.Language(), app.tutorialMarkMacro
    else
        if sample then NS.Proximity.Sample() end
        updateQuests(panel, app)
        panel.personal = #app.db.myTargets > 0 and (panel.preferPersonal == true or #panel.quests == 0)
    end
    render(panel, app)
end

local function changePage(panel, app, delta)
    if InCombatLockdown() or panel.tutorial then return end
    panel.page = panel.page + delta
    render(panel, app)
end

-- The secure row can request a name, but only the client's resulting target
-- tells us whether that NPC is alive and available for this player to tag.
local function targetValue(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, value = pcall(fn, ...)
    if ok and Core.Readable(value) then return value end
end

local function confirmSelection(panel)
    local attempt = panel.selection
    if not attempt or not attempt.executed or not panel:IsVisible() then return end
    local guid = targetValue(UnitGUID, "target")
    if attempt.guid and attempt.guid ~= guid then
        panel.selection = nil
        return
    end
    if type(guid) ~= "string" or guid == "" then return end

    local entry = attempt.entry
    local name = Core.SafeName(targetValue(UnitName, "target"))
    local exists = targetValue(UnitExists, "target")
    local dead = targetValue(UnitIsDeadOrGhost, "target")
    local player = targetValue(UnitIsPlayer, "target")
    local hostile = targetValue(UnitCanAttack, "player", "target")
    local denied = Core.TapDenied("target")
    local matches = name and (entry.names and entry.names[name] or lower(entry.name) == lower(name))
    local eligible = hostile == true or (entry.personal and hostile == false)
    if (name and not matches) or exists == false or dead == true or player == true
        or (hostile == false and not entry.personal) or denied == true
        or (attempt.hostile ~= nil and hostile ~= nil and hostile ~= attempt.hostile) then
        if attempt.guid or (matches and denied == true) then panel.selection = nil end
        return
    end

    if InCombatLockdown() then
        -- Pin identity, not eligibility. Revalidate every field on regen.
        -- Never pin a different target while the secure click is still resolving.
        if matches then
            attempt.guid = guid
            if attempt.hostile == nil then attempt.hostile = hostile end
        end
        return
    end
    if matches and exists == true and dead == false and player == false and eligible and denied == false then
        panel.selection = nil
        panel:Hide()
    end
end

local function expandQuest(panel, app, entry)
    panel.expanded[entry.questID] = not expanded(panel, entry)
    render(panel, app)
end

local function addRow(panel, app, index)
    local name = Pad.Forever() and ("QuestTargetsPickerRow" .. index) or nil
    local row = CreateFrame("Button", name, panel, "SecureActionButtonTemplate")
    row:SetSize(WIDTH - 12, ROW_HEIGHT)
    row:RegisterForClicks("LeftButtonUp")
    row:SetAttribute("useOnKeyDown", false)
    row:SetAttribute("type1", "macro")
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.caption = label(row, "GameFontHighlight")
    row.caption:SetHeight(ROW_HEIGHT)
    row.branch = row:CreateTexture(nil, "ARTWORK")
    row.branch:SetColorTexture(0.95, 0.75, 0.4, 0.85)
    row.branch:SetSize(6, 1)
    row.branch:SetPoint("LEFT", 24, 0)
    if row.caption.SetWordWrap then row.caption:SetWordWrap(false) end
    row:SetScript("PreClick", function(self, mouse, down)
        if mouse ~= "LeftButton" or down or not self.entry or self.entry.tutorial then return end
        if self.entry.canRoute and IsShiftKeyDown() and not IsControlKeyDown() and not IsAltKeyDown() then
            panel.selection = not InCombatLockdown() and {row=self, entry=self.entry, route=true} or nil
            return
        end
        panel.selection = {row=self, entry=self.entry}
        if InCombatLockdown() then
            Core.PrepareDeadTargetSound(self:GetAttribute("macrotext1"), app.db)
        else
            Core.PrepareQuestRowClick(self, app, self.feedback, true)
        end
    end)
    row:SetScript("PostClick", function(self, mouse, down)
        if mouse ~= "LeftButton" or down then return end
        if self.entry and self.entry.tutorial then
            if app.tutorialPicker and not InCombatLockdown() then NS.Tutorial.PracticeClicked() end
            return
        end
        local attempt = panel.selection
        if not attempt or attempt.row ~= self then return end
        if attempt.route then
            panel.selection = nil
            if self.entry == attempt.entry and NS.PickerNavigation.Navigate(app, self.entry)
                and not InCombatLockdown() then
                panel:Hide()
            end
            return
        end
        if not InCombatLockdown() then
            Core.RecordClickResult()
            -- The panel may next open in combat, before another query is possible.
            self:SetAttribute("macrotext1", preparedMacro(app, self))
        end
        attempt.executed = true
        confirmSelection(panel)
        if panel.selection == attempt and not attempt.guid then
            -- Accept a delayed PLAYER_TARGET_CHANGED only for this click.
            C_Timer.After(0.35, function()
                if panel.selection == attempt and not attempt.guid then panel.selection = nil end
            end)
        end
    end)
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", function(_, delta) changePage(panel, app, -delta) end)
    row:SetScript("OnEnter", function(self)
        if not app.db.showTooltips or not self.entry then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        updateRowTooltip(self.entry)
    end)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    row.arrow = iconButton(panel.controls, app, "pickerExpandQuest", BUTTONS .. "UI-ScrollBar-ScrollDownButton-Up", function()
        expandQuest(panel, app, row.entry)
    end)
    row.remove = iconButton(panel.controls, app, "myTargetsRemove", NS.MyTargets.removeIcon, function()
        if row.entry and row.entry.personal then NS.MyTargets.Remove(app, row.entry.name) end
    end)
    row.save = iconButton(panel.controls, app, "pickerSaveTarget", NS.MyTargets.addIcon, function()
        NS.MyTargets.Add(app, row.entry.name)
    end)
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
    local header = CreateFrame("Frame", nil, panel)
    header:SetPoint("TOPLEFT")
    header:SetSize(WIDTH, HEADER_HEIGHT)
    local wash = header:CreateTexture(nil, "BACKGROUND")
    wash:SetAllPoints(header)
    wash:SetColorTexture(0.045, 0.036, 0.026, 0.65)
    for _, edge in ipairs({"TOP", "BOTTOM"}) do
        local rule = header:CreateTexture(nil, "BORDER")
        rule:SetSize(WIDTH, 1)
        rule:SetPoint(edge)
        rule:SetColorTexture(0.85, 0.67, 0.35, edge == "TOP" and 0.35 or 0.75)
    end
    panel.title = label(header, "GameFontNormal")
    panel.title:SetTextColor(1, 0.88, 0.62)
    panel.title:SetPoint("LEFT", 10, 0)
    panel.title:SetPoint("RIGHT", -120, 0)
    local controls = CreateFrame("Frame", nil, panel)
    panel.controls = controls
    controls:SetAllPoints(panel)
    controls:SetFrameLevel(panel:GetFrameLevel() + 3)
    local function tab(personal)
        if panel.personal == personal then return end
        if panel.padHint then panel:SetAttribute("qtPadRow", nil) end
        panel.preferPersonal = personal
        panel.personal, panel.page = personal, 1
        panel.query, panel.expanded = "", {}
        panel.search:SetText("")
        if not personal then
            NS.Proximity.Sample()
            updateQuests(panel, app)
        end
        render(panel, app)
    end
    panel.questsTab = pickerButton(controls, app, "pickerQuests", function() tab(false) end)
    panel.personalTab = pickerButton(controls, app, "myTargetsTitle", function() tab(true) end)
    panel.search = CreateFrame("EditBox", nil, controls, "InputBoxTemplate")
    panel.search:SetSize(WIDTH - 52, 21)
    panel.search:SetPoint("TOPLEFT", 13, -HEADER_HEIGHT - 4)
    panel.search:SetAutoFocus(false)
    panel.search:SetMaxLetters(120)
    panel.hint = label(panel.search, "GameFontHighlightSmall")
    panel.hint:SetTextColor(0.85, 0.84, 0.79)
    panel.hint:SetPoint("LEFT", 2, 0)
    panel.search:SetScript("OnEditFocusGained", function() panel.hint:Hide() end)
    panel.search:SetScript("OnEditFocusLost", function() panel.hint:SetShown(panel.query == "") end)
    panel.search:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
        if not InCombatLockdown() then panel:Hide() end
    end)
    panel.search:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    panel.search:SetScript("OnTextChanged", function(self)
        if app.tutorialPicker then return end
        local query = lower(self:GetText()):match("^%s*(.-)%s*$")
        if query == panel.query or InCombatLockdown() then return end
        panel.query, panel.page, panel.expanded = query, 1, {}
        render(panel, app)
    end)
    panel.optionsButton = pickerButton(controls, app, "pickerSearch", function()
        panel.options = not panel.options
        if not panel.options then
            panel.search:ClearFocus()
            if panel.query ~= "" or panel.otherAreas then panel.page, panel.expanded = 1, {} end
            if panel.otherAreas then
                panel.otherAreas = false
                updateQuests(panel, app)
            end
            panel.query = ""
            panel.search:SetText("")
        end
        render(panel, app)
        if panel.options then panel.search:SetFocus() end
    end)
    panel.area = iconButton(controls, app, "pickerOtherAreas", "Interface\\WorldMap\\UI-World-Icon", function()
        panel.otherAreas, panel.page = not panel.otherAreas, 1
        updateQuests(panel, app)
        render(panel, app)
    end)
    panel.area:SetPoint("TOPRIGHT", -7, -HEADER_HEIGHT - 3)
    panel.byName = iconButton(controls, app, "myTargetsAddByName", BUTTONS .. "UI-GuildButton-PublicNote-Up",
        function() NS.MyTargets.Prompt(app) end)
    panel.byName:SetPoint("BOTTOMRIGHT", -35, 2)
    panel.byName.hintKey = "myTargetsNamePrompt"
    panel.current = iconButton(controls, app, "myTargetsAddCurrent", "Interface\\Cursor\\Crosshairs",
        QuestTargets_AddCurrentTarget)
    panel.current:SetPoint("LEFT", panel.byName, "RIGHT", 5, 0)
    panel.current.hintKey = "myTargetsAddCurrentTip"
    panel.prev = iconButton(controls, app, "pickerPreviousPage", BUTTONS .. "UI-SpellbookIcon-PrevPage-Up",
        function() changePage(panel, app, -1) end)
    panel.prev:SetPoint("BOTTOM", -34, 2)
    panel.next = iconButton(controls, app, "pickerNextPage", BUTTONS .. "UI-SpellbookIcon-NextPage-Up",
        function() changePage(panel, app, 1) end)
    panel.next:SetPoint("BOTTOM", 34, 2)
    panel.pageText = label(controls, "GameFontHighlightSmall")
    panel.pageText:SetPoint("BOTTOM", 0, 8)
    panel.empty = label(panel, "GameFontHighlight")
    panel.empty:SetTextColor(0.95, 0.92, 0.83)
    panel.combatHint = label(header, "GameFontHighlightSmall")
    panel.combatHint:SetPoint("LEFT", 10, 0)
    panel.combatHint:SetPoint("RIGHT", -32, 0)
    panel.combatHint:Hide()
    local close = CreateFrame("Button", "QuestTargetsClosePicker", panel, "SecureActionButtonTemplate")
    close:SetSize(ICON_BUTTON_SIZE, ICON_BUTTON_SIZE)
    close:SetFrameLevel(controls:GetFrameLevel() + 1)
    close:RegisterForClicks("LeftButtonUp")
    close:SetAttribute("useOnKeyDown", false)
    local getAtlas = C_Texture and C_Texture.GetAtlasInfo or GetAtlasInfo
    local searchArt = getAtlas and getAtlas("common-icon-search") and "common-icon-search" or "common-search-magnifyingglass"
    -- The source images have different transparent margins. Their visible marks are about 18 UI units high.
    setQuestHeaderArt(panel.questsTab, getAtlas)
    setHeaderArt(panel.personalTab, "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1", 18, 18)
    setHeaderArt(panel.optionsButton, searchArt, 19, 19, true)
    setHeaderArt(close, BUTTONS .. "UI-Panel-MinimizeButton-Up", 30, 30, false, BUTTONS .. "UI-Panel-MinimizeButton-Down")
    local headerButtons = {panel.questsTab, panel.personalTab, panel.optionsButton, close}
    for index, button in ipairs(headerButtons) do
        local inset = HEADER_GAP + (#headerButtons - index) * (ICON_BUTTON_SIZE + HEADER_GAP)
        button:SetPoint("RIGHT", header, "RIGHT", -inset, 0)
    end
    tooltip(close, app, "pickerClose")
    if SecureHandlerWrapScript then
        SecureHandlerWrapScript(close, "OnClick", panel, [[if not down then control:Hide() end]])
        SecureHandlerWrapScript(panel, "OnShow", panel,
            [[self:SetBindingClick(true, "ESCAPE", "QuestTargetsClosePicker", "LeftButton")]] .. Pad.OnShow)
        SecureHandlerWrapScript(panel, "OnHide", panel, [[self:ClearBindings()]])
    else
        close:SetScript("PostClick", function() if not InCombatLockdown() then panel:Hide() end end)
    end
    panel.rows = {}
    for index = 1, ROWS do panel.rows[index] = addRow(panel, app, index) end
    Pad.Attach(panel, function(delta) changePage(panel, app, delta) end, tab,
        function(entry) expandQuest(panel, app, entry) end)
    panel:HookScript("OnShow", function()
        Pad.SyncShortcuts()
        NS.PickerLaunchers.SetExpanded(true)
        if NS.Tutorial.PickerVisibilityChanged then NS.Tutorial.PickerVisibilityChanged(true) end
    end)
    panel:HookScript("OnHide", function()
        NS.PickerLaunchers.SetExpanded(false)
        Pad.SyncShortcuts()
        -- Restore the default page while protected buttons can still be changed.
        panel.selection = nil
        panel.source = nil
        if not InCombatLockdown() then reset(panel, app) end
        if NS.Tutorial.PickerVisibilityChanged then NS.Tutorial.PickerVisibilityChanged(false) end
    end)
    panel:RegisterEvent("PLAYER_REGEN_DISABLED")
    panel:RegisterEvent("PLAYER_REGEN_ENABLED")
    panel:RegisterEvent("PLAYER_TARGET_CHANGED")
    panel:RegisterEvent("GLOBAL_MOUSE_DOWN")
    if Pad.Forever() then
        panel:RegisterEvent("INPUT_DEVICE_INTERFACE_TRANSITION")
        panel:RegisterEvent("GAME_PAD_ACTIVE_CHANGED")
    end
    panel:SetScript("OnEvent", function(_, event)
        if event == "INPUT_DEVICE_INTERFACE_TRANSITION" or event == "GAME_PAD_ACTIVE_CHANGED" then
            if not InCombatLockdown() and app.db then
                NS.UI.RefreshControllerBindings(app)
                Pad.SyncShortcuts()
                Picker.Prepare(app)
                Pad.Hints(panel, false)
                NS.PickerLaunchers.SyncMaster(app, NS.UI.TargetBarEnabled(app) and not app.db.masterHidden)
                NS.PickerLaunchers.Sync(app)
                if NS.Tutorial.InputChanged then NS.Tutorial.InputChanged() end
            end
            return
        end
        if event == "PLAYER_TARGET_CHANGED" then confirmSelection(panel); return end
        if event == "GLOBAL_MOUSE_DOWN" then
            panel.selection = nil
            return
        end
        local locked = event == "PLAYER_REGEN_DISABLED"
        if panel:IsShown() and app.db and app.db.showTooltips then
            for _, row in ipairs(panel.rows) do
                if row.entry and row.entry.canRoute and GameTooltip:IsOwned(row) then
                    updateRowTooltip(row.entry)
                    break
                end
            end
        end
        if not locked then Pad.SyncShortcuts() end
        if locked then panel.search:ClearFocus() end
        controls:SetShown(not locked and not panel.tutorial)
        panel.title:SetShown(not locked)
        panel.combatHint:SetShown(locked)
        Pad.Hints(panel, locked)
        if not locked then
            if not panel:IsShown() then
                reset(panel, app)
            elseif panel.selection then
                if panel.selection.guid then confirmSelection(panel) end
                panel.selection = nil
            end
        end
    end)
    local opener = CreateFrame("Button", "QuestTargetsOpenPicker", UIParent, "SecureActionButtonTemplate")
    opener:SetAllPoints(UIParent)
    opener:EnableMouse(false)
    opener:RegisterForClicks("LeftButtonUp")
    opener:SetAttribute("useOnKeyDown", false)
    if SecureHandlerSetFrameRef then SecureHandlerSetFrameRef(panel, "screen", opener) end
    Picker.BindLauncher(app, opener)
    Pad.SyncShortcuts()
    NS.PickerDismiss.Attach(app, panel)
    return panel
end

function Picker.QuestListVisible()
    local panel = Picker.frame
    return panel and panel:IsVisible() and not panel.personal and not panel.tutorial
end

function Picker.RefreshTutorial(app)
    if InCombatLockdown() or not app.db then return end
    reset(Picker.frame or create(app), app)
end

local function sameOrder(previous, current)
    if #previous ~= #current then return false end
    for i, old in ipairs(previous) do
        local entry = current[i]
        if old.questID ~= entry.questID or #old.nameList ~= #entry.nameList then return false end
        for j, name in ipairs(old.nameList) do
            if name ~= entry.nameList[j] then return false end
        end
    end
    return true
end

function Picker.Prepare(app)
    if InCombatLockdown() or not app.db or not NS.PickerModel then return end
    local panel = Picker.frame or create(app)
    Picker.SyncDirection(app)
    if panel.padHint and (panel:GetAttribute("qtPad") == true) ~= Pad.Enabled() then
        local reopen = panel:IsShown()
        if reopen then panel:Hide() end
        if reopen then Picker.Toggle(app) else reset(panel, app) end
        return
    end
    if panel.tutorial ~= (app.tutorialPicker == true) then reset(panel, app); return end
    if panel.tutorial then
        if panel.language ~= NS.Language() or panel.tutorialMacro ~= app.tutorialMarkMacro then reset(panel, app) end
        return
    end
    local newContent = not panel.quests or panel.source ~= app.allEntries or panel.language ~= NS.Language()
    local changed = newContent or panel.revision ~= viewRevision(panel)
    if not changed and not panel.orderHeld then return end
    if not panel:IsShown() then
        if newContent or panel.orderHeld then reset(panel, app); return end
        if NS.Proximity.OnlyMovedSince(panel.revision) and app.resolutionProvider == NS.Proximity.provider
            and not app.zoneDirty then
            panel.revision = viewRevision(panel)
            if NS.PickerModel.Order(panel.quests, true) then render(panel, app) end
            return
        end
        -- Keep the hidden combat page ready, without resetting controls or
        -- touching protected rows when movement left their order unchanged.
        local old = panel.quests
        updateQuests(panel, app)
        if not sameOrder(old, panel.quests) then
            panel.personal = #app.db.myTargets > 0 and (panel.preferPersonal == true or #panel.quests == 0)
            render(panel, app)
        end
        return
    end
    local retain
    if not panel.personal and panel.quests then
        for _, row in ipairs(panel.rows) do
            if row:IsShown() and row:IsMouseOver() then retain = true; break end
        end
    end
    if changed or not retain then
        updateQuests(panel, app, retain)
        render(panel, app)
    end
end

function Picker.PersonalChanged(app)
    local panel = Picker.frame
    if InCombatLockdown() or not panel then return end
    if panel:IsShown() then render(panel, app) else reset(panel, app) end
end

-- Use the opposite edge when the preferred side is too small. If neither
-- fits, use the larger side and let SetClampedToScreen keep the menu usable.
local function placePicker(panel, anchor)
    local tab = anchor and anchor.pickerBound and anchor:GetAttribute("qtTabSpace")
    local key = tab and (anchor:GetAttribute("qtDirectionKey") or panel:GetAttribute("qtLauncherKey"))
    local direction = panel:GetAttribute(key or "qtDirection")
    local scale = UIParent:GetEffectiveScale()
    local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
    local pw, ph = panel:GetWidth(), panel:GetHeight()
    if panel:GetAttribute("qtPad") or not scale or scale <= 0 or not sw or not sh or not pw or not ph then
        panel:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        return
    end
    local x, y, width, height, gap, clearance
    if anchor then
        if tab then anchor = anchor:GetParent() or anchor end
        local factor = anchor:GetEffectiveScale()
        x, y, width, height = anchor:GetRect()
        if not x or not y or not width or not height or not factor or factor <= 0 then
            panel:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
            return
        end
        factor = factor / scale
        x, y, width, height, gap = x * factor, y * factor, width * factor, height * factor, 3
        clearance = (tab or 0) * factor
    else
        x, y = GetCursorPosition()
        x, y, width, height, gap = (x or 0) / scale, (y or 0) / scale, 0, 0, 0
    end
    local side = NS.PickerLaunchers.OpenSide(direction, x, y, width, height, sw, sh, pw, ph, gap)
    gap = gap + (clearance or 0)
    local point, edge, dx, dy
    if side == "left" then
        point, edge, dx, dy = "TOPRIGHT", "TOPLEFT", -gap, 0
    elseif side == "right" then
        point, edge, dx, dy = "TOPLEFT", "TOPRIGHT", gap, 0
    elseif side == "down" then
        point, edge, dx, dy = "TOPLEFT", "BOTTOMLEFT", 0, -gap
    else
        point, edge, dx, dy = "BOTTOMLEFT", "TOPLEFT", 0, gap
    end
    if anchor then panel:SetPoint(point, anchor, edge, dx, dy)
    else panel:SetPoint(point, UIParent, "BOTTOMLEFT", x, y) end
end

function Picker.Toggle(app, anchor)
    if InCombatLockdown() or not app.db then return end
    local panel = Picker.frame or create(app)
    if panel:IsShown() then panel:Hide(); return end
    reset(panel, app, true)
    panel:ClearAllPoints()
    placePicker(panel, anchor)
    if not SecureHandlerWrapScript and UISpecialFrames and not panel.escapeRegistered then
        UISpecialFrames[#UISpecialFrames + 1] = "QuestTargetsTargetPicker"
        panel.escapeRegistered = true
    end
    panel:Show()
end

function Picker.BindLauncher(app, launcher, anchor, outOfCombatOnly)
    if launcher.pickerBound or InCombatLockdown() then return end
    local panel = Picker.frame or create(app)
    launcher.pickerBound = true
    launcher:SetScript("PreClick", function(self, mouse, down)
        if mouse ~= "LeftButton" or down then return end
        if self == QuestTargetsOpenPicker then app.pickerClicks = (app.pickerClicks or 0) + 1 end
        if InCombatLockdown() then return end
        if self.isPickerSlotCurrent and not self:isPickerSlotCurrent() then return end
        if outOfCombatOnly or not SecureHandlerWrapScript then Picker.Toggle(app, anchor)
        elseif not panel:IsShown() then
            reset(panel, app, true)
        end
    end)
    if SecureHandlerWrapScript and not outOfCombatOnly then
        -- Restricted handlers cannot call placePicker. The same edge rules
        -- apply to the live button rectangle and the normalized cursor.
        local position = anchor and [[
                local tab = self:GetAttribute("qtTabSpace")
                if tab then
                    direction = control:GetAttribute(self:GetAttribute("qtDirectionKey") or control:GetAttribute("qtLauncherKey"))
                end
                ref = tab and self:GetParent() or self
                local x, y, w, h = ref:GetRect()
                local scale, parentScale = ref:GetEffectiveScale(), screen:GetEffectiveScale()
                if not x or not y or not w or not h or not scale or scale <= 0 or not parentScale or parentScale <= 0 then
                    control:SetPoint("CENTER", screen, "CENTER", 0, 0)
                    control:Show()
                    return false
                end
                local f = scale / parentScale
                x, y, w, h = x*f, y*f, w*f, h*f
                local gap, clearance = 3, (tab or 0) * f
            ]] or [[
                local x, y = self:GetMousePosition()
                x, y = (x or 0.5) * sw, (y or 0.5) * sh
                local w, h, gap, clearance = 0, 0, 0, 0
            ]]
        -- Toggling is the entire action. Returning false consumes the click
        -- before the unused SecureActionButtonTemplate handler runs.
        SecureHandlerWrapScript(launcher, "OnClick", panel,
            [[if button ~= "LeftButton" or down then return end
              if control:IsShown() then control:Hide() else
                local screen = control:GetFrameRef("screen")
                if not screen then return false end
                local sw, sh = screen:GetWidth(), screen:GetHeight()
                local pw, ph = control:GetWidth(), control:GetHeight()
                control:ClearAllPoints()
                if control:GetAttribute("qtPad") or not sw or not sh or not pw or not ph then
                    control:SetPoint("CENTER", screen, "CENTER", 0, 0)
                else
                    local direction = control:GetAttribute("qtDirection")
                    local ref
            ]] .. position .. [[
                    local point, edge, dx, dy
                    if direction == "left" or direction == "right" or direction == "auto" then
                        local roomRight = sw - x - w
                        local openLeft = direction == "left"
                        local available = openLeft and x or roomRight
                        if direction == "auto" or (available < pw + gap and x ~= roomRight) then openLeft = x > roomRight end
                        gap = gap + clearance
                        if openLeft then
                            point, edge, dx, dy = "TOPRIGHT", "TOPLEFT", -gap, 0
                        else
                            point, edge, dx, dy = "TOPLEFT", "TOPRIGHT", gap, 0
                        end
                    else
                        local above = sh - y - h
                        local below = direction == "down" and (y >= ph + gap or y >= above)
                            or (not direction and above < ph + gap)
                        gap = gap + clearance
                        if below then
                            point, edge, dx, dy = "TOPLEFT", "BOTTOMLEFT", 0, -gap
                        else
                            point, edge, dx, dy = "BOTTOMLEFT", "TOPLEFT", 0, gap
                        end
                    end
                    if ref then control:SetPoint(point, ref, edge, dx, dy)
                    else control:SetPoint(point, screen, "BOTTOMLEFT", x, y) end
                end
                control:Show()
              end
              return false]])
    end
end
