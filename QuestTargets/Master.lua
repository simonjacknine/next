local _, NS = ...
local UI, Core = NS.UI, NS.Core
local L = NS.L
local COMPASS_UP = "Interface\\AddOns\\QuestTargets\\Textures\\QuestCompassUp"
local COMPASS_DOWN = "Interface\\AddOns\\QuestTargets\\Textures\\QuestCompassDown"
-- Both 256px textures have their visible compass centered at (127.5, 121.5).
local CENTERED_COMPASS_COORDS = {-0.5 / 256, 255.5 / 256, -6.5 / 256, 249.5 / 256}

function UI.SetTargetButtonTextures(button)
    button:SetNormalTexture(COMPASS_UP)
    button:SetPushedTexture(COMPASS_DOWN)
end

local function setBarCompassTextures(button)
    UI.SetTargetButtonTextures(button)
    for _, texture in ipairs({button:GetNormalTexture(), button:GetPushedTexture()}) do
        texture:SetAllPoints(button)
        texture:SetTexCoord(unpack(CENTERED_COMPASS_COORDS))
    end
end

function UI.StyleTargetButton(button, red, green, blue)
    setBarCompassTextures(button)
    for _, texture in ipairs({button:GetNormalTexture(), button:GetPushedTexture()}) do
        texture:SetDesaturated(true)
        texture:SetVertexColor(red, green, blue)
    end
    button:SetFrameStrata("MEDIUM")
    button:RegisterForDrag("RightButton")
    button:SetScript("OnDragStart", function()
        UI.master:GetScript("OnDragStart")(UI.master)
    end)
    button:SetScript("OnDragStop", function()
        UI.master:GetScript("OnDragStop")(UI.master)
    end)
end

-- These indices are saved in the addon preferences. The first style is the default.
UI.dividerStyles = {
    {label="dividerWindrose", texture="DividerWindrose", widthRatio=1/6},
    {label="dividerBrassPin", texture="DividerBrassPin", widthRatio=1/13},
    {label="dividerBronzeChain", texture="DividerBronzeChain", widthRatio=2/13},
    {label="dividerVanilla", texture="TargetBarDivider"},
}

local function layoutBarDividers(border, count, vertical, spacing, size, style)
    local pixel = PixelUtil and PixelUtil.GetPixelToUIUnitFactor
        and PixelUtil.GetPixelToUIUnitFactor() / border:GetEffectiveScale() or 1
    if pixel <= 0 or pixel == math.huge then pixel = 1 end
    if border.dividerCount == count and border.dividerVertical == vertical
        and border.dividerSpacing == spacing and border.dividerSize == size
        and border.dividerPixel == pixel and border.dividerStyle == style then return end
    border.dividerCount, border.dividerVertical = count, vertical
    border.dividerSpacing, border.dividerSize, border.dividerPixel = spacing, size, pixel
    border.dividerStyle = style
    local function snap(value)
        local rounded = math.floor(math.abs(value) / pixel + 0.5) * pixel
        return value < 0 and -rounded or rounded
    end
    local center = (count * size + (count - 1) * spacing) / 2
    local length = snap(math.max(8, size - 8))
    local width = snap(math.max(3, math.min(6, spacing)))
    if style.widthRatio then
        -- Use the clear margins inside the compass artwork even with zero spacing.
        width = math.max(pixel, snap(math.min(length * style.widthRatio, spacing + size * 0.1)))
    end
    for index = 1, count - 1 do
        local divider = border.dividers[index]
        if not divider then
            divider = border:CreateTexture(nil, "OVERLAY")
            if divider.SetSnapToPixelGrid then divider:SetSnapToPixelGrid(false) end
            if divider.SetTexelSnappingBias then divider:SetTexelSnappingBias(0) end
            border.dividers[index] = divider
        end
        divider:SetTexture("Interface\\AddOns\\QuestTargets\\Textures\\" .. style.texture)
        local position = snap(index * (size + spacing) - spacing / 2 - center)
        divider:ClearAllPoints()
        if vertical then
            divider:SetTexCoord(0, 1, 1, 1, 0, 0, 1, 0)
            divider:SetSize(length, width)
            divider:SetPoint("CENTER", border, "CENTER", 0, -position)
        else
            divider:SetTexCoord(0, 1, 0, 1)
            divider:SetSize(width, length)
            divider:SetPoint("CENTER", border, "CENTER", position, 0)
        end
        divider:Show()
    end
    for index = count, #border.dividers do border.dividers[index]:Hide() end
end

