local addonName, NS = ...
local UI, L, Core, Pad = NS.UI, NS.L, NS.Core, NS.Gamepad
local Tutorial = {}
NS.Tutorial = Tutorial

local ROOT = "Interface\\AddOns\\" .. addonName .. "\\"
local TEXTURE, BUBBLE = ROOT .. "Textures\\TutorialMrrml", ROOT .. "Textures\\TutorialBubble"
local INVITATION = "NEXT_INTRO_INVITATION"
local panel, app, step, session, afterIntro, invitation, acceptedApp, menuPaused
local finishButton, initialRaidMarker, practiceRaidMarker
local render, showStep, finish, padInput, capturePad, createFinishButton
local onBack
local compact = {trial=true, selfTest=true, markPractice=true, openPicker=true, practice=true}
local captures = {padBind=true, padMacro=true, padPickerBind=true}
local poses = {padInvite=0, hub=0, trial=2, selfTest=2, practice=2, markPractice=2,
    ready=3, caught=3, miss=4, demo=4, markApply=5}

local function playerRaidMarker()
    local index = GetRaidTargetIndex and GetRaidTargetIndex("player")
    if Core.Readable(index) and type(index) == "number" and index >= 1 and index <= 8 and index % 1 == 0 then
        return index
    end
end

local function finishMarkerMacro()
    return "/tm [@player,nocombat] " .. (initialRaidMarker and ("!" .. initialRaidMarker) or "0")
end

function Tutorial.Initialize(existingCharacter)
    if type(QuestTargetsNewsDB) ~= "table" then QuestTargetsNewsDB = {} end
    local news = QuestTargetsNewsDB
    if not news.onboarding then
        news.onboarding = (existingCharacter or news.seenVersion) and "done" or "pending"
    end
end

local function playCue(name)
    if QuestTargetsNewsDB.introSound and type(PlaySoundFile) == "function" then
        PlaySoundFile(ROOT .. "Sounds\\" .. name .. ".ogg", "SFX")
    end
end

-- Six square cells on a 4 x 2 texture. Leave the last column unused.
local function pose(index, texture)
    local x, y = index % 3 / 4, math.floor(index / 3) / 2
    texture = texture or panel.mrrml
    texture:SetTexCoord(x, x + 0.25, y, y + 0.5)
end

local function actionLabel()
    if session.pad and session.trigger then return Pad.Icon(session.trigger) end
    if session.route == "key" then return (UI.TutorialBindingText(nil, session.trigger)) end
    if session.route == "macro" then
        local _,slot = NS.PickerLaunchers.TutorialMacro(app)
        return L("tutorialMacroChoice") .. " Next!" .. (slot and (" · #" .. slot) or "")
    end
    return L("tutorialMacroMaster")
end

local function practiceKey()
    if not session.pad then return end
    if step == "openPicker" then return session.picker end
    if step == "trial" or step == "selfTest" or step == "markPractice" then return session.trigger end
end

local function guideTarget()
    if session.pad then return end
    if step == "openPicker" then return NS.PickerLaunchers.TutorialArrow(app, session.route) end
    if step == "practice" then
        local picker = NS.TargetPicker.frame
        return picker and picker.rows[1]
    end
    if step == "trial" or step == "selfTest" or step == "markPractice" then
        if session.route == "master" then return UI.master end
        if session.route == "macro" then
            return NS.PickerLaunchers.TutorialMacro(app)
        end
    end
end

-- Keep the hint outside the active control, including a centered controller picker.
local function guidance()
    local target = guideTarget()
    local pointer = panel.pointer
    local w, h, scale = UIParent:GetWidth(), UIParent:GetHeight(), UIParent:GetEffectiveScale()
    if not w or not h or not scale or scale <= 0 or w <= 0 or h <= 0 then return end
    if step == "macro" then panel.primary:SetEnabled(NS.PickerLaunchers.TutorialMacro(app) ~= nil) end
    pointer.target = target
    local picker = NS.TargetPicker.frame
    local open = app.tutorialPicker and picker and picker:IsShown()
    local avoid = open and picker or target
    local offset = compact[step] and h * 0.23 or 0
    local half = panel:GetHeight() * panel:GetScale() / 2
    local limit = math.max(0, h/2 - half - 12)
    if avoid and avoid:IsVisible() then
        local _, y = avoid:GetCenter()
        local ratio, height = avoid:GetEffectiveScale(), avoid:GetHeight()
        if y and ratio and height and ratio > 0 then
            y = y * ratio / scale - h/2
            local gap = half + height * ratio / scale / 2 + 16
            if math.abs(offset - y) < gap then
                offset = y + (y <= 0 and gap or -gap)
            end
        end
    end
    offset = math.max(-limit, math.min(limit, offset)) / panel:GetScale()
    if panel.dialogOffset ~= offset then
        panel.dialogOffset = offset
        panel:ClearAllPoints()
        panel:SetPoint("CENTER", UIParent, "CENTER", 0, offset)
    end
    pointer:Hide()
    if not target or not target:IsVisible() then return end
    local x,y = target:GetCenter()
    local ratio, width, height = target:GetEffectiveScale(), target:GetWidth(), target:GetHeight()
    if not x or not y or not ratio or ratio <= 0 or not width or not height then return end
    ratio = ratio / scale
    pointer:ClearAllPoints()
    pointer:SetSize(width * ratio + 9, height * ratio + 9)
    pointer:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x * ratio, y * ratio)
    pointer:Show()
