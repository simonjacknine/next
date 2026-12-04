local _, NS = ...
local Core = NS.Core
local MyTargets = {}
NS.MyTargets = MyTargets
MyTargets.addIcon = "Interface\\AddOns\\QuestTargets\\Textures\\PickerAdd"
MyTargets.removeIcon = "Interface\\AddOns\\QuestTargets\\Textures\\PickerRemove"

function MyTargets.StyleActionGlyph(button, asset)
    if asset ~= MyTargets.addIcon and asset ~= MyTargets.removeIcon then return false end
    button:SetNormalTexture(asset)
    button:SetPushedTexture(asset)
    button:SetHighlightTexture(asset, "ADD")
    for _, region in ipairs({button:GetNormalTexture(), button:GetPushedTexture(), button:GetHighlightTexture()}) do
        region:SetAllPoints(button)
    end
    button:GetPushedTexture():SetVertexColor(0.72, 0.72, 0.72)
    button:GetHighlightTexture():SetAlpha(0.38)
    return true
end

local MACRO_NAME, MACRO_ICON, MACRO_FIELD = "My Targets", 132212, "myTargetsMacroBody"
local IDLE_MACRO, CALLBACK = "/stopmacro", "\n/nxt p "

local function nameKey(name)
    return (strlower or string.lower)(name)
end

local function safeName(input)
    local name = Core.SafeName(input)
    -- Leave room for targeting guards and the action-bar macro callback.
    if name and #name <= 120 then return name end
end

