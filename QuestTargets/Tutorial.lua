local addonName, NS = ...
local UI, L = NS.UI, NS.L
local Tutorial = {}
local Pad = NS.Gamepad
local pad, padInput, capturePad
NS.Tutorial = Tutorial

local TEXTURE = "Interface\\AddOns\\" .. addonName .. "\\Textures\\TutorialMrrml"
local BUBBLE = "Interface\\AddOns\\" .. addonName .. "\\Textures\\TutorialBubble"
local INVITATION = "NEXT_INTRO_INVITATION"
local WIDTH, HEIGHT = 414, 244
local panel, app, step, steps, afterIntro
local invitation, acceptedApp
local markingMode, pendingSelfTarget
local initialRaidMarker, practiceRaidMarker
local finish, finishButton, createFinishButton

local function playerRaidMarker()
    local index = GetRaidTargetIndex and GetRaidTargetIndex("player")
    if NS.Core.Readable(index) and type(index) == "number" and index >= 1 and index <= 8 and index % 1 == 0 then
        return index
    end
end

local function finishMarkerMacro()
    local previous = initialRaidMarker and ("!" .. initialRaidMarker) or "0"
    return "/tm [@player,nocombat] " .. previous
end

local function movePointer(self, elapsed)
    local target = self.target
    if not target or not target:IsVisible() then self:SetAlpha(0); return end
    local x, y = target:GetCenter()
    if not x or not y then return end
    self:SetAlpha(1)
    local scale = target:GetEffectiveScale() / UIParent:GetEffectiveScale()
    x, y = x * scale, y * scale
    local side = x + 60 < UIParent:GetWidth() and 1 or -1
    local vertical = y > 60 and -1 or 1
    if self.side ~= side or self.vertical ~= vertical then
        local left, top = side == 1 and 0 or 1, vertical == -1 and 0 or 1
        self.hand:SetTexCoord(left, 1 - left, top, 1 - top)
        self.side, self.vertical = side, vertical
    end
    self.bounce = (self.bounce + elapsed * 3.4) % math.pi
    local jump = math.sin(self.bounce) * 12
    self:ClearAllPoints()
    self:SetPoint("CENTER", UIParent, "BOTTOMLEFT",
        x + side * (target:GetWidth() * scale * 0.42 + 12 + jump * 0.45),
        y + vertical * (target:GetHeight() * scale * 0.42 + 9 + jump))
end

function Tutorial.Initialize(existingCharacter)
    if type(QuestTargetsNewsDB) ~= "table" then QuestTargetsNewsDB = {} end
    local news = QuestTargetsNewsDB
    if not news.onboarding then
        news.onboarding = (existingCharacter or news.seenVersion) and "done" or "pending"
    end
end

local function setButton(button, label, action)
    button:SetShown(label ~= nil)
    if label then
        button:SetText(L(label))
        button:SetScript("OnClick", action)
    end
end

-- Keep the speech bubble clear of the quest rows and of whichever arrow the
-- player is about to click, including a picker opened at the mouse cursor.
local function positionDialog(target)
    local offset = 0
    if target and target:IsVisible() then
        local x, y = target:GetCenter()
        if x and y then
            local ratio = target:GetEffectiveScale() / UIParent:GetEffectiveScale()
            local halfW, halfH = UIParent:GetWidth() / 2, UIParent:GetHeight() / 2
            local scale = panel:GetScale()
            x, y = x * ratio - halfW, y * ratio - halfH
            local gap = (HEIGHT / 2 + 10) * scale + target:GetHeight() * ratio / 2
            if math.abs(x) < (WIDTH / 2 + 20) * scale + target:GetWidth() * ratio / 2 and math.abs(y) < gap then
                local limit = math.max(0, halfH - (HEIGHT / 2 + 5) * scale)
                offset = math.max(-limit, math.min(limit, y + (y <= 0 and gap or -gap))) / scale
            end
        end
    end
    if panel.dialogOffset ~= offset then
        panel.dialogOffset = offset
        panel:ClearAllPoints()
        panel:SetPoint("CENTER", UIParent, "CENTER", 0, offset)
    end
end