end

local function layout(macro, binding, secureFinish)
    local small = compact[step]
    local width = small and 368 or 438
    local size = small and 87 or 130
    local w, h = UIParent:GetWidth() or 0, UIParent:GetHeight() or 0
    panel.text:SetWidth(width - 56)
    local textHeight = math.max(18, panel.text:GetStringHeight() or 0)
    local cursor = 55 + textHeight
    local scale = math.max(0.5, math.min(1, w / (width + size*2 + 24), h / 460))
    panel:SetScale(scale)
    panel.mrrml:SetSize(size,size)
    panel.spark:SetPoint("CENTER",panel.mrrml,"CENTER",-size*0.24,-size*0.13)
    panel.text:ClearAllPoints()
    panel.text:SetPoint("TOP", panel, "TOP", 0, -46)
    if macro or binding then
        local control = macro and panel.macro or panel.key
        control:ClearAllPoints()
        control:SetPoint("TOP",panel,"TOP",0,-cursor)
        cursor = cursor + (macro and 51 or 37)
    end
    local n = 0
    for _, b in ipairs(panel.buttons) do
        if b:IsShown() then n = n + 1 end
    end
    local columns = n == 2 and not small and not session.pad and not session.plan
    local index = 0
    for _, b in ipairs(panel.buttons) do
        if b:IsShown() then
            index = index + 1
            local x = columns and (index == 1 and -92 or 92) or 0
            b:ClearAllPoints()
            b:SetWidth(columns and 178 or width - 94)
            b:SetPoint("TOP", panel,"TOP",x,-cursor)
            if not columns or index == 2 then cursor = cursor + 30 end
        end
    end
    if secureFinish then cursor = cursor + 30 end
    local height = cursor + 18
    panel:SetSize(width, height)
    panel.bubble:SetSize(width, height + 38)
    panel.rim:SetSize(width + 4, height + 42)
    if secureFinish then
        finishButton:SetScale(scale)
        finishButton:ClearAllPoints()
        finishButton:SetPoint("CENTER", UIParent, "CENTER", 0, height/2 - cursor + 18)
    end
    guidance()
end

-- Only visible hints need position updates. Animation ends after the first cue.
local function update(self, delta)
    if not step or InCombatLockdown() then return end
    self.elapsed = self.elapsed + delta
    self.poll = self.poll + delta
    if self.animate then
        local t = math.min(self.elapsed / (self.celebrate and 0.65 or 0.26), 1)
        self:SetAlpha(0.65 + t * 0.35)
        self.pointer:SetAlpha(0.65 + t * 0.35)
        if self.celebrate then self.spark:SetAlpha(math.sin(t * math.pi) * 0.95) end
        if t == 1 then
            self.animate = false
            self.spark:Hide()
            if step == "ready" then pose(5) end
        end
    end
    if not self.animate and not self.follow then self:SetScript("OnUpdate", nil) end
    if self.follow and self.poll >= 0.2 then self.poll = 0; guidance() end
end

local function refreshArt(changed)
    local still = QuestTargetsNewsDB.introStill
    pose(session.error and 4 or poses[step] or 1)
    panel:SetAlpha(1)
    panel.pointer:SetAlpha(1)
    panel.elapsed, panel.poll = 0, 0
    panel.animate = changed and not still
    panel.follow = step == "macro" or compact[step]
    panel.celebrate = step == "ready" or step == "caught"
    panel.spark:SetAlpha(0)
    panel.spark:SetShown(not not (panel.animate and panel.celebrate))
    panel:SetScript("OnUpdate", (panel.animate or panel.follow) and update or nil)
    if changed and panel.celebrate then playCue("Catch") end
end

local function endPractice()
    local wasDemo = app.tutorialPicker
    if app.tutorialMarkMacro then NS.MasterMacro.QueueSync(app) end
    app.tutorialPicker, app.tutorialMarkMacro, app.tutorialTrial = nil, nil, nil
    session.pending = nil
    local picker = NS.TargetPicker.frame
    if wasDemo and picker then
        picker:Hide()
        if picker.tutorial then NS.TargetPicker.RefreshTutorial(app) end
    end
end

local function restoreBarBeforeChoice(activeApp)
    if activeApp.tutorialBarHidden or activeApp.tutorialShowMaster or activeApp.tutorialPickerRoute then
        activeApp.tutorialBarHidden, activeApp.tutorialShowMaster, activeApp.tutorialPickerRoute = nil, nil, nil
        if UI.master then activeApp:Refresh(false) end
    end
end

local function continueLogin()
    local callback = afterIntro
    afterIntro = nil
    if callback then callback() end
end

finish = function()
    if InCombatLockdown() or not step then return end
    Pad.Listen(nil)
    if session.pad and finishButton then ClearOverrideBindings(finishButton) end
    UI.CancelBindingAssignment()
    endPractice()
    restoreBarBeforeChoice(app)
    QuestTargetsNewsDB.onboarding = "done"
    step, session, initialRaidMarker, practiceRaidMarker = nil, nil, nil, nil
    if finishButton then finishButton:Hide() end
    panel.pointer:Hide()
    panel:SetScript("OnUpdate", nil)
    panel.menuWatch:SetScript("OnUpdate",nil)
    menuPaused = nil
    panel:Hide()
    continueLogin()
end

local function previewBar()
    local compass = session.route == "master"
    app.tutorialShowMaster = compass or nil
    app.tutorialBarHidden = not compass or nil
    app.tutorialPickerRoute = session.route
    app:Refresh(false)