function MyTargets.Load(db)
    db.myTargetsIntegration = db.myTargetsIntegration ~= false
    local names, seen = {}, {}
    if type(db.myTargets) == "table" then
        for _, input in ipairs(db.myTargets) do
            local name = safeName(input)
            local key = name and nameKey(name)
            if key and not seen[key] then
                names[#names + 1] = name
                seen[key] = true
            end
        end
    end
    db.myTargets = names
end

function MyTargets.Enabled(app)
    return app.db.masterAllModules ~= false and app.db.myTargetsIntegration == true
end

local function refresh(app)
    if NS.UI.frame then NS.UI.Render(app) end
    MyTargets.SyncButton(app)
    MyTargets.SyncMacro(app)
    NS.RestedXP.Sync(app)
    NS.TargetPicker.PersonalChanged(app)
end

local function message(key, name)
    print(NS.L("title") .. ": " .. NS.L(key):format(name or ""))
end

function MyTargets.Add(app, input)
    if not app.db then return false end
    if InCombatLockdown() then message("commandCombat"); return false end
    local name = safeName(input)
    if not name then message("myTargetsInvalidName"); return false end
    local key = nameKey(name)
    local names = app.db.myTargets
    for _, saved in ipairs(names) do
        if key == nameKey(saved) then message("myTargetsDuplicate", saved); return false end
    end
    names[#names + 1] = name
    app.scrollOffset = 0
    refresh(app)
    message("myTargetsAdded", name)
    return true
end

function MyTargets.Remove(app, name)
    if InCombatLockdown() then message("commandCombat"); return end
    for index, saved in ipairs(app.db.myTargets) do
        if saved == name then
            table.remove(app.db.myTargets, index)
            refresh(app)
            return
        end
    end
end

function QuestTargets_AddCurrentTarget()
    local app = NS.app
    if not app or not app.db then return end
    if InCombatLockdown() then message("commandCombat"); return end
    local name = safeName(UnitName("target"))
    if not name or not Core.ValidCurrentTarget({name=name}) then
        message("myTargetsInvalidCurrent")
        return
    end
    MyTargets.Add(app, name)
end

local function buttonFeedback(app)
    return Core.TargetFeedbackSettings(app.db, "myTargets")
end

local function targetEntry(app)
    local names = app.db.myTargets
    if app.personalTargetSource ~= names or app.personalTargetCount ~= #names then
        local entry
        if #names > 0 then
            local pool, list = {}, {}
            for index, name in ipairs(names) do pool[name], list[index] = true, name end
            entry = {name=list[1], nameList=list, names=pool, refs={}, hostileOnlyNames=pool, distanceOrder=true}
        end
        app.personalTargetEntry, app.personalTargetSource, app.personalTargetCount = entry, names, #names
    end
    return app.personalTargetEntry
end

function MyTargets.SyncMacro(app)
    if not app.loggedIn or InCombatLockdown() or not NS.MasterMacro.Available() then return end
    local entry = targetEntry(app)
    NS.Proximity.Order(entry)
    local key = entry and entry.proximityKey
    local previous = app.personalMacro
    local start = previous and previous.entry == entry and previous.key == key and previous.start or nil
    local keep = entry and Core.ValidCurrentTarget(entry) and "/stopmacro [exists,harm,nodead]\n" or ""
    local commands, nextIndex = Core.EntryMacro(entry, buttonFeedback(app), start, nil,
        Core.MACRO_BYTES - #CALLBACK - 4 - #keep)
    local search = commands and keep .. commands
    local generation = previous and (previous.generation % 9999 + 1) or 1
    if previous and previous.entry == entry and previous.key == key and previous.search == search
        and previous.nextIndex == nextIndex then generation = previous.generation end
    local body = search and (search .. CALLBACK .. generation) or IDLE_MACRO
    if NS.MasterMacro.SyncModule(app, MACRO_NAME, MACRO_ICON, MACRO_FIELD, body, true) then
        if not previous or previous.body ~= body or previous.entry ~= entry or previous.key ~= key then
            app.personalMacro = {entry=entry, key=key, start=start, nextIndex=nextIndex,
                generation=generation, search=search, body=body}
        end
    else
        app.personalMacro = nil
    end
end

function MyTargets.CompleteMacro(app, generation)
    local state = app.personalMacro
    if InCombatLockdown() or not state or state.generation ~= generation or not state.nextIndex
        or state.pending then return end
    state.pending = true
    C_Timer.After(0, function()
        state.pending = nil
        if InCombatLockdown() or app.personalMacro ~= state or targetEntry(app) ~= state.entry then return end
        local index = GetMacroIndexByName(MACRO_NAME)
        if index == 0 or GetMacroBody(index) ~= state.body then return end
        local matched = Core.SearchMacroMatches(state.entry, state.search)
        state.start = not matched and state.nextIndex or nil
        MyTargets.SyncMacro(app)
    end)
end

function MyTargets.TargetChanged(app)
    if not app.db or not app.db[MACRO_FIELD] or InCombatLockdown() then return end
    C_Timer.After(0, function()
        if not app.personalMacro or not app.personalMacro.pending then MyTargets.SyncMacro(app) end
    end)
end

function MyTargets.ResetMacro(app)
    app.personalMacro = nil
    if not NS.MasterMacro.SyncModule(app, MACRO_NAME, MACRO_ICON, MACRO_FIELD, IDLE_MACRO, true, true) then
        return MACRO_NAME
    end
end

local function createButton(app)
    local button = CreateFrame("Button", "QuestTargetsMyTargets", UIParent, "SecureActionButtonTemplate")
    button:RegisterForClicks("LeftButtonUp")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("type1", "macro")
    NS.UI.StyleTargetButton(button, 0.46, 1, 0.49)
    button:SetScript("PreClick", function(self, mouseButton, down)
        if mouseButton ~= "LeftButton" or down or not self.entry then return end
        if InCombatLockdown() then
            Core.PrepareDeadTargetSound(self:GetAttribute("macrotext1"), app.db)
        else
            Core.SetClickMacro(self, Core.ClickMacro(self.entry, {}, buttonFeedback(app), self), app.db)
        end
    end)
    button:SetScript("PostClick", function(self, mouseButton, down)
        if mouseButton ~= "LeftButton" or down or InCombatLockdown() or not self.entry then return end
        Core.RecordClickResult()
        self:SetAttribute("macrotext1", (Core.EntryMacro(self.entry, buttonFeedback(app))))
    end)
    button:SetScript("OnEnter", function(self)
        if not app.db.showTooltips then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        GameTooltip:SetText(NS.L("myTargetsTitle"))
        GameTooltip:AddLine(NS.L(self.entry and "myTargetsButtonTip" or "myTargetsButtonEmpty"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    MyTargets.button = button
    return button
end

function MyTargets.SyncButton(app)
    if InCombatLockdown() or not NS.UI.master then return end
    local show = app.db.myTargetsButton == true and NS.UI.TargetBarEnabled(app)
    local button = MyTargets.button or (show and createButton(app))
    if not button then return end

    local entry = targetEntry(app)
    if button.entry ~= entry then
        button.entry = entry
        button.fallbackIndex, button.fallbackFinisherIndex = nil, nil
    end
    local macro = show and Core.EntryMacro(button.entry, buttonFeedback(app)) or nil
    if button:GetAttribute("macrotext1") ~= macro then button:SetAttribute("macrotext1", macro) end
    if button.inBar ~= show then
        button.inBar = show
        NS.UI.LayoutTargetButtons(app)
        button:SetShown(show)
    end
end

function MyTargets.Prompt(app)
    if InCombatLockdown() then message("commandCombat"); return end
    if not StaticPopupDialogs or not StaticPopup_Show then return end
    local key = "QUESTTARGETS_ADD_PERSONAL_MOB"
    local function editBox(dialog)
        return dialog.GetEditBox and dialog:GetEditBox() or dialog.editBox or dialog.EditBox
    end
    local function accept(dialog)
        return MyTargets.Add(app, editBox(dialog):GetText())
    end
    StaticPopupDialogs[key] = {
        text = NS.L("myTargetsNamePrompt"),
        button1 = ADD or OKAY or "OK",
        button2 = CANCEL or "Cancel",
        hasEditBox = true,
        maxLetters = 120,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
        OnShow = function(dialog)
            local box = editBox(dialog)
            box:SetText("")
            box:SetFocus()
        end,
        OnAccept = function(dialog) return not accept(dialog) end,
        EditBoxOnEnterPressed = function(box)
            local dialog = box:GetParent()
            if accept(dialog) then dialog:Hide() end
        end,
    }
    StaticPopup_Show(key)
end
