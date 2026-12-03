local addonName, NS = ...
local UI, L = NS.UI, NS.L
local Tutorial = {}
NS.Tutorial = Tutorial

local TEXTURE = "Interface\\AddOns\\" .. addonName .. "\\Textures\\TutorialMrrml"
local BUBBLE = "Interface\\AddOns\\" .. addonName .. "\\Textures\\TutorialBubble"
local INVITATION = "NEXT_INTRO_INVITATION"
local WIDTH, HEIGHT = 414, 244
local panel, app, step, steps, afterIntro, previousScroll
local invitation, acceptedApp
local markingMode
local initialRaidMarker, practiceRaidMarker
local finish, finishButton, createFinishButton

local function playerRaidMarker()
    local index = GetRaidTargetIndex and GetRaidTargetIndex("player")
    if NS.Core.Readable(index) and type(index) == "number" and index >= 1 and index <= 8 and index % 1 == 0 then
        return index
    end
end

local function finishMarkerMacro()
    local previous = initialRaidMarker and initialRaidMarker ~= practiceRaidMarker and ("!" .. initialRaidMarker) or "0"
    return "/tm [@player,nocombat] " .. previous
end

local function movePointer(self, elapsed)
    local target = self.target
    if not target or not target:IsVisible() then self:SetAlpha(0); return end
    local x, y = target:GetCenter()
    if not x or not y then return end
    self:SetAlpha(1)
    local scale = self.targetFrame:GetEffectiveScale() / UIParent:GetEffectiveScale()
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

local function render()
    local actions = steps[step]
    local text, secondary = L(actions.text), actions.secondary
    local offerMacro = step == "choose" and NS.MasterMacro.Available() and type(PickupMacro) == "function"
    local macroIndex = step == "macro" and NS.MasterMacro.OwnedIndex(app)
    if offerMacro then
        text = L("tutorialChooseMacro")
    elseif step == "macro" and not macroIndex then
        text = L(panel.macroError or "masterMacroFailed")
    elseif step == "markChoice" and not NS.Core.PingAvailable() then
        text, secondary = L("tutorialMarkChoiceOnly"), nil
    elseif step == "markPractice" then
        local _, bound = UI.MasterBindingText()
        local controls = app.db.hotkeysOnly and "tutorialMarkWithKey"
            or (bound and "tutorialMarkWithBoth" or "tutorialMarkWithButton")
        text = text .. "\n" .. L(controls)
    end
    panel.text:SetText(text)
    panel.title:SetShown(step == "welcome")
    local secureFinish = step == "farewell" and practiceRaidMarker
    panel.close:SetShown(step ~= "welcome" and step ~= "farewell" and not (step == "celebrate" and practiceRaidMarker))
    setButton(panel.primary, not secureFinish and actions.primary or nil, actions.advance)
    if secureFinish then
        finishButton:SetScale(panel:GetScale())
        finishButton:SetText(L("tutorialFinish"))
        finishButton:SetAttribute("macrotext1", finishMarkerMacro())
    end
    if finishButton then finishButton:SetShown(not not secureFinish) end
    setButton(panel.secondary, secondary, actions.alternate)
    setButton(panel.tertiary, offerMacro and "tutorialMacroChoice" or nil, actions.macro)
    panel.macro:SetShown(not not macroIndex)
    if macroIndex then
        local icon
        if GetMacroInfo then icon = select(2, GetMacroInfo(macroIndex)) end
        panel.macro:SetNormalTexture(icon or NS.MasterMacro.Icon)
    end
    local buttonY = step == "macro" and -68 or -46
    if actions.primary then
        panel.primary:ClearAllPoints()
        panel.primary:SetWidth(offerMacro and 126 or 140)
        panel.primary:SetPoint("CENTER", panel.bubble, "CENTER", offerMacro and -130 or secondary and -72 or 0, buttonY)
    end
    if secondary then
        panel.secondary:ClearAllPoints()
        panel.secondary:SetWidth(offerMacro and 126 or 140)
        panel.secondary:SetPoint("CENTER", panel.bubble, "CENTER", offerMacro and 0 or actions.primary and 72 or 0, buttonY)
    end
    if offerMacro then panel.primary:SetText(L("tutorialMacroMaster")) end
    local pointer = panel.pointer
    local row = (step == "practice" or step == "markPractice") and UI.rows and UI.rows[1]
    if row and row.entry and row.entry.tutorial then
        pointer.target, pointer.targetFrame = row.icon, row
    elseif step == "optional" and UI.master and UI.master:IsShown() then
        pointer.target, pointer.targetFrame = UI.master, UI.master
    else
        pointer.target, pointer.targetFrame = nil, nil
    end
    pointer:SetShown(pointer.target ~= nil)
    local bindingStep = step == "optional" or step == "bind"
    panel.key:SetShown(bindingStep)
    panel.keyGlow:SetShown(bindingStep)
    panel.keyGlow:SetBackdropBorderColor(1, 0.78, 0.24, panel.key.listening and 1 or 0.74)
    if bindingStep then
        local text, bound = UI.MasterBindingText()
        if not panel.key.listening then panel.key:SetText(text) end
        panel.primary:SetEnabled(bound and not panel.key.listening)
    else
        panel.primary:SetEnabled(true)
    end