end

local function barChange()
    if session.rehearsal then return end
    if session.route == "master" then
        if app.db.masterHidden or app.db.hotkeysOnly then return "introShowBar" end
    elseif not app.db.hotkeysOnly then return "introHideBar" end
end

local function stopGoodbye()
    if not panel then return end
    panel.goodbye:Hide()
    panel.goodbye:SetScript("OnUpdate",nil)
end

local function waveGoodbye()
    if QuestTargetsNewsDB.introStill then return end
    local x,y = panel.mrrml:GetCenter()
    if not x or not y then return end
    local art, scale = panel.goodbye, panel:GetScale()
    art:SetSize(130*scale,130*scale)
    art:ClearAllPoints()
    art:SetPoint("CENTER",UIParent,"BOTTOMLEFT",x*scale,y*scale)
    art:SetAlpha(1)
    art:Show()
    local t = 0
    art:SetScript("OnUpdate",function(self,dt)
        t = t + dt
        if t >= 0.55 then stopGoodbye()
        else self:SetAlpha(math.min(1,(0.55-t)/0.38)) end
    end)
end

local function saveSetup()
    if not session.rehearsal then
        if session.route == "master" then
            app.db.hotkeysOnly, app.db.masterHidden = false, false
        else
            app.db.hotkeysOnly = true
        end
        local field = session.pad and "introController" or "introDesktop"
        app.db[field] = {route=session.route, key=session.trigger, slot=session.slot, slotKey=session.slotKey}
    end
    waveGoodbye()
    finish()
end

local function ready(message)
    endPractice()
    session.outcome = message
    showStep("ready")
end

local function guid()
    local value = UnitGUID and UnitGUID("target")
    if Core.Readable(value) then return value end
end

-- Observe the same preparation/completion as the real master action. Never infer
-- success from a selected mob, a picker row, or an earlier macro generation.
function Tutorial.Prepared(macro, fromMacro)
    if step ~= "trial" then return end
    session.pending = nil
    if (session.route == "macro") ~= (fromMacro == true) then return end
    local click = Core.lastClick
    session.pending = {macro=macro, entry=UI.master.entry, click=click,
        before=guid(), valid=click and click.validCurrent, native=fromMacro}
end

local function checkResult()
    if not session or InCombatLockdown() then return end
    local attempt = session.pending
    if not attempt or not attempt.executed then return end
    if step == "trial" then
        if attempt.click ~= Core.lastClick or not attempt.entry then return end
        local kept = attempt.valid and attempt.before and attempt.before == guid()
        if kept then
            if not Core.ValidCurrentTarget(attempt.entry) then return end
        elseif not attempt.macro or not Core.SearchMacroMatches(attempt.entry, attempt.macro) then return end
        local name = Core.SafeName(UnitName("target"))
        if name then ready({key=kept and "introKept" or "introHit", name=name}) end
        return
    end
    local selfTarget = UnitIsUnit and UnitIsUnit("target", "player")
    if not Core.Readable(selfTarget) or not selfTarget then return end
    if step == "selfTest" then
        ready({key="introSelfReady"})
    elseif step == "practice" then
        endPractice()
        showStep("caught")
    elseif step == "markPractice" then
        endPractice()
        if session.mark == 2 then
            practiceRaidMarker = app.db.markerIcon
            if not finishButton then finishButton = createFinishButton() end
            showStep("cleanup")
        else showStep("markApply") end
    end
end

Tutorial.TargetChanged = checkResult

local function awaitResult(attempt)
    attempt.executed = true
    checkResult()
    if not session or session.pending ~= attempt then return end
    C_Timer.After(0.35, function()
        if not session or session.pending ~= attempt or InCombatLockdown() then return end
        checkResult()
        if not session or session.pending ~= attempt then return end
        session.pending = nil
        if step == "trial" then showStep("miss") end
    end)
end

function Tutorial.Completed(fromMacro)
    if step ~= "trial" or InCombatLockdown() then return end
    local attempt = session.pending
    if attempt and attempt.native == fromMacro then awaitResult(attempt) end
end

function Tutorial.AcceptsPracticeInput(fromMacro)
    return not session or (session.route == "macro") == (fromMacro == true)
end

function Tutorial.PracticeClicked(source)
    if not session or InCombatLockdown() then return end
    if step == "practice" then
        if source then return end
    elseif step == "selfTest" or step == "markPractice" then
        if source ~= (session.route == "macro" and "macro" or "button") then return end
    else return end
    session.pending = {}
    awaitResult(session.pending)
end

local function lessons()
    endPractice()
    showStep("lessons")
end

local function choose()
    endPractice()
    session.plan, session.trigger, session.slotKey, session.slot = nil, nil, nil, nil
    session.route, session.outcome, session.key, session.keyText = nil, nil, nil, nil
    session.rehearsal = false
    app.tutorialShowMaster, app.tutorialBarHidden, app.tutorialPickerRoute = nil, true, nil
    app:Refresh(false)
    showStep(session.pad and "padChoose" or "choose")
end

local function trial()
    endPractice()
    previewBar()
    local entry = UI.master and UI.master.entry
    if not entry or not entry.name then showStep("demo"); return end
    app.tutorialTrial = true
    showStep("trial")
end

local function activate(route, key)
    session.route, session.trigger = route, key
    if session.nextLesson then
        local nextLesson = session.nextLesson
        session.nextLesson = nil
        previewBar()
        showStep(nextLesson)
    else trial() end