local function guidance()
    local route = app.tutorialPickerRoute
    local picker = NS.TargetPicker.frame
    local open = app.tutorialPicker and picker and picker:IsShown()
    if pad then
        panel.pointer:Hide()
        positionDialog(open and picker or nil)
        return
    end
    local target
    if step == "optional" then
        target = UI.master
    elseif step == "openPicker" or step == "macro" or (step == "markPractice" and not open) then
        target = NS.PickerLaunchers.TutorialArrow(app, route)
    elseif open and (step == "practice" or step == "markPractice") then
        target = picker.rows[1]
    end
    if step == "macro" then
        panel.primary:SetEnabled(target ~= nil)
        target = nil -- let the player drag the macro before pointing at its arrow
    end
    panel.pointer.target = target
    panel.pointer:SetShown(target ~= nil)
    positionDialog(open and picker or target)
end

local function padPrompt(text)
    if pad.error then return pad.error end
    if step == "padConfirm" then return pad.plan.message end
    if step == "padMacroConfirm" then
        return L("padMacroAlias"):format(Pad.Icon(pad.plan.key), Pad.Icon(pad.plan.slotKey))
    end
    if step == "padMacro" then return text:format(Pad.SlotHint()) end
    if step == "padPickerBind" then return text:format(Pad.Icon(pad.trigger)) end
    if step == "padBind" then
        return text:format(Pad.Icon("PADLSHOULDER+PAD1"))
    end
    if step == "pickerOffer" then return "Next!  " .. pad.actionIcon .. "\n" .. text end
    if step == "openPicker" then return L("tutorialPickerPress"):format(Pad.Icon(pad.picker)) end
    if step == "practice" then
        return L("padPractice"):format(Pad.Icon("PADDUP") .. Pad.Icon("PADDDOWN"), Pad.Icon("PAD1"))
    end
    if step == "markPractice" then return L("tutorialMarkPractice") .. "\n" .. L("padTest"):format(pad.actionIcon) end
    return text
end

