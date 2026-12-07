local _, NS = ...
local Core, UI = NS.Core, NS.UI
local Overlay = {}
NS.TrackerOverlay = Overlay

-- Independent secure overlays let the tracker freely move or recycle its own frames in combat.
function Overlay.Clear(button)
    if not button.entry then return end
    if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
    button.entry, button.slot = nil, nil
    button.fallbackIndex, button.fallbackFinisherIndex = nil, nil
    button:SetAttribute("macrotext1", nil)
    button.focusMark:Hide()
    button:Hide()
end

function Overlay.Position(slot, width)
    local x, y = slot:GetCenter()
    if not Core.Readable(x) or not Core.Readable(y) or type(x) ~= "number" or type(y) ~= "number" then return end
    local scale = slot:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local size = math.min(width, slot:GetHeight())
    if size > 0 and scale > 0 then return x * scale, y * scale, size * scale end
end

function Overlay.Create(name, width, valid)
    local button = CreateFrame("Button", name,
        UIParent, "SecureActionButtonTemplate,SecureHandlerStateTemplate")
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:SetAttribute("type1", "macro")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("_onstate-combat", "if newstate == 'combat' then self:Hide() end")
    RegisterStateDriver(button, "combat", "[combat] combat; peace")
    UI.SetTargetButtonTextures(button)
    button:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    button.focusMark = UI.CreateFocusMark(button, button, width)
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
    return button
end

function Overlay.UpdateFocusMarks(buttons, app)
    for _, button in ipairs(buttons) do
        local focused = button:IsShown() and button.entry and button.entry.questID == app.db.focusQuestID
        if button.focusMark:IsShown() ~= (focused == true) then button.focusMark:SetShown(focused == true) end
    end
end

function Overlay.Place(button, slot, entry, x, y, size, settings, idle)
    if button.entry and button.entry.questID ~= entry.questID then Overlay.Clear(button) end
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
end