end

local function trySelf()
    endPractice()
    app.tutorialMarkMacro = "/target [nocombat] player"
    showStep("selfTest")
end

local function tryMark(mode)
    if mode == 3 and not Core.PingAvailable() then return end
    session.mark = mode
    if mode == 2 then initialRaidMarker = playerRaidMarker() end
    local settings = {autoMark=mode == 2, autoPing=mode == 3, markerIcon=app.db.markerIcon}
    app.tutorialMarkMacro = "/target [nocombat] player" .. Core.MarkerMacro(settings, true, true)
    showStep("markPractice")
end

local function afterCleanup()
    if session.pad then ClearOverrideBindings(finishButton) end
    initialRaidMarker, practiceRaidMarker = nil, nil
    showStep("markApply")
end

local function markLesson()
    if not session.route then
        session.nextLesson = "markChoice"
        choose()
    else
        previewBar()
        showStep("markChoice")
    end
end

local function beginPicker()
    UI.CancelBindingAssignment()
    local picker = NS.TargetPicker.frame
    if picker and picker:IsShown() then picker:Hide() end
    app.tutorialPicker = true
    NS.TargetPicker.RefreshTutorial(app)
    showStep("openPicker")
end

local function boundPad(action, preferred)
    local field = action == "picker" and "padPicker" or "padMaster"
    local command = UI.padActions[field].command
    local first, second = GetBindingKey(command)
    local fallback
    for _, key in ipairs({app.db[field] or false, app.db[field.."2"] or false, first or false, second or false}) do
        if type(key) == "string" and key:match("PAD[%w]+$") then
            if key == preferred then return key end
            fallback = fallback or key
        end
    end
    return fallback
end

local function pickerLesson()
    if session.pad then
        session.picker = boundPad("picker")
        if session.picker and session.picker ~= session.trigger and session.picker ~= session.slotKey then
            beginPicker()
        else showStep("padPickerBind") end
        return
    end
    previewBar()
    if session.route and NS.PickerLaunchers.TutorialArrow(app, session.route) then beginPicker()
    else
        session.key, session.keyText = nil, nil
        showStep("pickerBind")
    end
end

function Tutorial.PickerVisibilityChanged(shown)
    if not session or not app.tutorialPicker or InCombatLockdown() then return end
    if step == "openPicker" or step == "practice" then showStep(shown and "practice" or "openPicker") end
end

-- Replay resolves today's bindings instead of reinstating old ones.
local function hub()
    endPractice()
    restoreBarBeforeChoice(app)
    session = {pad=Pad.Enabled(), rehearsal=true}
    local saved = app.db[session.pad and "introController" or "introDesktop"]
    if type(saved) ~= "table" then saved = {} end
    if session.pad then
        if saved.route == "macro" and Pad.SavedMacroAvailable(app, saved) then
            session.route, session.trigger = "macro", saved.key
            session.slot, session.slotKey = saved.slot, saved.slotKey
        else
            session.trigger = boundPad(nil,saved.key)
            if session.trigger then session.route = "key" end
        end
    else
        local _, bound, key = UI.TutorialBindingText(nil, saved.key)
        if saved.route == "macro" and NS.PickerLaunchers.TutorialMacro(app) then
            session.route = "macro"
        elseif bound and (saved.route == "key" or app.db.hotkeysOnly or app.db.masterHidden) then
            session.route, session.trigger = "key", key
        elseif not app.db.hotkeysOnly and not app.db.masterHidden then session.route = "master" end
    end
    showStep("hub")
end

local function backFromLessons()
    if session.outcome then showStep("ready") else hub() end
end

local function bindKey()
    local picker = step == "pickerBind"
    local function proceed()
        local _, bound, key = UI.TutorialBindingText(picker and "picker" or nil, session.key and session.key.key)
        if not bound then return end
        session.key, session.keyText = nil, nil
        if picker then
            session.picker = key
            beginPicker()
        else activate("key",key) end
    end
    if not session.key then proceed(); return end
    if UI.SaveTutorialBinding(panel.key, app, session.key, proceed) == false then
        session.error, session.key, session.keyText = L("bindingConflictChanged"), nil, nil
        render()
    end
end

local function failure(reason, key)
    session.error = L(reason or "padSlotUnavailable"):format(Pad.Icon(key))
    render()
end

local function applyPad()
    local plan = session.plan
    session.plan = nil
    local ok, err = UI.ApplyPadBinding(app, plan)
    if not ok then
        showStep(plan.focused and "padPickerBind" or "padBind")
        failure(err, plan.key)
    elseif plan.focused then
        session.picker = plan.key
        beginPicker()
    else activate("key", plan.key) end
end

local function placeMacro(plan)
    session.plan = nil
    local ok, err = Pad.PlaceMacro(app, plan)
    if not ok then
        showStep("padMacro")
        failure(err, plan.key)
        return
    end
    session.slotKey, session.slot = plan.slotKey, plan.slot
    activate("macro", plan.key)
end

local function macroSetup(confirmed)
    if not confirmed and (not app.db.masterMacroEnabled or not NS.MasterMacro.OwnedIndex(app)) then
        showStep("enableMacro")
        return
    end
    session.route = "macro"
    local result = NS.MasterMacro.Toggle(app, true)
    if not session.pad then
        app.tutorialPickerRoute = "macro"
        NS.PickerLaunchers.Sync(app)
    end
    showStep(session.pad and "padMacro" or "macro")
    if result ~= "masterMacroEnabled" then
        session.error = L(result)
        render()
    end