local function render()
    if not step or InCombatLockdown() then return end
    local actions = steps[step]
    local text, secondary = L(actions.text), actions.secondary
    local offerMacro = step == "choose" and NS.MasterMacro.Available() and type(PickupMacro) == "function"
    local macroStep = step == "macro" or step == "padMacro" or step == "padMacroConfirm"
    local macroIndex = macroStep and NS.MasterMacro.OwnedIndex(app)
    if offerMacro then
        text = L("tutorialChooseMacro")
    elseif step == "macro" and not macroIndex then
        text = L(panel.macroError or "masterMacroFailed")
    elseif step == "openPicker" then
        if app.tutorialPickerRoute == "key" then
            text = L("tutorialPickerPress"):format(UI.TutorialBindingText("picker"))
        else
            text = L(app.tutorialPickerRoute == "macro" and "tutorialPickerMacro" or "tutorialPickerMaster")
        end
    elseif step == "markChoice" and not NS.Core.PingAvailable() then
        text, secondary = L("tutorialMarkChoiceOnly"), nil
    elseif step == "markPractice" then
        local _, bound = UI.TutorialBindingText()
        local controls = not app.tutorialPicker and "tutorialMarkKeyOnly"
            or app.tutorialPickerRoute == "macro" and "tutorialMarkWithMacro"
            or app.db.hotkeysOnly and "tutorialMarkWithKey"
            or (bound and "tutorialMarkWithBoth" or "tutorialMarkWithButton")
        text = text .. "\n" .. L(controls)
    end
    if pad then
        text = padPrompt(text)
        if step == "markPractice" then secondary = "tutorialSkip" end
        if step == "practice" then secondary = nil end
    end
    panel.text:SetText(text)
    panel.title:SetText("Next! · " .. L("introSettings"))
    panel.title:SetShown(step == "welcome")
    local secureFinish = step == "farewell" and practiceRaidMarker
    panel.close:SetShown(step ~= "welcome" and step ~= "farewell")
    setButton(panel.primary, not secureFinish and actions.primary or nil, actions.advance)
    if secureFinish then
        finishButton:SetScale(panel:GetScale())
        finishButton:SetText(pad and Pad.Label("PAD1", L("tutorialFinish")) or L("tutorialFinish"))
        finishButton:SetAttribute("macrotext1", finishMarkerMacro())
        if pad then SetOverrideBindingClick(finishButton, true, "PAD1", "QuestTargetsTutorialFinish", "LeftButton") end
    end
    if finishButton then finishButton:SetShown(not not secureFinish) end
    setButton(panel.secondary, secondary, actions.alternate or (pad and step == "markPractice" and finish or nil))
    setButton(panel.tertiary, offerMacro and "tutorialMacroChoice" or nil, actions.macro)
    if pad then
        local practiceKey = step == "openPicker" and pad.picker or step == "markPractice" and pad.trigger
        local capture = step == "padBind" or step == "padMacro" or step == "padPickerBind"
        if actions.primary and not secureFinish then panel.primary:SetText(Pad.Label("PAD1", L(actions.primary))) end
        if secondary then
            local key = (practiceKey or capture) and "PADBACK" or "PAD2"
            local label = step == "padChoose" and MACRO or L(secondary)
            if not practiceKey or Pad.CanSkip(practiceKey) then panel.secondary:SetText(Pad.Label(key, label)) end
        end
        if practiceKey or secureFinish or step == "practice" then
            Pad.Listen(nil, step, nil, practiceKey)
        else
            Pad.Listen(padInput, step, (step == "padBind" or step == "padPickerBind") and capturePad or nil)
        end
    end
    panel.macro:SetShown(not not macroIndex)
    if macroIndex then
        local icon
        if GetMacroInfo then icon = select(2, GetMacroInfo(macroIndex)) end
        panel.macro:ClearAllPoints()
        panel.macro:SetPoint("CENTER", panel.bubble, "CENTER", 0, pad and -21 or -13)
        panel.macro:SetNormalTexture(icon or NS.MasterMacro.Icon)
    end
    local buttonY = macroStep and -68 or -46
    if actions.primary then
        panel.primary:ClearAllPoints()
        panel.primary:SetWidth(pad and 174 or offerMacro and 126 or 140)
        panel.primary:SetPoint("CENTER", panel.bubble, "CENTER", offerMacro and -130 or secondary and (pad and -89 or -72) or 0, buttonY)
    end
    if secondary then
        panel.secondary:ClearAllPoints()
        panel.secondary:SetWidth(pad and 174 or offerMacro and 126 or 140)
        panel.secondary:SetPoint("CENTER", panel.bubble, "CENTER", offerMacro and 0 or actions.primary and (pad and 89 or 72) or 0, buttonY)
    end
    if offerMacro then panel.primary:SetText(L("tutorialMacroMaster")) end
    local bindingStep = step == "optional" or step == "bind" or step == "pickerBind"
    panel.key:SetShown(bindingStep)
    panel.keyGlow:SetShown(bindingStep)
    panel.keyGlow:SetBackdropBorderColor(1, 0.78, 0.24, panel.key.listening and 1 or 0.74)
    if bindingStep then
        local text, bound = UI.TutorialBindingText(step == "pickerBind" and "picker" or nil)
        if not panel.key.listening then panel.key:SetText(text) end
        panel.primary:SetEnabled(bound and not panel.key.listening)
    else
        panel.primary:SetEnabled(true)
    end
    guidance()
end

local function showStep(nextStep)
    pendingSelfTarget = nil
    if pad then pad.error = nil end
    step = nextStep
    render()
end

local function endPractice()
    local wasDemo = app.tutorialPicker
    local route = app.tutorialPickerRoute
    app.tutorialPicker, app.tutorialMarkMacro, app.tutorialPickerRoute = nil, nil, nil
    pendingSelfTarget = nil
    local picker = NS.TargetPicker.frame
    if wasDemo and picker then
        picker:Hide()
        if picker.tutorial then NS.TargetPicker.RefreshTutorial(app) end
    end
    if route == "master" then
        NS.PickerLaunchers.SyncMaster(app, UI.TargetBarEnabled(app) and not app.db.masterHidden)
    elseif route == "macro" then
        NS.PickerLaunchers.Sync(app)
    end
end

