local _, NS = ...
local Launchers = {}
NS.PickerLaunchers = Launchers

local prefixes = {"ActionButton", "MultiBarBottomLeftButton", "MultiBarBottomRightButton",
    "MultiBarRightButton", "MultiBarLeftButton", "MultiBar5Button", "MultiBar6Button", "MultiBar7Button"}
local arrows = {}
local events, pending, lastOwnedIndex

local function ownedIndex(app)
    if app.db.masterMacroEnabled then return NS.MasterMacro.OwnedIndex(app) end
end

local function matches(owner, index)
    if not index then return false end
    local slot = owner:GetPagedID()
    if not NS.Core.Readable(slot) or type(slot) ~= "number" or slot < 1 then return false end
    local kind, id = GetActionInfo(slot)
    return NS.Core.Readable(kind) and kind == "macro" and NS.Core.Readable(id) and id == index
end

-- Blizzard's CalculateAction uses the button ID and its bar's actionpage.
-- The restricted environment exposes GetActionInfo and GetActionBarPage.
local secureMatch = [[
    local index = self:GetAttribute("qtMacroIndex")
    if not index then return false end
    local owner = self:GetParent()
    local slot = owner:GetID()
    if slot > 0 then
        local bar = self:GetFrameRef("qtBar")
        local page = owner:GetAttribute("actionpage") or bar:GetAttribute("actionpage") or GetActionBarPage()
        slot = slot + (page - 1) * 12
    else
        slot = owner:GetAttribute("action") or 1
    end
    local kind, id = GetActionInfo(slot)
    return kind == "macro" and id == index
]]

-- All supported clients set pressAndHoldAction in ActionButton:Update(), also
-- on page changes and ACTIONBAR_SLOT_CHANGED. Only change our own child.
local secureUpdate = [[
    if control:RunAttribute("qtMatchesSlot") then control:Show() else control:Hide() end
]]

local function createArrow(app, owner, native)
    local arrow = CreateFrame("Button", nil, owner, "SecureActionButtonTemplate")
    arrows[owner] = arrow
    arrow:Hide()
    -- Keep the hit rectangle within its own slot, including on stacked bars.
    arrow:SetPoint("TOP", owner, "TOP")
    arrow:EnableMouse(true)
    arrow:RegisterForClicks("LeftButtonUp")
    arrow:SetAttribute("useOnKeyDown", false)
    if arrow.SetPassThroughButtons then
        arrow:SetPassThroughButtons("RightButton", "MiddleButton", "Button4", "Button5")
    end
    local texture = "Interface\\Buttons\\UI-ScrollBar-ScrollUpButton-"
    arrow:SetNormalTexture(texture .. "Up")
    arrow:SetPushedTexture(texture .. "Down")
    arrow:SetHighlightTexture(texture .. "Highlight", "ADD")
    for _, region in ipairs({arrow:GetNormalTexture(), arrow:GetPushedTexture(), arrow:GetHighlightTexture()}) do
        region:SetTexCoord(0.20, 0.80, 0.25, 0.75)
    end
    arrow:SetScript("OnEnter", function(self)
        if not app.db.showTooltips then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(NS.L("pickerBinding"))
        GameTooltip:Show()
    end)
    arrow:SetScript("OnLeave", function(self)
        if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
    end)
    if native then
        arrow.isPickerSlotCurrent = function(self)
            local current = ownedIndex(app)
            -- UPDATE_MACROS can still be queued when the player clicks.
            if self:GetAttribute("qtMacroIndex") ~= current then self:SetAttribute("qtMacroIndex", current) end
            return matches(owner, current)
        end
    end
    NS.TargetPicker.BindLauncher(app, arrow, owner)
    if native and owner.bar and SecureHandlerWrapScript and SecureHandlerSetFrameRef then
        SecureHandlerSetFrameRef(arrow, "qtBar", owner.bar)
        arrow:SetAttribute("qtMatchesSlot", secureMatch)
        SecureHandlerWrapScript(owner, "OnAttributeChanged", arrow,
            [[if name == "pressandholdaction" then return nil, true end]], secureUpdate)
        SecureHandlerWrapScript(arrow, "OnClick", arrow,
            [[if not self:RunAttribute("qtMatchesSlot") then return false end]])
    end
    return arrow
end

local function sizeArrow(arrow, owner)
    local width = math.min(18, owner:GetWidth() * 0.65)
    local height = math.min(11, owner:GetHeight() * 0.3)
    if arrow:GetWidth() ~= width or arrow:GetHeight() ~= height then arrow:SetSize(width, height) end
end

local function watchBars(app)
    if events then return end
    events = CreateFrame("Frame")
    for _, event in ipairs({"ACTIONBAR_SLOT_CHANGED", "ACTIONBAR_PAGE_CHANGED", "UPDATE_BONUS_ACTIONBAR",
        "UPDATE_MACROS", "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_ENABLED"}) do
        events:RegisterEvent(event)
    end
    events:SetScript("OnEvent", function(_, event)
        if InCombatLockdown() then return end
        -- Lockdown can begin before the next timer runs. Revoke a changed
        -- macro identity now, even if a bar repaint is already queued.
        if event == "UPDATE_MACROS" and ownedIndex(app) ~= lastOwnedIndex then
            Launchers.Sync(app)
        end
        if pending then return end
        pending = true
        C_Timer.After(0, function()
            pending = nil
            Launchers.Sync(app)
        end)
    end)
end

function Launchers.SyncMaster(app, visible)
    if InCombatLockdown() then return end
    local master = NS.UI.master
    if not master then return end
    local arrow = arrows[master] or createArrow(app, master)
    sizeArrow(arrow, master)
    visible = visible and app.db.showPickerArrow ~= false
    if arrow:IsShown() ~= visible then arrow:SetShown(visible) end
end

function Launchers.Sync(app)
    if InCombatLockdown() or not app.db or not NS.UI.master then return end
    watchBars(app)
    local index = GetActionInfo and ownedIndex(app)
    lastOwnedIndex = index
    for _, prefix in ipairs(prefixes) do
        for number = 1, 12 do
            local owner = _G[prefix .. number]
            if owner and not (owner.IsForbidden and owner:IsForbidden()) and owner.GetPagedID then
                local native = arrows[owner]
                -- Prebuild children even on hidden pages so secure Blizzard
                -- updates can expose a newly occupied slot during lockdown.
                if not native and index then native = createArrow(app, owner, true) end
                if native then
                    sizeArrow(native, owner)
                    if native:GetAttribute("qtMacroIndex") ~= index then native:SetAttribute("qtMacroIndex", index) end
                    local shown = matches(owner, index)
                    if native:IsShown() ~= shown then native:SetShown(shown) end
                end
            end
        end
    end
end