-- The three atlas bands contain the complete plate, the fill, and the rim.
-- Stretch only the middle strip so the two ends stay round at every bar length.
local plateEdges = {0, 0.25, 0.75, 1}
local function layoutBarPlate(bar, vertical, diameter, span, band)
    if bar.plateBand == band and bar.plateVertical == vertical
        and bar.plateDiameter == diameter and bar.plateSpan == span then return end
    bar.plateBand, bar.plateVertical, bar.plateDiameter, bar.plateSpan = band, vertical, diameter, span
    if band == nil then
        for _, part in ipairs(bar.plate) do part:Hide() end
        return
    end
    local top, bottom = band / 4, (band + 1) / 4
    for index = 1, 3 do
        local part = bar.plate[index]
        if not part then
            part = bar:CreateTexture(nil, "BACKGROUND")
            part:SetTexture("Interface\\AddOns\\QuestTargets\\Textures\\TargetBarPlate")
            if part.SetSnapToPixelGrid then part:SetSnapToPixelGrid(false) end
            if part.SetTexelSnappingBias then part:SetTexelSnappingBias(0) end
            bar.plate[index] = part
        end
        local left, right = plateEdges[index], plateEdges[index + 1]
        local length = index == 2 and span or diameter / 2
        local offset = (index - 2) * (span / 2 + diameter / 4)
        if length > 0 then
            if vertical then
                part:SetTexCoord(left, bottom, right, bottom, left, top, right, top)
                part:SetSize(diameter, length)
                part:SetPoint("CENTER", bar, "CENTER", 0, -offset)
            else
                part:SetTexCoord(left, right, top, bottom)
                part:SetSize(length, diameter)
                part:SetPoint("CENTER", bar, "CENTER", offset, 0)
            end
        end
        part:SetShown(length > 0)
    end
end

local function updateBarDecoration(app, master, first, count, vertical, spacing)
    local border = master.barBorder
    local showBorder, showDividers = app.db.masterBorder, app.db.masterDividers and count > 1
    local showBackground = app.db.masterBackground
    if not first or not (showBorder or showDividers or showBackground) then
        if border and border:IsShown() then border:Hide() end
        return
    end
    if not border then
        -- Anchor to the visible compass, but keep the artwork outside its frame hierarchy.
        border = CreateFrame("Frame", nil, UIParent)
        border:SetFrameStrata("BACKGROUND")
        border:EnableMouse(false)
        border.plate, border.dividers = {}, {}
        master.barBorder = border
    end
    local x, y = master.barOffsetX, master.barOffsetY
    if border.barAnchor ~= first or border.barOffsetX ~= x or border.barOffsetY ~= y then
        border:ClearAllPoints()
        border:SetPoint("CENTER", first, "CENTER", x, y)
        border.barAnchor, border.barOffsetX, border.barOffsetY = first, x, y
    end
    local width, height = master.barWidth, master.barHeight
    if border:GetWidth() ~= width or border:GetHeight() ~= height then border:SetSize(width, height) end
    local size = master:GetHeight()
    local span = (count - 1) * (size + spacing)
    local band
    if showBackground then band = showBorder and 0 or 1
    elseif showBorder then band = 2 end
    layoutBarPlate(border, vertical, size, span, band)
    layoutBarDividers(border, showDividers and count or 1, vertical, spacing, master:GetHeight(),
        UI.dividerStyles[app.db.masterDividerStyle])
    if not border:IsShown() then border:Show() end
end

local function applyBarInput(button, locked)
    if button.barInputLocked == locked then return end
    button.barInputLocked = locked
    if locked then button:RegisterForDrag() else button:RegisterForDrag("RightButton") end
    if button.SetPassThroughButtons then
        if locked then pcall(button.SetPassThroughButtons, button, "RightButton")
        else pcall(button.SetPassThroughButtons, button) end
    end
end

local function pollBarLock(hover)
    local lock = UI.barLock
    local shown = hover:IsMouseOver() or (lock:IsShown() and lock:IsMouseOver())
    if lock:IsShown() ~= shown then lock:SetShown(shown) end
end

local function updateBarLock()
    local hover = UI.barLockHover
    if not hover then return end
    if hover:IsVisible() and not InCombatLockdown() and not UI.masterMoveActive
        and not UI.master.moving and IsShiftKeyDown() then
        hover:SetScript("OnUpdate", pollBarLock)
        pollBarLock(hover)
    else
        hover:SetScript("OnUpdate", nil)
        UI.barLock:Hide()
    end
end