local function restoreBarBeforeChoice(activeApp)
    if activeApp.tutorialBarHidden then
        activeApp.tutorialBarHidden = nil
        if UI.master then activeApp:Refresh(false) end
    end
end

local function continueLogin()
    local callback = afterIntro
    afterIntro = nil
    if callback then callback() end
end

finish = function()
    if InCombatLockdown() then return end
    Pad.Listen(nil)
    if pad and finishButton then ClearOverrideBindings(finishButton) end
    pad = nil
    UI.CancelBindingAssignment()
    endPractice()
    restoreBarBeforeChoice(app)
    QuestTargetsNewsDB.onboarding = "done"
    step, markingMode = nil, nil
    initialRaidMarker, practiceRaidMarker = nil, nil
    if finishButton then finishButton:Hide() end
    panel.pointer:Hide()
    panel:Hide()
    continueLogin()
end

local function showMasterButton()
    if InCombatLockdown() then return end
    app.tutorialBarHidden, app.db.hotkeysOnly = nil, false
    UI.SetTargetBarButtons(app.db, true)
    app.tutorialPickerRoute = "master"
    app:Refresh(false)
    showStep("optional")
end

local function beginPicker()
    if InCombatLockdown() then return end
    if app.tutorialPickerRoute == "macro" then
        if not NS.PickerLaunchers.TutorialArrow(app, "macro") then return end
        UI.SetTargetBarButtons(app.db, false)
        app.tutorialBarHidden = nil
        app:Refresh(false)
    end
    UI.CancelBindingAssignment()
    local picker = NS.TargetPicker.frame
    if picker and picker:IsShown() then picker:Hide() end
    app.tutorialPicker = true
    NS.TargetPicker.RefreshTutorial(app)
    showStep("openPicker")
end

function Tutorial.PickerVisibilityChanged(shown)
    if not app or not app.tutorialPicker or InCombatLockdown() then return end
    if step == "openPicker" or step == "practice" then
        showStep(shown and "practice" or "openPicker")
    elseif step == "markPractice" or step == "markChoice" or step == "caught" then
        guidance()
    end
end

local function confirmPractice()
    if not pendingSelfTarget or InCombatLockdown() or not UnitIsUnit then return end
    local isPlayer = UnitIsUnit("target", "player")
    if not NS.Core.Readable(isPlayer) or not isPlayer then return end
    if step == "practice" then
        showStep("caught")
        if pad then NS.TargetPicker.frame:Hide() end
    elseif step == "markPractice" then
        if markingMode == 2 then
            practiceRaidMarker = app.db.markerIcon
            if not finishButton then finishButton = createFinishButton() end
        end
        app.db.targetFeedback.master = markingMode
        app.db.targetFeedback.questList = markingMode
        endPractice()
        NS.TargetActions.Sync(app)
        showStep("farewell")
    end
end

function Tutorial.PracticeClicked()
    if (step ~= "practice" and step ~= "markPractice") or InCombatLockdown() then return end
    local attempt = {}
    pendingSelfTarget = attempt
    confirmPractice()
    if pendingSelfTarget == attempt then
        C_Timer.After(0.35, function()
            if pendingSelfTarget == attempt then pendingSelfTarget = nil end
        end)
    end
end

Tutorial.TargetChanged = confirmPractice

local function practiceMark(mode)
    if InCombatLockdown() or (mode == 3 and not NS.Core.PingAvailable()) then return end
    markingMode = mode
    if mode == 2 then initialRaidMarker = playerRaidMarker() end
    local settings = {autoMark = mode == 2, autoPing = mode == 3, markerIcon = app.db.markerIcon}
    app.tutorialMarkMacro = "/target [nocombat] player" .. NS.Core.MarkerMacro(settings, true, true)
    if app.tutorialPicker then NS.TargetPicker.RefreshTutorial(app) end
    showStep("markPractice")
end

local function padFailure(key, button)
    pad.error = L(key or "padSlotUnavailable"):format(Pad.Icon(button))
    render()
end