end

local function showStep(nextStep)
    step = nextStep
    render()
end

local function clearPracticeQuest()
    app.tutorialQuest = nil
    app.tutorialMarkMacro = nil
    app.scrollOffset = previousScroll
    UI.Render(app)
end

local function continueLogin()
    local callback = afterIntro
    afterIntro = nil
    if callback then callback() end
end

finish = function(keepOpen)
    if InCombatLockdown() then return end
    UI.CancelBindingAssignment()
    if app.tutorialQuest or step == "celebrate" then
        if app.tutorialQuest then clearPracticeQuest() end
        if type(keepOpen) == "boolean" then app.db.hidden = not keepOpen end
        UI.RestorePosition(app.db)
        UI.frame:SetShown(not app.db.hidden)
        if type(keepOpen) == "boolean" then showStep("farewell"); return end
    end
    QuestTargetsNewsDB.onboarding = "done"
    step = nil
    markingMode = nil
    initialRaidMarker, practiceRaidMarker = nil, nil
    if finishButton then finishButton:Hide() end
    panel.pointer:Hide()
    panel:Hide()
    continueLogin()
end

local function showMasterButton()
    if InCombatLockdown() then return end
    app.db.hotkeysOnly, app.db.masterHidden = false, false
    app:Refresh(false)
    showStep("optional")
end

local function practice(hotkeysOnly)
    if InCombatLockdown() then return end
    UI.CancelBindingAssignment()
    if not UI.frame then app:Refresh() end
    if not UI.frame then return end
    if hotkeysOnly then
        local _, bound = UI.MasterBindingText()
        if not bound then return end
    end
    if hotkeysOnly ~= nil then
        app.db.hotkeysOnly = hotkeysOnly
        app.db.masterHidden = hotkeysOnly
    end
    previousScroll = app.scrollOffset
    app.scrollOffset = 0
    app.tutorialQuest = true
    UI.frame:ClearAllPoints()
    UI.frame:SetPoint("CENTER", UIParent, "CENTER", 365, 54)
    app:Refresh(false)
    UI.frame:Show()
    showStep("practice")
end

function Tutorial.PracticeClicked()
    if (step ~= "practice" and step ~= "markPractice") or InCombatLockdown() or not UnitIsUnit then return end
    local isPlayer = UnitIsUnit("target", "player")
    if not NS.Core.Readable(isPlayer) or not isPlayer then return end
    if step == "practice" then
        showStep("markChoice")
    else
        if markingMode == 2 then
            practiceRaidMarker = app.db.markerIcon
            if not finishButton then finishButton = createFinishButton() end
        end
        app.db.targetFeedback.master = markingMode
        app.db.targetFeedback.questList = markingMode
        clearPracticeQuest()
        NS.RestedXP.Sync(app)
        showStep("celebrate")
    end
end

local function practiceMark(mode)
    if InCombatLockdown() or (mode == 3 and not NS.Core.PingAvailable()) then return end
    markingMode = mode
    if mode == 2 then initialRaidMarker = playerRaidMarker() end
    local settings = {autoMark = mode == 2, autoPing = mode == 3, markerIcon = app.db.markerIcon}
    app.tutorialMarkMacro = "/target [nocombat] player" .. NS.Core.MarkerMacro(settings, true, true)
    UI.Render(app)
    showStep("markPractice")
end

function Tutorial.SkipPractice()
    if app and app.tutorialQuest then
        finish()
    elseif step == "celebrate" then
        finish(false)
    else
        return false
    end
    return true
end