local function layoutBarLock(app, first, last)
    local hover = UI.barLockHover
    if not first then
        if hover then hover:Hide(); UI.barLock:Hide() end
        return
    end
    if not hover then
        hover = CreateFrame("Frame", nil, UIParent)
        UI.barLockHover = hover
        local lock = CreateFrame("Button", nil, hover)
        UI.barLock = lock
        lock:SetSize(22, 26)
        lock:SetFrameStrata("HIGH")
        lock:SetPoint("CENTER", hover, "TOPLEFT", -3, 3)
        lock:SetNormalAtlas("QuestSharing-Padlock")
        lock:Hide()
        lock:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
            GameTooltip:SetText(L(app.db.masterLocked and "masterUnlock" or "masterLock"))
            GameTooltip:Show()
        end)
        lock:SetScript("OnLeave", function() GameTooltip:Hide() end)
        lock:SetScript("OnHide", function() GameTooltip:Hide() end)
        lock:SetScript("OnClick", function(self)
            if not IsShiftKeyDown() or InCombatLockdown() then return end
            UI.SetTargetBarLocked(app, not app.db.masterLocked)
            self:GetScript("OnEnter")(self)
        end)
        hover:RegisterEvent("MODIFIER_STATE_CHANGED")
        hover:RegisterEvent("PLAYER_REGEN_DISABLED")
        hover:RegisterEvent("PLAYER_REGEN_ENABLED")
        hover:SetScript("OnEvent", function(_, event, key)
            if event ~= "MODIFIER_STATE_CHANGED" or key == "LSHIFT" or key == "RSHIFT" then
                updateBarLock()
            end
        end)
        hover:SetScript("OnShow", updateBarLock)
        hover:SetScript("OnHide", updateBarLock)
        updateBarLock()
    end
    if hover.first ~= first or hover.last ~= last then
        hover:ClearAllPoints()
        hover:SetPoint("TOPLEFT", first, "TOPLEFT")
        hover:SetPoint("BOTTOMRIGHT", last, "BOTTOMRIGHT")
        hover.first, hover.last = first, last
    end
    if hover.locked ~= app.db.masterLocked then
        hover.locked = app.db.masterLocked
        local icon = UI.barLock:GetNormalTexture()
        icon:SetDesaturated(not hover.locked)
        icon:SetAlpha(hover.locked and 1 or 0.65)
    end
    hover:Show()
end

function UI.SetTargetBarLocked(app, locked)
    if InCombatLockdown() then return end
    app.db.masterLocked = locked
    if UI.master and UI.master.moving then
        UI.master.pendingStop = true
        UI.StopMaster(app)
    end
    UI.LayoutTargetButtons(app)
    UI.UpdateMasterSettings(app)
end

function UI.LayoutTargetButtons(app)
    local master = UI.master
    if not master or InCombatLockdown() then return end
    local width, height = master:GetWidth(), master:GetHeight()
    local vertical = app.db.masterOrientation == "vertical"
    local spacing = app.db.masterSpacing
    local visible = UI.TargetBarEnabled(app)
    local masterShown = visible and (app.tutorialShowMaster or not app.db.masterHidden)
    local previous = masterShown and master or nil
    local first = previous
    local count = masterShown and 1 or 0
    local barWidth, barHeight = 0, 0
    local locked = app.db.masterLocked == true
    applyBarInput(master, locked)
    if masterShown then barWidth, barHeight = width, height end
    local function place(button)
        if not button then return end
        applyBarInput(button, locked)
        count = count + 1
        first = first or button
        local anchor = previous or master
        local point, edge, x, y = "CENTER", "CENTER", 0, 0
        if previous then
            if vertical then point, edge, y = "TOP", "BOTTOM", -spacing
            else point, edge, x = "LEFT", "RIGHT", spacing end
        end
        if button.barAnchor ~= anchor or button.barEdge ~= edge or button.barGap ~= spacing then
            button:ClearAllPoints()
            button:SetPoint(point, anchor, edge, x, y)
            button.barAnchor, button.barEdge, button.barGap = anchor, edge, spacing
        end
        if button:GetWidth() ~= width or button:GetHeight() ~= height then button:SetSize(width, height) end
        local gap = previous and spacing or 0
        if vertical then
            barWidth = width
            barHeight = barHeight + gap + height
        else
            barWidth = barWidth + gap + width
            barHeight = height
        end
        previous = button
    end
    local item = NS.ItemTree.target
    place(visible and item and item.inBar and item)
    local rare = NS.RareScanner.markButton
    place(visible and rare and rare.inBar and rare)
    local personal = NS.MyTargets.button
    place(visible and personal and personal.inBar and personal)
    local offsetX = vertical and 0 or math.max(0, barWidth - width) / 2
    local offsetY = vertical and -math.max(0, barHeight - height) / 2 or 0
    local changed = master.barWidth ~= barWidth or master.barHeight ~= barHeight
        or master.barOffsetX ~= offsetX or master.barOffsetY ~= offsetY
    master.barWidth, master.barHeight = barWidth, barHeight
    master.barOffsetX, master.barOffsetY = offsetX, offsetY
    updateBarDecoration(app, master, first, count, vertical, spacing)
    layoutBarLock(app, first, previous)
    if changed and UI.masterMoveActive then
        if barWidth == 0 then UI.EndMasterMove(app, false)
        else UI.UpdateMasterMove(app) end
    end
