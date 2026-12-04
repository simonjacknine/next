local addonName, NS = ...
local Core, UI = NS.Core, NS.UI
local Tracker = {buttons = {}}
NS.DaylightUITracker = Tracker

local SLOT_KEY, SLOT_WIDTH = "target", 16
local api, view, registered, queued
local slots, entries, byID = {}, nil, {}

local function interface()
    local build = GetBuildInfo and select(4, GetBuildInfo())
    local public = DaylightUI and DaylightUI.API
    if type(build) ~= "number" or build < 16000 or build >= 17000
        or type(RegisterStateDriver) ~= "function" or type(public) ~= "table"
        or public.major ~= 1 or type(public.minor) ~= "number" or public.minor < 22
        or type(public.For) ~= "function" or type(public.GetQuestRow) ~= "function" then return end
    if api ~= public or not view then
        local scoped = public.For(addonName)
        if type(scoped) ~= "table" or type(scoped.AddQuestSlot) ~= "function"
            or type(scoped.RemoveQuestSlot) ~= "function" or type(scoped.RefreshQuestSlots) ~= "function" then return end
        api, view = public, scoped
    end
    return view
end

function Tracker.Available()
    return interface() ~= nil
end

local function clear(button)
    if not button.entry then return end
    if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
    button.entry, button.slot = nil, nil
    button.fallbackIndex, button.fallbackFinisherIndex = nil, nil
    button:SetAttribute("macrotext1", nil)
    button.focusMark:Hide()
    button:Hide()
end

local function position(slot, questID)
    if not registered or not slot:IsVisible() or api.GetQuestRow(questID) ~= slot:GetParent() then return end
    local x, y = slot:GetCenter()
    if not Core.Readable(x) or not Core.Readable(y) or type(x) ~= "number" or type(y) ~= "number" then return end
    local scale = slot:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local size = math.min(SLOT_WIDTH, slot:GetHeight())
    if size > 0 and scale > 0 then return x * scale, y * scale, size * scale end
end

local function valid(button)
    local slot, entry = button.slot, button.entry
    local app = NS.app
    if not slot or not entry or app.db.hotkeysOnly or app.db.daylightUITrackerButtons == false
        or not slots[slot] or slots[slot].questID ~= entry.questID or byID[entry.questID] ~= entry then return false end
    local x, y, size = position(slot, entry.questID)
    return x and math.abs(x - button.x) < 0.12 and math.abs(y - button.y) < 0.12
        and math.abs(size - button.size) < 0.12
end

local function createButton()
    local index = #Tracker.buttons + 1
    -- DaylightUI must be able to move and recycle its unprotected slots in combat.
    local button = CreateFrame("Button", "QuestTargetsDaylightUITarget" .. index,
        UIParent, "SecureActionButtonTemplate,SecureHandlerStateTemplate")
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetAttribute("type1", "macro")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("_onstate-combat", "if newstate == 'combat' then self:Hide() end")
    RegisterStateDriver(button, "combat", "[combat] combat; peace")
    UI.SetTargetButtonTextures(button)
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    button.focusMark = UI.CreateFocusMark(button, button, SLOT_WIDTH)
    button:SetScript("PreClick", function(self, mouseButton, down)
        if down or InCombatLockdown() or mouseButton ~= "LeftButton" then return end
        if not valid(self) then self:SetAttribute("macrotext1", nil); return end
        Core.PrepareQuestRowClick(self, NS.app, "questList")
    end)
    button:SetScript("PostClick", function(self, mouseButton, down)
        if down or InCombatLockdown() or not valid(self) then return end
        if mouseButton == "RightButton" then
            UI.ToggleFocus(NS.app, self.entry)
        elseif mouseButton == "LeftButton" then
            Core.RecordClickResult()
            self:SetAttribute("macrotext1", (Core.EntryMacro(self.entry, Core.TargetFeedbackSettings(NS.app.db, "questList"))))
        end
    end)
    button:SetScript("OnEnter", function(self) if valid(self) then UI.Tooltip(self) end end)
    button:SetScript("OnLeave", function() GameTooltip:Hide() end)
    button:Hide()
    Tracker.buttons[index] = button
    return button
end

function Tracker.UpdateFocusMarks(app)
    for _, button in ipairs(Tracker.buttons) do
        local focused = button:IsShown() and button.entry and button.entry.questID == app.db.focusQuestID
        if button.focusMark:IsShown() ~= (focused == true) then button.focusMark:SetShown(focused == true) end
    end
end

local function render(app, idle)
    if InCombatLockdown() then return end
    local settings = Core.TargetFeedbackSettings(app.db, "questList")
    for slot, binding in pairs(slots) do
        local entry = byID[binding.questID]
        local button = binding.button
        local x, y, size
        if entry then x, y, size = position(slot, entry.questID) end
        if x then
            if not button then
                button = createButton()
                binding.button = button
            end
            if button.entry and button.entry.questID ~= entry.questID then clear(button) end
            if size ~= button.size then button:SetSize(size, size); button.size = size end
            if x ~= button.x or y ~= button.y then
                button:ClearAllPoints()
                button:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
                button.x, button.y = x, y
            end
            local strata, level = slot:GetFrameStrata(), slot:GetFrameLevel() + 1
            if button:GetFrameStrata() ~= strata then button:SetFrameStrata(strata) end
            if button:GetFrameLevel() ~= level then button:SetFrameLevel(level) end
            if not idle or button.entry ~= entry then
                local macro = Core.EntryMacro(entry, settings)
                if button:GetAttribute("macrotext1") ~= macro then button:SetAttribute("macrotext1", macro) end
            end
            button.entry, button.slot = entry, slot
            if not button:IsShown() then button:Show() end
        elseif button then
            clear(button)
        end
    end
    Tracker.UpdateFocusMarks(app)
end

local function queueRender()
    if queued or InCombatLockdown() then return end
    queued = true
    C_Timer.After(0, function()
        queued = nil
        render(NS.app)
    end)
end

local function slotHidden(slot)
    if InCombatLockdown() then return end
    local binding = slots[slot]
    if binding and binding.button then clear(binding.button) end
end

local function updateEntries(source)
    if entries == source then return false end
    local nextByID, changed = {}, false
    for _, entry in ipairs(source or {}) do
        if entry.name then
            nextByID[entry.questID] = entry
            if not byID[entry.questID] then changed = true end
        end
    end
    for id in pairs(byID) do if not nextByID[id] then changed = true; break end end
    entries, byID = source, nextByID
    return changed
end

function Tracker.Sync(app, idle)
    if not app.db or InCombatLockdown() then return end
    local wanted = not app.db.hotkeysOnly and app.db.daylightUITrackerButtons ~= false and interface() or nil
    if not registered and not wanted then return end
    local changed = updateEntries(wanted and Core.QuestEntriesFor(app, true) or nil)
    if registered and registered ~= wanted then
        registered.RemoveQuestSlot(SLOT_KEY)
        registered = nil
    end
    if wanted and registered ~= wanted then
        registered = wanted
        if not wanted.AddQuestSlot(SLOT_KEY, {
            width = SLOT_WIDTH,
            show = function(quest) return registered == wanted and byID[quest.questID] ~= nil end,
            draw = function(slot, quest)
                if registered ~= wanted then return end
                if not slots[slot] then
                    slots[slot] = {}
                    slot:HookScript("OnHide", slotHidden)
                    slot:HookScript("OnShow", queueRender)
                end
                slots[slot].questID = quest.questID
                queueRender()
            end,
        }) then registered = nil end
    elseif wanted and changed then
        wanted.RefreshQuestSlots()
    end
    render(app, idle)
end