end

capturePad = function(key)
    local chord = Pad.Chord(key)
    if step == "padMacro" then
        local plan, err = Pad.PlanMacro(app, chord)
        if not plan then failure(err, chord)
        elseif plan.slotKey or plan.conflict then
            session.plan = plan
            showStep("padMacroConfirm")
        else placeMacro(plan) end
        return
    end
    if step == "padPickerBind" and (chord == session.trigger or chord == session.slotKey) then
        failure("padPickerBind", chord)
        return
    end
    local plan, err = UI.PlanPadBinding(chord, step == "padPickerBind" and "picker" or nil)
    if not plan then failure(err, chord); return end
    session.plan = plan
    showStep("padConfirm")
end

local function press(index)
    if InCombatLockdown() or menuPaused or not step then return end
    local button = panel.buttons[index]
    if button:IsShown() and button.action and not button.blocked then button.action() end
end

-- During real gameplay trials WoW owns the action. This handler is detached.
padInput = function(self, key)
    if not session or not session.pad or InCombatLockdown() then return true end
    if step == "padMacro" and (key == "PADFORWARD" or key == "PADBACK") and Pad.ActionIndex(key) then
        capturePad(key)
    elseif key == "PADFORWARD" then return true
    elseif key == "PADBACK" then
        if onBack then onBack() else finish() end
    elseif captures[step] then
        if Pad.Modifier(key) then return step == "padMacro" and Pad.BarModifier(key) end
        if key:match("^PAD") then capturePad(key) end
    else
        local index = tonumber(key:match("^PAD([1234])$"))
        if not index or not panel.buttons[index]:IsShown() then return true end
        press(index)
    end
    return false
end

local function option(index, text, action, disabled)
    local b = panel.buttons[index]
    local key = "PAD" .. index
    if session.pad and index == 2 and (captures[step] or practiceKey()) then
        key = "PADBACK"
        if practiceKey() and not Pad.CanSkip(practiceKey()) then key = nil end
    end
    b:SetText(session.pad and key and Pad.Label(key,text) or text)
    b.action, b.blocked = action, disabled
    b:SetEnabled(not disabled)
    b:Show()
end

local function back(label, action)
    onBack = action
    option(2,L(label),action)
end

local function sharedHint()
    return QuestTargetsSettingsDB and QuestTargetsSettingsDB.preferences and ("\n" .. L("shareActive")) or ""
end