local function padReady(key)
    pad.trigger = key
    pad.actionIcon = Pad.Icon(key)
    app.tutorialBarHidden = nil
    app.db.hotkeysOnly, app.db.masterHidden = true, true
    app.tutorialPickerRoute = "key"
    app:Refresh(false)
    showStep("pickerOffer")
end

local function acceptPlan()
    local plan = pad.plan
    pad.plan = nil
    local ok, err = UI.ApplyPadBinding(app, plan)
    if not ok then
        step = plan.focused and "padPickerBind" or "padBind"
        padFailure(err, plan.key)
    elseif plan.focused then
        pad.picker = plan.key
        beginPicker()
    else
        padReady(plan.key)
    end
end

local function placeMacro(plan)
    pad.plan = nil
    local ok, err = Pad.PlaceMacro(app, plan)
    if ok then
        pad.slotKey = plan.slotKey
        padReady(plan.key)
        return
    end
    step = "padMacro"
    padFailure(err, plan.key)
end

capturePad = function(key)
    local chord = Pad.Chord(key)
    if step == "padMacro" then
        local plan, err = Pad.PlanMacro(app, chord)
        if not plan then padFailure(err, chord)
        elseif plan.slotKey then
            pad.plan = plan
            showStep("padMacroConfirm")
        else placeMacro(plan) end
        return
    end
    if step == "padPickerBind" and (chord == pad.trigger or chord == pad.slotKey) then
        padFailure("padPickerBind", chord)
        return
    end
    local plan, err = UI.PlanPadBinding(chord, step == "padPickerBind" and "picker" or nil)
    if not plan then padFailure(err, chord); return end
    pad.plan = plan
    if plan.message then showStep("padConfirm") else acceptPlan() end
end

padInput = function(self, key)
    if not pad or not step or InCombatLockdown() then return true end
    if step == "padMacro" and (key == "PADFORWARD" or key == "PADBACK") and Pad.ActionIndex(key) then
        capturePad(key)
        return false
    end
    if key == "PADFORWARD" then return true end
    local actions = steps[step]
    if key == "PADBACK" then
        if actions.secondary == "tutorialBack" then actions.alternate() else finish() end
    elseif step == "padMacro" or step == "padBind" or step == "padPickerBind" then
        if Pad.Modifier(key) then return step == "padMacro" and Pad.BarModifier(key) end
        if key:match("^PAD") then capturePad(key) end
    elseif key == "PAD1" and actions.advance then
        actions.advance()
    elseif key == "PAD2" and actions.alternate and panel.secondary:IsShown() then
        actions.alternate()
    else
        return true
    end
    return false
end

local function padBack()
    pad.plan, pad.slotKey = nil, nil
    showStep("padChoose")
end