steps = {
    welcome = {text="tutorialWelcome", primary="tutorialFinish", advance=function() showStep("choose") end},
    choose = {text="tutorialChoose", primary="tutorialButton", advance=showMasterButton,
        secondary="tutorialKeyOnly", alternate=function() showStep("bind") end,
        macro=function()
            local result = NS.MasterMacro.Toggle(app, true)
            panel.macroError = result ~= "masterMacroEnabled" and result or nil
            showStep("macro")
        end},
    macro = {text="tutorialMacroDrag", primary="tutorialContinue", advance=function() practice() end,
        secondary="tutorialBack", alternate=function() showStep("choose") end},
    optional = {text="tutorialOptional", primary="tutorialContinue", advance=function() practice(false) end,
        secondary="tutorialWithoutKey", alternate=function() practice(false) end},
    bind = {text="tutorialBind", primary="tutorialContinue", advance=function() practice(true) end,
        secondary="tutorialBack", alternate=function() showStep("choose") end},
    practice = {text="tutorialPractice", secondary="tutorialSkip", alternate=finish},
    markChoice = {text="tutorialMarkChoice", primary="feedbackRaidMarker", advance=function() practiceMark(2) end,
        secondary="feedbackPing", alternate=function() practiceMark(3) end},
    markPractice = {text="tutorialMarkPractice"},
    celebrate = {text="tutorialCelebrate", primary="tutorialKeepOpen", advance=function() finish(true) end,
        secondary="tutorialCloseList", alternate=function() finish(false) end},
    farewell = {text="tutorialFarewell", primary="tutorialFinish", advance=finish},
}

local function button(parent, width)
    local control = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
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
    title:SetText("Next! Intro")
    local text = window:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("CENTER", bubble, "CENTER", 0, 37)
    text:SetWidth(336)
    text:SetJustifyH("CENTER")
    text:SetTextColor(0.22, 0.10, 0.04)
    text:SetShadowColor(0, 0, 0, 0)
    window.text, window.bubble, window.mrrml, window.title = text, bubble, mrrml, title
    window.primary = button(window, 140)
    window.secondary = button(window, 140)
    window.tertiary = button(window, 126)
    window.tertiary:SetPoint("CENTER", bubble, "CENTER", 130, -46)
    local macro = CreateFrame("Button", nil, window)
    macro:SetSize(42, 42)
    macro:SetPoint("CENTER", bubble, "CENTER", 0, -13)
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
        UI.BeginMasterBinding(self, app, render)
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
    return window
end

createFinishButton = function()
    -- Keep the protected control independent so the speech bubble can still hide in combat.
    local control = CreateFrame("Button", nil, UIParent,
        "UIPanelButtonTemplate,SecureActionButtonTemplate,SecureHandlerStateTemplate")
    control:SetSize(140, 24)
    control:SetPoint("CENTER", UIParent, "CENTER", 0, -46)
    control:SetFrameStrata("DIALOG")
    control:SetFrameLevel(panel:GetFrameLevel() + 2)
    control:Hide()
    control:RegisterForClicks("LeftButtonUp")
    control:SetAttribute("useOnKeyDown", false)
    control:SetAttribute("type1", "macro")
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
    if not panel then panel = createPanel() end
    panel:SetScale(math.min(1, UIParent:GetWidth() / 900, UIParent:GetHeight() / 500))
    showStep("welcome")
    panel:Show()
end

function Tutorial.Open(activeApp)
    if InCombatLockdown() or step or invitation or acceptedApp or not activeApp.db then return end
    if not StaticPopupDialogs or not StaticPopup_Show then
        continueLogin()
        return
    end
    local choice = {}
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
            if data.accepted then
                if InCombatLockdown() then acceptedApp = activeApp
                else start(activeApp) end
            else
                QuestTargetsNewsDB.onboarding = "done"
                continueLogin()
            end
        end,
    }
    if not StaticPopup_Show(INVITATION, nil, nil, choice) then
        invitation = nil
        continueLogin()
    end
end

function Tutorial.OnLogin(activeApp, callback)
    if QuestTargetsNewsDB.onboarding == "done" then callback(); return end
    afterIntro = callback
    C_Timer.After(0.35, function()
        if afterIntro then Tutorial.Open(activeApp) end
    end)
end

function Tutorial.OnCombat()
    if step then
        panel.pointer:Hide()
        panel:Hide()
    end
end

function Tutorial.OnRegen(activeApp)
    if step then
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
