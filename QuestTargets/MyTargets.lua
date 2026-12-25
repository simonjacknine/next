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

local nameKey = Core.NameKey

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
    app.personalTargetSource = nil
    if NS.UI.frame then NS.UI.Render(app) end
    MyTargets.SyncButton(app)
    MyTargets.SyncMacro(app)
    NS.TargetActions.Sync(app)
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
    if not name or not Core.ValidCurrentTarget({name=name, personal=true}) then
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
            -- Only direct My Targets actions accept non-attackable NPCs. The
            -- combined Master search builds its own hostile-only name set.
            entry = {name=list[1], nameList=list, names=pool, refs={}, personal=true, distanceOrder=true}
        end
        app.personalTargetEntry, app.personalTargetSource, app.personalTargetCount = entry, names, #names
    end
    return app.personalTargetEntry
end

function MyTargets.SyncMacro(app)
    if NS.MasterMacro.EditorOpen() then return end
    if not app.loggedIn or InCombatLockdown() or not NS.MasterMacro.Available() then return end
    local entry = targetEntry(app)
    NS.Proximity.Order(entry)
    local key = entry and entry.proximityKey
    local previous = app.personalMacro
    local start = previous and previous.entry == entry and previous.key == key and previous.start or nil
    local keep = ""
    if entry and Core.ValidCurrentTarget(entry) then
        local hostile = UnitCanAttack("player", "target")
        if Core.Readable(hostile) and type(hostile) == "boolean" then
            keep = hostile and "/stopmacro [exists,harm,nodead]\n" or "/stopmacro [exists,noharm,nodead]\n"
        end
    end
    local commands, nextIndex = Core.EntryMacro(entry, buttonFeedback(app), start, nil,
        Core.MACRO_BYTES - #CALLBACK - 4 - #keep)
    local search = commands and keep .. commands
    local generation = previous and (previous.generation % 9999 + 1) or 1
    if previous and previous.entry == entry and previous.key == key and previous.search == search
        and previous.nextIndex == nextIndex then generation = previous.generation end
    local body = search and (search .. CALLBACK .. generation) or IDLE_MACRO
    if NS.MasterMacro.SyncModule(app, MACRO_NAME, MACRO_ICON, MACRO_FIELD, body, entry ~= nil) then
        if not previous or previous.body ~= body or previous.entry ~= entry or previous.key ~= key then
            app.personalMacro = {entry=entry, key=key, start=start, nextIndex=nextIndex,
                generation=generation, search=search, body=body}
        end
    elseif not NS.MasterMacro.EditPending(MACRO_NAME) then
        -- Retain the requested page until its exact text has been read back.
        app.personalMacro = nil
    end
end

function MyTargets.CompleteMacro(app, generation)
    local state = app.personalMacro
    if InCombatLockdown() or not state or state.generation ~= generation or not state.nextIndex
        or state.pending or NS.MasterMacro.EditPending(MACRO_NAME) then return end
    state.pending = true
    C_Timer.After(0, function()
        state.pending = nil
        if InCombatLockdown() or app.personalMacro ~= state or targetEntry(app) ~= state.entry then return end
        local index = GetMacroIndexByName(MACRO_NAME)
        if index == 0 or NS.MasterMacro.BodyAt(index) ~= state.body then return end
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

-- An explicit reset also creates My Targets when the personal list is empty.
NS.MasterMacro.RegisterResetMacro(MACRO_NAME, function() return true end, function(app)
    app.personalMacro = nil
    return NS.MasterMacro.SyncModule(app, MACRO_NAME, MACRO_ICON, MACRO_FIELD, IDLE_MACRO, true, true)
end)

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
        for _, name in ipairs(app.db.myTargets) do
            GameTooltip:AddLine(name, 1, 1, 1, true)
        end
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

function MyTargets.Import(app, text)
    if InCombatLockdown() then message("commandCombat"); return end
    local names, seen = app.db.myTargets, {}
    for _, name in ipairs(names) do seen[nameKey(name)] = true end
    local added, duplicates, invalid = 0, 0, 0
    for line in text:gmatch("[^\r\n]+") do
        if line:find("%S") then
            local name = safeName(line)
            local key = name and nameKey(name)
            if not key then
                invalid = invalid + 1
            elseif seen[key] then
                duplicates = duplicates + 1
            else
                names[#names + 1] = name
                seen[key] = true
                added = added + 1
            end
        end
    end
    if added > 0 then
        app.scrollOffset = 0
        refresh(app)
    end
    print(NS.L("title") .. ": " .. NS.L("myTargetsImportResult"):format(added, duplicates, invalid))
end

local function promptList(app)
    if InCombatLockdown() then message("commandCombat"); return end
    local input = MyTargets.listInput
    if not input then
        local container = CreateFrame("Frame", nil, UIParent)
        container:SetSize(270, 136)
        container:Hide()
        -- The scroll frame border extends past its bounds into the popup text area.
        input = CreateFrame("ScrollFrame", nil, container, "UIPanelInputScrollFrameTemplate")
        input:SetSize(270, 120)
        input:SetPoint("TOP", container, "TOP", 0, -12)
        input.EditBox:SetWidth(250)
        input.CharCount:Hide()
        MyTargets.listInput, MyTargets.listContainer = input, container
    end
    local key = "QUESTTARGETS_IMPORT_PERSONAL_MOBS"
    StaticPopupDialogs[key] = {
        text = NS.L("myTargetsListPrompt"), button1 = ADD or OKAY or "OK", button2 = CANCEL or "Cancel",
        timeout = 0, whileDead = true, hideOnEscape = true,
        OnAccept = function() MyTargets.Import(app, input.EditBox:GetText()) end,
        OnHide = function() input.EditBox:ClearFocus() end,
    }
    input.EditBox:SetText("")
    if StaticPopup_Show(key, nil, nil, nil, MyTargets.listContainer) then input.EditBox:SetFocus() end
end

-- Keep only the best five rows as QuestieDB's localized names arrive.
local function compareNames(a, b)
    if strcmputf8i then return strcmputf8i(a, b) end
    a, b = nameKey(a), nameKey(b)
    if a == b then return 0 end
    return a < b and -1 or 1
end

-- Only revisit the relevant initial when the player edits the prefix. Keep
-- non-ASCII initials together so case variants use WoW's UTF-8 comparison.
local function initial(text)
    local byte = text:byte()
    return byte >= 128 and "utf8" or nameKey(text:sub(1, 1))
end

local function considerName(matches, name, prefix)
    -- Do not pass a partial UTF-8 character to the client comparator.
    local nextByte = name:byte(#prefix + 1)
    if nextByte and nextByte >= 128 and nextByte < 192 then return false end
    if compareNames(name:sub(1, #prefix), prefix) ~= 0 then return false end
    for i, current in ipairs(matches) do
        local order = compareNames(name, current)
        if order == 0 then return false end
        if order < 0 then
            table.insert(matches, i, name)
            matches[6] = nil
            return true
        end
    end
    if #matches == 5 then return false end
    matches[#matches + 1] = name
    return true
end

local function renderSuggestions(panel)
    for i, row in ipairs(panel.rows) do
        local name = panel.matches[i]
        row:SetText(name or "")
        row:SetShown(name ~= nil)
    end
    local height = 28 + #panel.matches * 22
    if panel:GetHeight() ~= height then
        panel:SetHeight(height)
        if panel.dialog and panel.dialog.Resize then panel.dialog:Resize() end
    end
end

local function loadSuggestions(panel, npc)
    local catalog = {}
    panel.catalog = catalog
    local seen, cursor, ids = {}, 1, nil
    local function advance()
        if panel.catalog ~= catalog then return end -- closed or reopened
        if not ids then
            local ok, result = pcall(npc.GetAllIds)
            if not ok or type(result) ~= "table" then return end
            ids = result
        end
        local changed = false
        local last = math.min(cursor + 249, #ids)
        for i = cursor, last do
            local ok, value = pcall(npc.Get, ids[i], "name")
            local name = ok and safeName(value)
            if name and not seen[name] then
                seen[name] = true
                local key = initial(name)
                local bucket = catalog[key]
                if not bucket then bucket = {}; catalog[key] = bucket end
                bucket[#bucket + 1] = name
                if panel.prefix ~= "" and considerName(panel.matches, name, panel.prefix) then changed = true end
            end
        end
        if changed then renderSuggestions(panel) end
        cursor = last + 1
        if cursor <= #ids then C_Timer.After(0, advance) end
    end
    C_Timer.After(0, advance)
end

local function updateSuggestions(box)
    local panel = MyTargets.nameInput
    local prefix = Core.Clean(box:GetText())
    panel.prefix, panel.matches = prefix, {}
    if prefix ~= "" and panel.npc then
        if not panel.catalog then loadSuggestions(panel, panel.npc) end
        local names = panel.catalog[initial(prefix)]
        if names then
            for _, name in ipairs(names) do considerName(panel.matches, name, prefix) end
        end
    end
    renderSuggestions(panel)
end

local function createNameInput()
    local panel = CreateFrame("Frame", nil, UIParent)
    panel:SetSize(270, 28)
    panel:Hide()
    local box = CreateFrame("EditBox", nil, panel, "InputBoxTemplate")
    box:SetSize(254, 24)
    box:SetPoint("TOP", panel, "TOP", 0, -2)
    box:SetAutoFocus(false)
    box:SetMaxLetters(120)
    box:SetScript("OnTextChanged", updateSuggestions)
    box:SetScript("OnEnterPressed", function()
        if panel.dialog and MyTargets.Add(NS.app, box:GetText()) then panel.dialog:Hide() end
    end)
    box:SetScript("OnEscapePressed", function() if panel.dialog then panel.dialog:Hide() end end)
    panel.box, panel.rows, panel.matches = box, {}, {}
    for i = 1, 5 do
        local row = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        row:SetSize(254, 22)
        row:SetPoint("TOP", box, "BOTTOM", 0, -(i - 1) * 22)
        row:SetScript("OnClick", function(self)
            box:SetText(self:GetText())
            box:SetFocus()
        end)
        row:Hide()
        panel.rows[i] = row
    end
    MyTargets.nameInput = panel
    return panel
end

function MyTargets.Prompt(app)
    if InCombatLockdown() then message("commandCombat"); return end
    if not StaticPopupDialogs or not StaticPopup_Show then return end
    local key = "QUESTTARGETS_ADD_PERSONAL_MOB"
    local db = NS.Database.Provider()
    local panel
    if db and type(db.Npc.GetAllIds) == "function" then panel = MyTargets.nameInput or createNameInput() end
    local function editBox(dialog)
        if panel then return panel.box end
        return dialog.GetEditBox and dialog:GetEditBox() or dialog.editBox or dialog.EditBox
    end
    local function accept(dialog)
        return MyTargets.Add(app, editBox(dialog):GetText())
    end
    StaticPopupDialogs[key] = {
        text = NS.L("myTargetsNamePrompt"),
        button1 = ADD or OKAY or "OK",
        button2 = CANCEL or "Cancel",
        button3 = NS.L("myTargetsImport"),
        OnAlt = function() promptList(app) end,
        hasEditBox = not panel,
        maxLetters = 120,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
        OnShow = function(dialog)
            local box = editBox(dialog)
            if panel then panel.dialog, panel.npc = dialog, db.Npc end
            box:SetText("")
            if panel then updateSuggestions(box) end
            box:SetFocus()
        end,
        OnHide = function()
            if panel then
                panel.catalog, panel.dialog, panel.npc = nil, nil, nil
                panel.box:ClearFocus()
            end
        end,
        OnAccept = function(dialog) return not accept(dialog) end,
        EditBoxOnEnterPressed = function(box)
            local dialog = box:GetParent()
            if accept(dialog) then dialog:Hide() end
        end,
    }
    StaticPopup_Show(key, nil, nil, nil, panel)
end