end

local function placeMaster(position)
    UI.master:ClearAllPoints()
    UI.master:SetPoint("CENTER", UIParent, "CENTER", position.x, position.y)
end

local function actionBarBounds(bar)
    if not bar or not bar:IsVisible() then return end
    local left, right, top = bar:GetLeft(), bar:GetRight(), bar:GetTop()
    if not left or not right or not top then return end
    local barScale, parentScale = bar:GetEffectiveScale(), UIParent:GetEffectiveScale()
    if not barScale or barScale <= 0 or not parentScale or parentScale <= 0 then return end
    local scale = barScale / parentScale
    return left * scale, right * scale, top * scale
end

local function defaultMasterPosition()
    local left, right, top = actionBarBounds(MultiBarBottomLeft)
    local otherLeft, otherRight, otherTop = actionBarBounds(MultiBarBottomRight)
    if not left or not otherLeft then return {x = 0, y = -180} end
    local gapLeft, gapRight = right, otherLeft
    if left > otherLeft then gapLeft, gapRight = otherRight, left end
    local centerX, centerY = UIParent:GetCenter()
    local height = UI.master:GetHeight()
    if not (centerX and centerY and height) then return end
    return {
        x = (gapLeft + gapRight) / 2 - centerX,
        y = math.max(top, otherTop) + height / 2 + 6 - centerY,
    }
end

function UI.UpdateDefaultMasterPosition(app)
    local master = UI.master
    if not master or master.moving or UI.masterMoveActive or InCombatLockdown()
        or UI.PositionOnScreen(app.db.masterPosition) then return end
    local position = defaultMasterPosition()
    if not position then return end
    local point, parent, anchor, x, y = master:GetPoint()
    if point ~= "CENTER" or parent ~= UIParent or anchor ~= "CENTER" or x ~= position.x or y ~= position.y then
        placeMaster(position)
    end
end

function UI.RefreshMasterTooltip()
    local master = UI.master
    if master and GameTooltip:IsOwned(master) then master:GetScript("OnEnter")(master) end
end

function UI.MasterSettings(app)
    local settings = Core.TargetFeedbackSettings(app.db, "master")
    settings.deferSearch = true
    if NS.Gamepad.Enabled() then
        -- Forever can miss a facing NPC even with /cleartarget [exists].
        -- Omit the command only when there is no selected target to clear.
        local exists = UnitExists("target")
        settings.startEmpty = Core.Readable(exists) and not exists
    end
    if app.db.masterMacroEnabled then settings.macroBudget = NS.MasterMacro.CommandBytes end
    return settings
end