local function message()
    local pad = session.pad
    if step == "padInvite" then
        option(1, L("tutorialYes"), choose)
        back("tutorialNo", finish)
        return L("introPadInvite")
    elseif step == "hub" then
        if session.route then
            option(1, L("introUse"),trial)
            option(2, L("introChange"),choose)
        else option(1, L("introChange"),choose) end
        option(3,L("introMore"),lessons)
        return L("introHub") .. (session.route and "\n" .. actionLabel() or "")
    elseif step == "choose" or step == "padChoose" then
        local function keySetup() showStep(pad and "padBind" or "bind") end
        if pad then
            option(1,L("tutorialKeyOnly"),keySetup)
            option(2,L("tutorialMacroChoice"),macroSetup)
        else
            option(1,L("tutorialMacroMaster"),function() activate("master") end)
            option(2,L("tutorialKeyOnly"),keySetup)
            if not NS.MasterMacro.Available() or type(PickupMacro) ~= "function" then
                return L("introControlChoice")
            end
            option(3,L("tutorialMacroChoice"),macroSetup)
        end
        return L(pad and "introPadChoose" or "tutorialChoose")
    elseif step == "bind" or step == "pickerBind" then
        local picker = step == "pickerBind"
        local text, bound = UI.TutorialBindingText(picker and "picker" or nil)
        if not panel.key.listening then panel.key:SetText(session.keyText or text) end
        option(1,L(session.key and "introSave" or "tutorialContinue"),bindKey,
            panel.key.listening or not (session.key or bound))
        back("tutorialBack",picker and lessons or choose)
        local change = session.key and session.key.change
        return L(picker and "tutorialPickerBind" or "tutorialBind") .. (change and "\n" .. change or "")
    elseif step == "enableMacro" then
        option(1,L("introSave"),function() macroSetup(true) end)
        back("tutorialBack",choose)
        return L("introEnableMacro")
    elseif step == "macro" then
        option(1,L("tutorialContinue"),function()
            if NS.PickerLaunchers.TutorialMacro(app) then activate("macro") end
        end)
        back("tutorialBack",choose)
        return L("tutorialMacroDrag")
    elseif captures[step] then
        back("tutorialBack",step == "padPickerBind" and lessons or choose)
        if step == "padMacro" then return L("padSlot"):format(Pad.SlotHint()) end
        if step == "padPickerBind" then return L("padPickerBind"):format(session.trigger and actionLabel() or "Next!") end
        return L("padBind"):format(Pad.Icon("PADLSHOULDER+PAD1"))
    elseif step == "padConfirm" or step == "padMacroConfirm" then
        local plan = session.plan
        local macro = step == "padMacroConfirm"
        option(1, L("introSave"), macro and function() placeMacro(plan) end or applyPad)
        back("tutorialBack",function()
            session.plan = nil
            showStep(macro and "padMacro" or plan.focused and "padPickerBind" or "padBind")
        end)
        local text = plan.message or Pad.Icon(plan.key)
        if plan.previous and plan.previous ~= plan.key then
            text = text .. "\n" .. Pad.Icon(plan.previous) .. "  →  " .. Pad.Icon(plan.key)
        end
        if macro and plan.slotKey then text = L("padMacroAlias"):format(text, Pad.Icon(plan.slotKey)) end
        if plan.conflict then text = text .. "\n" .. L("introReplace") end
        return text
    elseif step == "demo" or step == "selfOffer" or step == "miss" then
        local empty = step ~= "miss"
        option(1,L(empty and "introSelf" or "introRetry"),empty and trySelf or trial)
        option(2,L(empty and "introRetry" or "introSelf"),empty and trial or trySelf)
        option(3,L("introDone"),finish)
        if step == "selfOffer" then return L("introSelfOption") end
        return L(empty and (app:NeedsDatabase() and "introNoDB" or "introEmpty") or "introMiss")
    elseif step == "trial" or step == "selfTest" or step == "markPractice" then
        local marking = step == "markPractice"
        back(marking and "tutorialBack" or "introOther",marking and lessons or function()
            endPractice(); showStep("selfOffer")
        end)
        return L(marking and "tutorialMarkPractice" or step == "selfTest" and "introSelfTry" or "introPlay"):format(actionLabel())
    elseif step == "ready" then
        local change = barChange()
        option(1,L(change and "introSave" or "introDone"),saveSetup)
        option(2,L("introMore"),lessons)
        if change then option(3,L("introKeep"),finish) end
        local outcome = session.outcome
        local text = outcome.name and L(outcome.key):format(outcome.name) or L(outcome.key)
        if outcome.key == "introSelfReady" and app:NeedsDatabase() then
            text = L("introSelfDB")
        end
        return text .. "\n" .. actionLabel() .. (change and "\n" .. L(change) .. sharedHint() or "")
    elseif step == "lessons" then
        option(1,L("pickerTitle"),pickerLesson)
        option(2,L("introMark"),markLesson)
        option(3,L("introStyle"),function() showStep("style") end)
        option(4,L("tutorialBack"),backFromLessons)
        onBack = backFromLessons
        return L("introExtras")
    elseif step == "style" then
        local news = QuestTargetsNewsDB
        option(1,(news.introStill and "[ ] " or "[x] ") .. L("introMotion"),function()
            news.introStill = not news.introStill; render()
        end)
        option(2,(news.introSound and "[x] " or "[ ] ") .. L("introSound"),function()
            news.introSound = not news.introSound; render(); playCue("Welcome")
        end)
        option(3,L("tutorialBack"),lessons)
        onBack = lessons
        return L("introStyle")
    elseif step == "openPicker" then
        back("tutorialBack",lessons)
        if pad then return L("tutorialPickerPress"):format(Pad.Icon(session.picker)) end
        if session.route == "master" or session.route == "macro" then
            if NS.PickerLaunchers.TutorialArrow(app,session.route) then
                return L(session.route == "master" and "tutorialPickerMaster" or "tutorialPickerMacro")
            end
        end
        return L("tutorialPickerPress"):format(UI.TutorialBindingText("picker",session.picker))
    elseif step == "practice" then
        if pad then return L("padPractice"):format(Pad.Icon("PADDUP")..Pad.Icon("PADDDOWN"),Pad.Icon("PAD1")) end
        back("tutorialBack",lessons)
        return L("tutorialPickerPractice")
    elseif step == "caught" then
        option(1,L("tutorialContinue"),lessons)
        return L("tutorialCaught")
    elseif step == "markChoice" then
        option(1,L("feedbackRaidMarker"),function() tryMark(2) end)
        if Core.PingAvailable() then option(2,L("feedbackPing"),function() tryMark(3) end) end
        option(3,L("introKeep"),lessons)
        onBack = lessons
        return L(Core.PingAvailable() and "tutorialMarkChoice" or "tutorialMarkChoiceOnly")
    elseif step == "cleanup" then
        return L("introCleanup")
    elseif step == "markApply" then
        option(1,L("introSave"),function()
            app.db.targetFeedback.master, app.db.targetFeedback.questList = session.mark, session.mark
            NS.RestedXP.Sync(app)
            lessons()
        end)
        back("introKeep",lessons)
        return L("introApply"):format(L(session.mark == 2 and "feedbackRaidMarker" or "feedbackPing"))
            .. sharedHint()
    end
end