steps = {
    padInvite = {text="tutorialInvite", primary="tutorialYes", advance=function() showStep("welcome") end,
        secondary="tutorialNo", alternate=finish},
    welcome = {text="tutorialWelcome", primary="tutorialFinish", advance=function() showStep(pad and "padChoose" or "choose") end},
    padChoose = {text="tutorialChoose", primary="tutorialKeyOnly", advance=function() showStep("padBind") end,
        secondary="tutorialMacroChoice", alternate=function()
            local result = NS.MasterMacro.Toggle(app, true)
            showStep("padMacro")
            if result ~= "masterMacroEnabled" then padFailure(result, "PAD2") end
        end},
    padBind = {text="padBind", secondary="tutorialBack", alternate=padBack},
    padMacro = {text="padSlot", secondary="tutorialBack", alternate=padBack},
    padMacroConfirm = {text="bindingReplace", primary="tutorialContinue", advance=function()
            local plan = pad.plan
            placeMacro(plan)
        end,
        secondary="tutorialBack", alternate=function() pad.plan = nil; showStep("padMacro") end},
    padPickerBind = {text="padPickerBind", secondary="tutorialBack", alternate=function() showStep("pickerOffer") end},
    padConfirm = {text="bindingReplace", primary="bindingReplace", advance=acceptPlan,
        secondary="tutorialBack", alternate=function()
            local previous = pad.plan.focused and "padPickerBind" or "padBind"
            pad.plan = nil
            showStep(previous)
        end},
    choose = {text="tutorialChoose", primary="tutorialButton", advance=showMasterButton,
        secondary="tutorialKeyOnly", alternate=function() showStep("bind") end,
        macro=function()
            local result = NS.MasterMacro.Toggle(app, true)
            panel.macroError = result ~= "masterMacroEnabled" and result or nil
            app.tutorialPickerRoute = "macro"
            NS.PickerLaunchers.Sync(app)
            showStep("macro")
        end},
    macro = {text="tutorialMacroDrag", primary="tutorialContinue", advance=beginPicker,
        secondary="tutorialBack", alternate=function() endPractice(); showStep("choose") end},
    optional = {text="tutorialOptional", primary="tutorialContinue", advance=beginPicker,
        secondary="tutorialWithoutKey", alternate=beginPicker},
    bind = {text="tutorialBind", primary="tutorialContinue", advance=function()
            local _, bound = UI.TutorialBindingText()
            if not bound or InCombatLockdown() then return end
            app.tutorialBarHidden = nil
            app.db.hotkeysOnly, app.db.masterHidden = true, true
            app.tutorialPickerRoute = "key"
            app:Refresh(false)
            showStep("pickerOffer")
        end, secondary="tutorialBack", alternate=function() showStep("choose") end},
    pickerOffer = {text="tutorialPickerOffer", primary="tutorialYes", advance=function() showStep(pad and "padPickerBind" or "pickerBind") end,
        secondary="tutorialNo", alternate=function() showStep("markChoice") end},
    pickerBind = {text="tutorialPickerBind", primary="tutorialContinue", advance=beginPicker,
        secondary="tutorialBack", alternate=function() UI.CancelBindingAssignment(); showStep("pickerOffer") end},
    openPicker = {text="pickerTitle", secondary="tutorialSkip", alternate=finish},
    practice = {text="tutorialPickerPractice", secondary="tutorialSkip", alternate=finish},
    caught = {text="tutorialCaught", primary="tutorialContinue", advance=function() showStep("markChoice") end},
    markChoice = {text="tutorialMarkChoice", primary="feedbackRaidMarker", advance=function() practiceMark(2) end,
        secondary="feedbackPing", alternate=function() practiceMark(3) end},
    markPractice = {text="tutorialMarkPractice"},
    farewell = {text="tutorialFarewell", primary="tutorialFinish", advance=finish},
}

local function button(parent, width, name)
    local control = CreateFrame("Button", name, parent, "UIPanelButtonTemplate")
    control:SetSize(width, 24)
    return control
end