-- Prepare one fallback for the secure button, its binding and the slot.
-- Reading the page must not scan nameplates or advance the search.
function UI.ArmMaster(app, entry)
    if InCombatLockdown() then return end
    local master = UI.master
    local start, finisher = Core.SearchStart(entry, master)
    local settings = UI.MasterSettings(app)
    local keep = ""
    if settings.macroBudget and entry and Core.ValidCurrentTarget(entry) then
        local hostile = UnitCanAttack("player", "target")
        if Core.Readable(hostile) then
            keep = hostile and "/stopmacro [exists,harm,nodead]\n"
                or "/stopmacro [exists,noharm,nodead]\n"
        end
    end
    local macro, nextIndex, nextFinisher = Core.EntryMacro(entry, settings,
        start, finisher, (settings.macroBudget or Core.MACRO_BYTES) - #keep)
    if macro then macro = keep .. macro end
    if master:GetAttribute("macrotext1") ~= macro then master:SetAttribute("macrotext1", macro) end
    return macro, nextIndex, nextFinisher
end

-- One activation, two transports. The native binding clicks this very button.
-- Only the caller writes the result to a secure attribute or a character macro.
function UI.PrepareMaster(app, fromMacro)
    if app.tutorialMarkMacro and NS.Tutorial.AcceptsPracticeInput(fromMacro) then return app.tutorialMarkMacro end
    local macro, attempt = NS.RestedXP.MasterAction(app)
    -- A marker used on its own has no preceding target command.
    if macro and macro:sub(1, 1) == "\n" then macro = macro:sub(2) end
    if app.tutorialTrial then NS.Tutorial.Prepared(macro, fromMacro) end
    return macro, attempt
end

function UI.CompleteMaster(app, attempt, fromMacro)
    if app.tutorialMarkMacro and NS.Tutorial.AcceptsPracticeInput(fromMacro) then
        return NS.Tutorial.PracticeClicked(fromMacro and "macro" or "button")
    end
    Core.BeginSearch(attempt)
    Core.RecordClickResult()
    if app.tutorialTrial then NS.Tutorial.Completed(fromMacro) end
end

function UI.RenderMaster(app)
    assert(not InCombatLockdown())
    if not UI.master then
        local frame = CreateFrame("Button", "QuestTargetsMaster", UIParent, "SecureActionButtonTemplate")
        UI.master = frame
        frame:SetFrameStrata("MEDIUM")
        frame:SetClampedToScreen(true)
        frame:SetMovable(true)
        frame:EnableMouse(true)
        frame:RegisterForDrag("RightButton")
        frame:RegisterForClicks("AnyUp")
        frame:SetAttribute("useOnKeyDown", false)
        frame:SetAttribute("type1", "macro")
        setBarCompassTextures(frame)
        local pos = app.db.masterPosition
        if UI.PositionOnScreen(pos) then placeMaster(pos) end
        frame:SetScript("OnDragStart", function(self)
            if app.db.masterLocked then return end
            if UI.masterMoveActive then UI.StartMasterMoveDrag(app); return end
            if not InCombatLockdown() then
                self.pendingStop = false
                self:StartMoving(); self.moving = true
                updateBarLock()
            end
        end)
        frame:SetScript("OnDragStop", function(self)
            if UI.masterMoveActive then UI.StopMasterMoveDrag(app); return end
            if self.moving then self.pendingStop = true; UI.StopMaster(app) end
        end)
        frame:SetScript("PreClick", function(self, mouseButton, down)
            if mouseButton ~= "LeftButton" or down then return end
            app.masterClicks = (app.masterClicks or 0) + 1
            if InCombatLockdown() then
                Core.PrepareDeadTargetSound(self:GetAttribute("macrotext1"), app.db)
                return
            end
            local macro, attempt = UI.PrepareMaster(app)
            self.masterAttempt = attempt
            Core.SetClickMacro(self, macro, app.db)
            NS.MasterMacro.QueueSync(app)
        end)
        frame:SetScript("PostClick", function(self, mouseButton, down)
            if down then return end
            if not InCombatLockdown() then
                if not mouseButton or mouseButton == "LeftButton" then
                    UI.CompleteMaster(app, self.masterAttempt)
                    self.masterAttempt = nil
                end
                UI.ArmMaster(app, self.entry)
            end
        end)
        frame:SetScript("OnEnter", function(self)
            if not app.db.showTooltips then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:ClearLines()
            GameTooltip:SetText(L("masterTooltipTitle"))
            GameTooltip:AddLine(L(app.db.masterAllModules == false and "masterQuestOnlyTip" or "masterTip1"), 1, 1, 1, true)
            if app.db.masterAllModules ~= false then
                local modules = NS.RestedXP.MasterModules(app)
                local names = #modules > 0 and table.concat(modules, ", ") or L("masterModulesNone")
                GameTooltip:AddLine(L("masterModulesTooltip"):format(names), 1, 1, 1, true)
            end
            local first, second = UI.MasterBindingLabels()
            if first then GameTooltip:AddLine(L("masterBindingsTooltip"):format(
                second and (first .. " / " .. second) or first), 1, 1, 1, true) end
            GameTooltip:AddLine(L(app.db.masterLocked and "masterLockTip" or "masterTip2"), 1, 0.82, 0, true)
            GameTooltip:Show()
        end)
        frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    UI.ApplyPendingMasterMove(app)
    UI.StopMaster(app)
    local size = math.floor(60 * app.db.masterModernScale + 0.5)
    if UI.master:GetWidth() ~= size then UI.master:SetSize(size, size) end
    UI.UpdateDefaultMasterPosition(app)
    UI.CreateMinimap(app)
    local entry = {title = L("active"), refs = {}, names = {}, nameList = {}, finisherNames = {}}
    for _, quest in ipairs(Core.QuestEntriesFor(app, true)) do
        for _, ref in ipairs(quest.refs) do entry.refs[#entry.refs + 1] = ref end
        for name in pairs(quest.names) do
            if not entry.names[name] then
                entry.names[name] = true
                entry.nameList[#entry.nameList + 1] = name
            end
        end
    end
    table.sort(entry.nameList)
    local finishers = {}
    -- Focus can change between refreshes. Keep each ready quest's NPCs
    -- available to the focus binding and optional tracker rows alike.
    app.turnInEntries = {}
    for _, quest in ipairs(app.allQuests or {}) do
        if quest.ready then
            local names = NS.Database.ResolveTurnIns(quest)
            if next(names) then
                local list = {}
                for name in pairs(names) do list[#list + 1] = name end
                table.sort(list)
                app.turnInEntries[quest.id] = {questID=quest.id, title=quest.title, refs={}, names=names,
                    nameList=list, name=list[1], finisherNames=names}
            end
            for name in pairs(names) do
                if not entry.names[name] then finishers[name] = true end
            end
        end
    end
    local finisherNames = {}
    for name in pairs(finishers) do finisherNames[#finisherNames + 1] = name end
    table.sort(finisherNames)
    for _, name in ipairs(finisherNames) do
        entry.names[name] = true
        entry.finisherNames[name] = true
        entry.nameList[#entry.nameList + 1] = name
    end
    entry.mobCount = #entry.nameList - #finisherNames
    entry.turnInCount = #finisherNames
    entry.name = entry.nameList[1]
    UI.master.defaultEntry = entry
    UI.master.entry = entry
    UI.ArmMaster(app, entry)
    local visible = UI.TargetBarEnabled(app) and (app.tutorialShowMaster or not app.db.masterHidden)
    UI.master:SetAlpha(visible and 1 or 0)
    UI.master:EnableMouse(visible)
    NS.PickerLaunchers.SyncMaster(app, visible)
    UI.LayoutTargetButtons(app)
    UI.RenderFocus(app)
end

local function focusEntry(app, questID)
    if not questID then return end
    if app.turnInEntries and app.turnInEntries[questID] then return app.turnInEntries[questID] end
    for _, quest in ipairs(Core.QuestEntriesFor(app, true)) do
        if quest.questID == questID then return quest end
    end
end

function UI.RenderFocus(app)
    if InCombatLockdown() then return end
    if not UI.focusButton then
        local frame = CreateFrame("Button", "QuestTargetsFocused", UIParent, "SecureActionButtonTemplate")
        UI.focusButton = frame
        frame:SetSize(1, 1)
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        frame:SetAlpha(0)
        frame:EnableMouse(false)
        frame:RegisterForClicks("AnyUp")
        frame:SetAttribute("useOnKeyDown", false)
        frame:SetAttribute("type1", "macro")
        frame:SetScript("PreClick", function(self, mouseButton, down)
            if InCombatLockdown() and mouseButton == "LeftButton" and not down then
                Core.PrepareDeadTargetSound(self:GetAttribute("macrotext1"), app.db)
            end
            if mouseButton ~= "LeftButton" or down or InCombatLockdown() then return end
            Core.SetClickMacro(self, Core.ClickMacro(self.entry, app.allEntries or {}, Core.TargetFeedbackSettings(app.db, "focus"), self), app.db)
        end)
        frame:SetScript("PostClick", function(self, _, down)
            if down then return end
            Core.RecordClickResult()
            if not InCombatLockdown() then self:SetAttribute("macrotext1", (Core.EntryMacro(self.entry, Core.TargetFeedbackSettings(app.db, "focus")))) end
        end)
    end
    local selected = focusEntry(app, app.db.focusQuestID)
    UI.focusButton.entry = selected
    UI.focusButton:SetAttribute("macrotext1", (selected and Core.EntryMacro(selected, Core.TargetFeedbackSettings(app.db, "focus")) or ""))
end

function UI.CreateMinimap(app)
    if UI.minimap or not Minimap then return end
    local icon = LibStub("LibDBIcon-1.0")
    local broker = LibStub("LibDataBroker-1.1"):NewDataObject("QuestTargets", {
        type = "launcher", label = L("title"), icon = COMPASS_UP, iconCoords = CENTERED_COMPASS_COORDS,
        OnClick = function(_, mouseButton)
            if mouseButton == "RightButton" then UI.Settings(app) else app:Toggle() end
        end,
        OnTooltipShow = function(tooltip)
            if not app.db.showTooltips then return end
            tooltip:SetText(L("title"))
            tooltip:AddLine(L("minimapTip"), 1, 1, 1)
        end,
    })
    icon:Register("QuestTargets", broker, app.db.minimap)
    UI.minimap = icon:GetMinimapButton("QuestTargets")
    local button = UI.minimap
    local ring = button and button.border
    if button and button.icon and ring and ring:GetTexture() == 136430 then
        -- File 136430 is 64×64, with the circular opening at (20.75, 20).
        local width, height = ring:GetWidth(), ring:GetHeight()
        local size = math.min(width, height) * 29 / 64
        button.icon:SetSize(size, size)
        button.icon:ClearAllPoints()
        button.icon:SetPoint("CENTER", ring, "TOPLEFT", width * 20.75 / 64, -height * 20 / 64)
    elseif button and button.icon and button.background then
        button.icon:SetSize(24, 24)
        button.icon:ClearAllPoints()
        button.icon:SetPoint("CENTER", button.background, "CENTER")
    end
end

function UI.SetMinimapShown(app, shown)
    app.db.minimapHidden = not shown
    app.db.minimap.hide = not shown
    local icon = LibStub("LibDBIcon-1.0")
    if shown then icon:Show("QuestTargets") else icon:Hide("QuestTargets") end
end

local function relativePosition(frame)
    local x, y = frame:GetCenter()
    local px, py = UIParent:GetCenter()
    if not (x and y and px and py) then return end
    return {x=x-px, y=y-py}
end

function UI.StopMaster(app)
    local frame = UI.master
    if not frame or not frame.moving or not frame.pendingStop or InCombatLockdown() then return end
    frame:StopMovingOrSizing()
    frame.moving = false
    updateBarLock()
    frame.pendingStop = false
    local position = relativePosition(frame)
    if position then app.db.masterPosition = position end
end

-- Editor controls have no protected children or anchors to the secure button.
-- Only this ordinary frame is StartMoving'd in edit mode. Its position is
-- mirrored to the real button out of combat, leaving secure clicks untouched.
local function moveCursor(show)
    local edit = UI.masterMove
    if not edit or not SetCursor then return end
    if show then
        SetCursor("UI_MOVE_CURSOR")
        edit.ownsCursor = true
    elseif edit.ownsCursor then
        SetCursor(nil)
        edit.ownsCursor = false
    end
end

local function placeEditor(position)
    UI.masterMove:ClearAllPoints()
    UI.masterMove:SetPoint("CENTER", UIParent, "CENTER", position.x, position.y)
end

function UI.UpdateMasterMove(app)
    if not UI.masterMoveActive or InCombatLockdown() then return end
    local edit, master = UI.masterMove, UI.master
    local width = master.barWidth or master:GetWidth()
    local height = master.barHeight or master:GetHeight()
    if not (width and height) then return end
    local offsetX, offsetY = master.barOffsetX or 0, master.barOffsetY or 0
    edit:SetSize(math.max(380, math.max(360, width) + 2 * math.abs(offsetX) + 12),
        height + 2 * math.abs(offsetY) + 112)
    edit.outline:ClearAllPoints()
    edit.outline:SetPoint("CENTER", edit, "CENTER", offsetX, offsetY)
    edit.outline:SetSize(math.max(28, width + 8), math.max(28, height + 8))
    edit.grip:ClearAllPoints()
    edit.grip:SetPoint("BOTTOM", edit, "CENTER", offsetX, offsetY + height / 2 + 8)
    edit.toolbar:ClearAllPoints()
    edit.toolbar:SetPoint("TOP", edit, "CENTER", offsetX, offsetY - height / 2 - 8)
    edit.grip:SetText(L("masterMoveDrag"))
    edit.done:SetText(L("masterMoveDone"))
    edit.cancel:SetText(L("masterMoveCancel"))
    edit.reset:SetText(L("masterMoveReset"))
    -- The editor includes its controls in its clamped bounds. Mirror any
    -- clamping to the preview as well, so an edge-positioned button never
    -- becomes detached from its grip. Cancel still restores the original.
    local position = relativePosition(edit)
    if not position then return end
    placeMaster(position)
    if not edit.dragging then edit.released = position end
end

function UI.StartMasterMoveDrag(app)
    if not UI.masterMoveActive or InCombatLockdown() then return end
    local edit = UI.masterMove
    edit:StartMoving()
    edit.dragging = true
    moveCursor(true)
end

function UI.StopMasterMoveDrag(app)
    local edit = UI.masterMove
    if not edit or not edit.dragging then return end
    edit:StopMovingOrSizing()
    edit.dragging = false
    moveCursor(false)
    if not UI.masterMoveActive or InCombatLockdown() then return end
    edit.released = relativePosition(edit) or edit.released
    placeMaster(edit.released)
end

function UI.ApplyPendingMasterMove(app)
    if not UI.pendingMasterMove or InCombatLockdown() then return end
    local position = UI.pendingMasterMove
    UI.pendingMasterMove = nil
    placeMaster(position)
    app.db.masterPosition = position
end

function UI.EndMasterMove(app, accept)
    if not UI.masterMoveActive then return end
    local edit = UI.masterMove
    if InCombatLockdown() then
        -- Commit only the last released preview. Never read an unfinished
        -- mouse drag into SavedVariables, or move the secure button in combat.
        UI.pendingMasterMove = edit.released
        edit:StopMovingOrSizing()
        edit.dragging = false
    else
        UI.StopMasterMoveDrag(app)
        if accept then
            app.db.masterPosition = edit.released
            placeMaster(edit.released)
        else
            placeMaster(edit.original)
        end
    end
    UI.masterMoveActive = false
    updateBarLock()
    moveCursor(false)
    edit:Hide()
end

function UI.ResetMasterMove(app)
    if not UI.masterMoveActive or InCombatLockdown() then return end
    UI.StopMasterMoveDrag(app)
    local position = defaultMasterPosition()
    if not position then return end
    UI.masterMove.released = position
    placeEditor(position)
    placeMaster(position)
end

local function createMasterMove(app)
    local edit = CreateFrame("Frame", "QuestTargetsMasterMove", UIParent)
    UI.masterMove = edit
    edit:SetFrameStrata("DIALOG")
    edit:SetClampedToScreen(true)
    edit:SetMovable(true)
    edit:Hide()
    edit.outline = CreateFrame("Frame", nil, edit, "BackdropTemplate")
    edit.outline:SetPoint("CENTER", edit, "CENTER")
    edit.outline:SetBackdrop({edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", edgeSize=16})
    local function control(parent, width, callback)
        local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
        button:SetSize(width, 28)
        button:SetScript("OnClick", callback)
        return button
    end
    edit.grip = control(edit, 360, function() end)
    edit.grip:RegisterForDrag("LeftButton")
    edit.grip:SetScript("OnDragStart", function() UI.StartMasterMoveDrag(app) end)
    edit.grip:SetScript("OnDragStop", function() UI.StopMasterMoveDrag(app) end)
    edit.grip:SetScript("OnEnter", function()
        if UI.masterMoveActive and not InCombatLockdown() then moveCursor(true) end
    end)
    edit.grip:SetScript("OnLeave", function()
        if not edit.dragging then moveCursor(false) end
    end)
    edit.toolbar = CreateFrame("Frame", nil, edit)
    edit.toolbar:SetSize(360, 28)
    edit.done = control(edit.toolbar, 100, function() UI.EndMasterMove(app, true) end)
    edit.cancel = control(edit.toolbar, 100, function() UI.EndMasterMove(app, false) end)
    edit.reset = control(edit.toolbar, 152, function() UI.ResetMasterMove(app) end)
    edit.done:SetPoint("LEFT", edit.toolbar, "LEFT")
    edit.cancel:SetPoint("LEFT", edit.done, "RIGHT", 4, 0)
    edit.reset:SetPoint("LEFT", edit.cancel, "RIGHT", 4, 0)
    edit:SetScript("OnUpdate", function()
        if UI.masterMoveActive and edit.dragging and not InCombatLockdown() then
            local position = relativePosition(edit)
            if position then placeMaster(position) end
        end
    end)
    edit:SetScript("OnHide", function() UI.EndMasterMove(app, false); moveCursor(false) end)
    if UISpecialFrames then UISpecialFrames[#UISpecialFrames + 1] = "QuestTargetsMasterMove" end
end

function UI.CloseSettings()
    if SettingsPanel then
        if HideUIPanel then HideUIPanel(SettingsPanel)
        elseif SettingsPanel.Hide then SettingsPanel:Hide() end
    end
    if InterfaceOptionsFrame and HideUIPanel then HideUIPanel(InterfaceOptionsFrame) end
    if UI.settings then UI.settings:Hide() end
end

function UI.BeginMasterMove(app)
    if InCombatLockdown() then print(L("masterMoveCombat")); return false end
    if not app.db or not UI.master or UI.master.barWidth == 0 then
        print(L("masterMoveHidden")); return false
    end
    if UI.masterMoveActive then UI.CloseSettings(); return true end
    if UI.master.moving then UI.master.pendingStop = true; UI.StopMaster(app) end
    if not UI.masterMove then createMasterMove(app) end
    local edit = UI.masterMove
    local saved = app.db.masterPosition
    edit.original = UI.PositionOnScreen(saved) and {x=saved.x, y=saved.y} or defaultMasterPosition()
    if not edit.original then return false end
    edit.released = {x=edit.original.x, y=edit.original.y}
    placeEditor(edit.original)
    UI.masterMoveActive = true
    updateBarLock()
    UI.UpdateMasterMove(app)
    edit:Show()
    UI.CloseSettings()
    return true
end