render = function(changed)
    if not step or menuPaused or InCombatLockdown() then return end
    onBack = nil
    for _,button in ipairs(panel.buttons) do
        button:Hide()
        button.action = nil
    end
    local text = message()
    panel.text:SetText(session.error or text)
    local stage = step == "padInvite" and 1 or step == "ready" and 4
        or (step == "trial" or step == "miss" or step == "demo" or step == "selfOffer" or step == "selfTest") and 3
        or (step == "choose" or step == "padChoose" or step == "bind" or step == "padBind"
            or step == "macro" or step == "enableMacro" or step == "padMacro" or step == "padMacroConfirm"
            or (step == "padConfirm" and not session.plan.focused)) and 2
    local title = stage == 2 and "introChange" or stage == 3 and "introTryTitle"
        or stage == 4 and "introReadyTitle" or step == "lessons" and "introMore"
        or (step == "openPicker" or step == "practice" or step == "pickerBind" or step == "padPickerBind") and "pickerTitle"
        or (step == "markChoice" or step == "markPractice" or step == "cleanup" or step == "markApply") and "introMark"
    panel.title:SetText((title and L(title) or "Next!  ·  Mrrml") .. (stage and ("     " .. stage .. " / 4") or ""))
    panel.close:SetShown(step ~= "cleanup")
    local binding = step == "bind" or step == "pickerBind"
    panel.key:SetShown(binding)
    panel.keyGlow:SetShown(binding)
    local macroStep = step == "macro" or step == "padMacro" or step == "padMacroConfirm"
    local index = macroStep and NS.MasterMacro.OwnedIndex(app)
    panel.macro:SetShown(not not index)
    if index then
        local icon = GetMacroInfo and select(2,GetMacroInfo(index))
        panel.macro:SetNormalTexture(icon or NS.MasterMacro.Icon)
    end
    local cleanup = step == "cleanup"
    if session.pad then
        local key = practiceKey()
        if key or cleanup or step == "practice" then
            Pad.Listen(nil,step,nil,key)
        else
            Pad.Listen(padInput,step,(step == "padBind" or step == "padPickerBind") and capturePad or nil)
        end
    end
    if finishButton then
        if cleanup then
            finishButton:SetText(session.pad and Pad.Label("PAD1",L("tutorialContinue")) or L("tutorialContinue"))
            finishButton:SetAttribute("macrotext1",finishMarkerMacro())
            if session.pad then SetOverrideBindingClick(finishButton,true,"PAD1","QuestTargetsTutorialFinish","LeftButton") end
        end
        finishButton:SetShown(cleanup)
    end
    layout(index,binding,cleanup)
    refreshArt(changed)
end

showStep = function(nextStep)
    if step == "bind" or step == "pickerBind" then UI.CancelBindingAssignment() end
    session.error, session.pending = nil, nil
    step = nextStep
    render(true)
end

local function button(parent, width, name)
    local control = CreateFrame("Button", name, parent, "UIPanelButtonTemplate")
    control:SetSize(width, 24)
    return control
end

local function createPanel()
    local window = CreateFrame("Frame", "QuestTargetsTutorial", UIParent)
    window.menuWatch = CreateFrame("Frame",nil,UIParent)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window.rim = window:CreateTexture(nil, "BACKGROUND")
    window.rim:SetTexture(BUBBLE)
    window.rim:SetPoint("TOP",window,"TOP",0,8)
    window.rim:SetVertexColor(0.78,0.54,0.21,1)
    window.bubble = window:CreateTexture(nil, "BORDER")
    window.bubble:SetTexture(BUBBLE)
    window.bubble:SetPoint("TOP",window,"TOP",0,6)
    window.mrrml = window:CreateTexture(nil, "ARTWORK")
    window.mrrml:SetTexture(TEXTURE)
    window.mrrml:SetPoint("RIGHT",window,"BOTTOMLEFT",20,13)
    window.spark = window:CreateTexture(nil,"OVERLAY")
    window.spark:SetTexture(ROOT .. "Textures\\RarePulse")
    window.spark:SetBlendMode("ADD")
    window.spark:SetSize(46,46)
    -- Separate artwork, no input scripts or anchors to protected frames.
    local goodbye = CreateFrame("Frame",nil,UIParent)
    goodbye:SetFrameStrata("DIALOG")
    goodbye:EnableMouse(false)
    local wave = goodbye:CreateTexture(nil,"ARTWORK")
    wave:SetTexture(TEXTURE)
    wave:SetAllPoints()
    pose(5,wave)
    goodbye:Hide()
    window.goodbye = goodbye
    window.title = window:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    window.title:SetPoint("TOP",window,"TOP",0,-14)
    window.title:SetTextColor(0.38,0.17,0.03)
    window.title:SetShadowColor(0,0,0,0)
    local rule = window:CreateTexture(nil,"ARTWORK")
    rule:SetSize(212,1)
    rule:SetColorTexture(0.56,0.32,0.11,0.55)
    rule:SetPoint("TOP",window,"TOP",0,-36)
    window.text = window:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    window.text:SetJustifyH("CENTER")
    window.text:SetTextColor(0.22,0.10,0.04)
    window.text:SetShadowColor(0,0,0,0)
    window.buttons = {}
    for i=1,4 do
        local b = button(window,240,i==2 and "QuestTargetsTutorialSkip" or nil)
        b:SetScript("OnClick",function() press(i) end)
        window.buttons[i] = b
    end
    window.primary, window.secondary, window.tertiary = unpack(window.buttons)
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
    window.key:SetScript("OnClick", function(self)
        session.key, session.keyText, session.error = nil, nil, nil
        UI.BeginTutorialBinding(self, app, step == "pickerBind" and "picker" or nil, render, function(key, label)
            session.error = nil
            session.key = UI.PlanTutorialBinding(step == "pickerBind" and "picker" or nil, key)
            session.keyText = label
            render()
        end)
        render()
    end)
    local glow = CreateFrame("Frame",nil,window.key,"BackdropTemplate")
    glow:SetPoint("TOPLEFT",-3,3)
    glow:SetPoint("BOTTOMRIGHT",3,-3)
    glow:EnableMouse(false)
    local border = {edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=10}
    glow:SetBackdrop(border)
    glow:SetBackdropBorderColor(1,0.78,0.24,1)
    window.keyGlow = glow
    window.close = CreateFrame("Button",nil,window,"UIPanelCloseButtonNoScripts")
    window.close:SetSize(24,24)
    window.close:SetPoint("TOPRIGHT",window,"TOPRIGHT",-5,-4)
    window.close:SetScript("OnClick",finish)
    local pointer = CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
    pointer:SetFrameStrata("TOOLTIP")
    pointer:EnableMouse(false)
    pointer:SetBackdrop(border)
    pointer:SetBackdropBorderColor(1,0.78,0.24,1)
    pointer:Hide()
    window.pointer = pointer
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
    control:SetScript("PostClick", afterCleanup)
    return control