local function createPanel()
    local window = CreateFrame("Frame", "QuestTargetsTutorial", UIParent)
    window:SetSize(WIDTH, HEIGHT)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    local bubble = window:CreateTexture(nil, "ARTWORK")
    bubble:SetTexture(BUBBLE)
    bubble:SetPoint("CENTER")
    bubble:SetSize(WIDTH, HEIGHT)
    local mrrml = window:CreateTexture(nil, "ARTWORK")
    mrrml:SetTexture(TEXTURE)
    mrrml:SetTexCoord(0.5, 0, 0, 1)
    mrrml:SetSize(112, 138)
    mrrml:SetPoint("RIGHT", bubble, "BOTTOMLEFT", 26, -17)
    local title = window:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("BOTTOM", bubble, "TOP", 0, 9)
    local text = window:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("CENTER", bubble, "CENTER", 0, 37)
    text:SetWidth(336)
    text:SetJustifyH("CENTER")
    text:SetTextColor(0.22, 0.10, 0.04)
    text:SetShadowColor(0, 0, 0, 0)
    window.text, window.bubble, window.mrrml, window.title = text, bubble, mrrml, title
    window.primary = button(window, 140)
    window.secondary = button(window, 140, "QuestTargetsTutorialSkip")
    window.tertiary = button(window, 126)
    window.tertiary:SetPoint("CENTER", bubble, "CENTER", 130, -46)
    local macro = CreateFrame("Button", nil, window)
    macro:SetSize(42, 42)
    macro:EnableMouse(true)
    macro:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    macro:RegisterForDrag("LeftButton")
    macro:SetScript("OnDragStart", function()
        if InCombatLockdown() or (GetCursorInfo and GetCursorInfo()) then return end
        local index = NS.MasterMacro.OwnedIndex(app)
        if index and PickupMacro then PickupMacro(index) end
    end)
    local macroName = macro:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    macroName:SetPoint("BOTTOM", macro, "BOTTOM", 0, 2)
    macroName:SetText("Next!")
    window.macro = macro
    window.key = button(window, 166)
    window.key:SetPoint("CENTER", bubble, "CENTER", 0, -13)
    window.key:SetScript("OnClick", function(self)
        UI.BeginTutorialBinding(self, app, step == "pickerBind" and "picker" or nil, render)
        render()
    end)
    local glow = CreateFrame("Frame", nil, window.key, "BackdropTemplate")
    glow:SetPoint("TOPLEFT", -3, 3)
    glow:SetPoint("BOTTOMRIGHT", 3, -3)
    glow:EnableMouse(false)
    glow:SetBackdrop({edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", edgeSize=10})
    window.keyGlow = glow
    local close = CreateFrame("Button", nil, window, "UIPanelCloseButtonNoScripts")
    close:SetSize(20, 20)
    close:SetPoint("LEFT", bubble, "TOPRIGHT", -10, -14)
    close:SetScript("OnClick", finish)
    window.close = close
    local pointer = CreateFrame("Frame", nil, UIParent)
    pointer:SetSize(36, 36)
    pointer:SetFrameStrata("TOOLTIP")
    pointer:EnableMouse(false)
    pointer.bounce = 0
    local hand = pointer:CreateTexture(nil, "ARTWORK")
    hand:SetAllPoints(pointer)
    hand:SetTexture("Interface\\Cursor\\Point")
    pointer.hand = hand
    pointer:SetScript("OnUpdate", movePointer)
    pointer:Hide()
    window.pointer = pointer
    local elapsed = 0
    window:SetScript("OnUpdate", function(_, delta)
        elapsed = elapsed + delta
        if elapsed < 0.2 or InCombatLockdown() then return end
        elapsed = 0
        if step == "macro" or step == "openPicker" or step == "practice" or step == "markPractice" then guidance() end
    end)
    return window
end

createFinishButton = function()
    -- Keep the protected control independent so the speech bubble can still hide in combat.
    local control = CreateFrame("Button", "QuestTargetsTutorialFinish", UIParent,
        "UIPanelButtonTemplate,SecureActionButtonTemplate,SecureHandlerStateTemplate")
    control:SetSize(140, 24)
    control:SetPoint("CENTER", UIParent, "CENTER", 0, -46)
    control:SetFrameStrata("DIALOG")
    control:SetFrameLevel(panel:GetFrameLevel() + 2)
    control:Hide()
    control:RegisterForClicks("LeftButtonUp")
    control:SetAttribute("useOnKeyDown", false)
    control:SetAttribute("type1", "macro")
    if Pad.Forever() and SecureHandlerWrapScript then
        SecureHandlerWrapScript(control, "OnHide", control, [[self:ClearBindings()]])
    end
    control:SetAttribute("_onstate-combat", "if newstate == 'combat' then self:Hide() end")
    RegisterStateDriver(control, "combat", "[combat] combat; peace")
    control:SetScript("PreClick", function(self)
        if InCombatLockdown() then return end
        local current = playerRaidMarker()
        -- An unavailable index must not suppress cleanup. Keep a different icon that was set later.
        local clearPracticeMarker = practiceRaidMarker and (not current or current == practiceRaidMarker)
        self:SetAttribute("macrotext1", clearPracticeMarker and finishMarkerMacro() or nil)
    end)
    control:SetScript("PostClick", function() finish() end)
    return control
end

local function start(activeApp)
    app = activeApp
    pad = Pad.Enabled() and {} or nil
    if not panel then panel = createPanel() end
    panel:SetScale(math.min(1, UIParent:GetWidth() / 900, UIParent:GetHeight() / 500))
    showStep(pad and "padInvite" or "welcome")
    panel:Show()
end

function Tutorial.Open(activeApp)
    if InCombatLockdown() or step or invitation or acceptedApp or not activeApp.db then return end
    if NS.ConnectWelcome then NS.ConnectWelcome.Suspend() end
    -- Forever's StaticPopupGamepad inserts its own prompts and changes the
    -- protected input stack. Keep the entire pad flow on our own frame.
    if Pad.Enabled() then
        if not activeApp.tutorialBarHidden then
            activeApp.tutorialBarHidden = true
            activeApp:Refresh(false)
        end
        start(activeApp)
        return
    end
    if not StaticPopupDialogs or not StaticPopup_Show then
        restoreBarBeforeChoice(activeApp)
        continueLogin()
        return
    end
    local choice = {app=activeApp}
    invitation = choice
    StaticPopupDialogs[INVITATION] = {
        text = "|cffffd100Next!|r\n\n" .. L("tutorialInvite"),
        button1 = L("tutorialYes"),
        button2 = L("tutorialNo"),
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        OnAccept = function(_, data) data.accepted = true end,
        OnHide = function(_, data)
            if invitation ~= data then return end
            invitation = nil
            Pad.Listen(nil)
            if data.accepted then
                if InCombatLockdown() then acceptedApp = activeApp
                else start(activeApp) end
            else
                restoreBarBeforeChoice(activeApp)
                QuestTargetsNewsDB.onboarding = "done"
                continueLogin()
            end
        end,
    }
    if StaticPopup_Show(INVITATION, nil, nil, choice) then
        if not activeApp.tutorialBarHidden then
            activeApp.tutorialBarHidden = true
            activeApp:Refresh(false)
        end
    else
        invitation = nil
        restoreBarBeforeChoice(activeApp)
        continueLogin()
    end
end

function Tutorial.IsActive()
    return not not (afterIntro or invitation or acceptedApp or step)
end

function Tutorial.OnLogin(activeApp, callback)
    if QuestTargetsNewsDB.onboarding == "done" then callback(); return end
    -- The first refresh can run before the delayed invitation opens.
    activeApp.tutorialBarHidden = true
    afterIntro = callback
    C_Timer.After(0.35, function()
        if activeApp.loggedIn and afterIntro then Tutorial.Open(activeApp) end
    end)
end

function Tutorial.InputChanged()
    if InCombatLockdown() or (not invitation and not step) then return end
    local active = Pad.Enabled()
    if invitation then
        if active then
            local owner = invitation.app
            invitation = nil
            Pad.Listen(nil)
            StaticPopup_Hide(INVITATION)
            Tutorial.Open(owner)
        end
        return
    end
    if step == "padInvite" and not active then
        Pad.Listen(nil)
        panel:Hide()
        step, pad = nil, nil
        Tutorial.Open(app)
        return
    end
    if (pad ~= nil) ~= active then
        UI.CancelBindingAssignment()
        Pad.Listen(nil)
        if pad and finishButton then ClearOverrideBindings(finishButton) end
        pad = active and {} or nil
        if step ~= "welcome" and step ~= "farewell" then
            endPractice()
            step = active and "padChoose" or "choose"
        end
    end
    render()
end

function Tutorial.OnCombat()
    pendingSelfTarget = nil
    Pad.Listen(nil)
    if pad and pad.plan then
        step = step == "padMacroConfirm" and "padMacro" or pad.plan.focused and "padPickerBind" or "padBind"
        pad.plan = nil
    end
    if step then
        panel.pointer:Hide()
        panel:Hide()
    end
end

function Tutorial.OnRegen(activeApp)
    if invitation then Tutorial.InputChanged(); return end
    if step and (pad ~= nil) ~= Pad.Enabled() then Tutorial.InputChanged() end
    if step then
        if app.tutorialPicker then
            local picker = NS.TargetPicker.frame
            if picker then
                Tutorial.PickerVisibilityChanged(picker:IsShown())
            else
                endPractice()
                step = pad and "padChoose" or "choose"
            end
        end
        render()
        panel:Show()
    elseif acceptedApp then
        local approved = acceptedApp
        acceptedApp = nil
        start(approved)
    elseif afterIntro then
        Tutorial.Open(activeApp)
    end
end

function Tutorial.RefreshLanguage()
    if step then render() end
end