end

-- Pending choices may be stale after the game menu or combat. Keep a
-- completed raid-marker exercise at cleanup until a secure click restores it.
local function interrupt()
    session.pending, session.key, session.keyText = nil, nil, nil
    if step == "selfTest" or step == "markPractice" then
        app.tutorialMarkMacro = nil
        NS.MasterMacro.QueueSync(app)
        step = step == "selfTest" and "selfOffer" or "markChoice"
    end
    if session.plan then
        step = step == "padMacroConfirm" and "padMacro" or session.plan.focused and "padPickerBind" or "padBind"
        session.plan = nil
    end
end

local function resume()
    if session.pad ~= Pad.Enabled() then Tutorial.InputChanged() end
    if not step then return end
    if step == "trial" then
        local ok = true
        if session.route == "macro" then
            if session.pad then
                ok = Pad.SavedMacroAvailable(app, {key=session.trigger,slot=session.slot,slotKey=session.slotKey})
            else ok = NS.PickerLaunchers.TutorialMacro(app) end
        elseif session.route == "key" then
            if session.pad then ok = boundPad(nil,session.trigger) == session.trigger
            else ok = select(3,UI.TutorialBindingText(nil,session.trigger)) == session.trigger end
        end
        if not ok then hub() end
    end
    if app.tutorialPicker then
        local picker = NS.TargetPicker.frame
        if picker then Tutorial.PickerVisibilityChanged(picker:IsShown()) else lessons() end
    end
    render()
    panel:Show()
end

-- Observe native menus only while Mrrml is active. No scripts on Blizzard
-- frames and no controller listener during gameplay or while the menu is up.
local function watchMenu()
    if not step or InCombatLockdown() then return end
    if Pad.MenuOpen() then
        if menuPaused then return end
        menuPaused = true
        if panel.key.listening or (UI.bindingConfirmation and UI.bindingConfirmation.button == panel.key) then
            UI.CancelBindingAssignment()
        end
        interrupt()
        if app.tutorialPicker then
            endPractice()
            step = "lessons"
        end
        Pad.Listen(nil)
        if finishButton and step == "cleanup" then
            if session.pad then ClearOverrideBindings(finishButton) end
            finishButton:Hide()
        end
        panel.pointer:Hide()
        panel:Hide()
    elseif menuPaused then
        menuPaused = nil
        resume()
    end
end

local function start(activeApp, first)
    app = activeApp
    session = {pad=Pad.Enabled()}
    if not panel then panel = createPanel() end
    stopGoodbye()
    if not first then hub()
    elseif session.pad then showStep("padInvite")
    else choose() end
    panel:Show()
    panel.menuWatch:SetScript("OnUpdate",watchMenu)
    watchMenu()
    playCue("Welcome")
end

function Tutorial.Open(activeApp)
    if InCombatLockdown() or step or invitation or acceptedApp or not activeApp.db then return end
    if not afterIntro then start(activeApp,false); return end
    -- Forever's StaticPopupGamepad inserts its own prompts and changes the
    -- protected input stack. Keep the entire pad flow on our own frame.
    if Pad.Enabled() then
        if not activeApp.tutorialBarHidden then
            activeApp.tutorialBarHidden = true
            activeApp:Refresh(false)
        end
        start(activeApp,true)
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
        text = "|cffffd100Next!  ·  Mrrml     1 / 4|r\n\n" .. L("tutorialInvite"),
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
                else start(activeApp,true) end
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
    if InCombatLockdown() or menuPaused or (not invitation and not step) then return end
    local active = Pad.Enabled()
    if invitation then
        if active then
            local owner = invitation.app
            invitation = nil
            StaticPopup_Hide(INVITATION)
            Tutorial.Open(owner)
        end
        return
    end
    if session.pad ~= active then
        UI.CancelBindingAssignment()
        Pad.Listen(nil)
        if session.pad and finishButton then ClearOverrideBindings(finishButton) end
        session.pad = active
        if step == "padInvite" then
            panel.menuWatch:SetScript("OnUpdate",nil)
            panel:Hide()
            step, session = nil, nil
            Tutorial.Open(app)
            return
        elseif step ~= "cleanup" and step ~= "markApply" then
            hub()
            return
        end
    end
    render()
end

function Tutorial.OnCombat()
    stopGoodbye()
    Pad.Listen(nil)
    if not step then return end
    interrupt()
    panel.pointer:Hide()
    panel:Hide()
end

function Tutorial.OnRegen(activeApp)
    if invitation then Tutorial.InputChanged(); return end
    if step then
        if menuPaused or Pad.MenuOpen() then watchMenu() else resume() end
    elseif acceptedApp then
        local approved = acceptedApp
        acceptedApp = nil
        start(approved,true)
    elseif afterIntro then
        Tutorial.Open(activeApp)
    end
end

function Tutorial.RefreshLanguage()
    if step then render() end
end
