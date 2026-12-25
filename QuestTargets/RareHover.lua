local _, NS = ...
local Hover, Integration = {}, NS.RareScanner
NS.RareHover = Hover
local button, feedback, active, last
local PULSE_DURATION, PULSE_ALPHA = 0.42, 0.62
local strata = NS.SourceContract.Keys("BACKGROUND LOW MEDIUM HIGH DIALOG FULLSCREEN FULLSCREEN_DIALOG TOOLTIP")
local keys = NS.SourceContract.Keys("name x y width height strata level")
local number = NS.TrackerOverlay.Number

local function createFeedback()
    feedback = CreateFrame("Frame", nil, UIParent)
    Integration.feedback = feedback
    feedback:SetFrameStrata("TOOLTIP")
    feedback:EnableMouse(false)
    local ring = feedback:CreateTexture(nil, "ARTWORK")
    ring:SetAllPoints()
    ring:SetTexture("Interface\\AddOns\\QuestTargets\\Textures\\RarePulse")
    ring:SetVertexColor(0.55, 0.88, 0.86)
    feedback:Hide()
    feedback:SetScript("OnUpdate", function(self, delta)
        self.age = self.age + delta
        local progress = self.age / PULSE_DURATION
        if progress >= 1 then
            self:Hide()
            return
        end
        local size = self.startSize * (1 + progress * 0.95)
        self:SetSize(size, size)
        self:SetAlpha(PULSE_ALPHA * (1 - progress))
    end)
end

local function plainLeftClick(mouseButton)
    return mouseButton == "LeftButton" and not InCombatLockdown()
        and not IsShiftKeyDown() and not IsControlKeyDown() and not IsAltKeyDown()
end

local function pulseAt(frame)
    local x, y = frame:GetCenter()
    local scale = NS.TrackerOverlay.Scale(frame)
    local w,h = frame:GetWidth(),frame:GetHeight()
    if not (scale and number(x) and number(y) and number(w) and number(h)) then return end
    local size = math.max(w,h) * scale
    feedback:ClearAllPoints()
    feedback:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x * scale, y * scale)
    feedback.startSize = size * 1.2
    feedback.age = 0
    feedback:SetSize(feedback.startSize, feedback.startSize)
    feedback:SetAlpha(PULSE_ALPHA)
    feedback:Show()
end

local function forward(event)
    if active and active.HoverEvent then pcall(active.HoverEvent,event) end
end

function Hover.Clear()
    if InCombatLockdown() then active, last = nil,nil; return end
    forward("clear")
    active, last = nil,nil
    if button then
        button:Hide()
        if button:GetAttribute("macrotext1") then button:SetAttribute("macrotext1",nil) end
    end
end

-- A host pin may have been pooled since OnEnter, including between mouse
-- down and mouse up. Recheck before executing an exact-name macro.
local function sync()
    if InCombatLockdown() then return end
    if not active then Hover.Clear(); return end
    local ok, r = pcall(active.GetHover)
    if not ok or not NS.SourceContract.Fields(r,keys) or not NS.Core.SafeName(r.name)
        or not number(r.x) or not number(r.y) or not number(r.width) or not number(r.height)
        or r.width <= 0 or r.height <= 0 or r.width > 512 or r.height > 512
        or not strata[r.strata] or not NS.SourceContract.Integer(r.level,0) or r.level > 65530 then
        Hover.Clear()
        return
    end
    if not last or r.x ~= last.x or r.y ~= last.y then
        button:ClearAllPoints()
        button:SetPoint("CENTER", UIParent, "BOTTOMLEFT", r.x,r.y)
    end
    if not last or r.width ~= last.width or r.height ~= last.height then button:SetSize(r.width,r.height) end
    if not last or r.strata ~= last.strata then button:SetFrameStrata(r.strata) end
    if not last or r.level ~= last.level then button:SetFrameLevel(r.level+5) end
    local name = NS.Core.SafeName(r.name)
    if not last or name ~= last.name then button:SetAttribute("macrotext1","/targetexact "..name) end
    last = {x=r.x,y=r.y,width=r.width,height=r.height,strata=r.strata,level=r.level,name=name}
    if not button:IsShown() then button:Show() end
    return true
end

local function clicked(self, mouseButton, down)
    if not down and plainLeftClick(mouseButton) and self:GetAttribute("macrotext1") then pulseAt(self) end
end

local function initialize()
    local gate = CreateFrame("Frame", nil, UIParent, "SecureHandlerStateTemplate")
    RegisterStateDriver(gate, "visibility", "[combat] hide; show")
    button = CreateFrame("Button", "QuestTargetsRareScannerTarget", gate, "SecureActionButtonTemplate")
    Integration.button = button
    button:Hide()
    button:RegisterForClicks("LeftButtonUp")
    button:SetAttribute("useOnKeyDown", false)
    button:SetAttribute("type1", "macro")
    createFeedback()
    button:SetScript("PostClick", clicked)
    for _, modifier in ipairs({"shift-", "ctrl-", "alt-", "ctrl-shift-", "alt-shift-", "alt-ctrl-", "alt-ctrl-shift-"}) do
        button:SetAttribute(modifier .. "type1", "")
    end
    button:SetScript("PreClick", sync)
    button:SetScript("OnEnter", function()
        if not InCombatLockdown() then forward("enter") end
    end)
    button:SetScript("OnLeave", function()
        if InCombatLockdown() then return end
        forward("leave")
        Hover.Clear()
    end)
    -- Only a visible hovered pin needs movement tracking.
    button:SetScript("OnUpdate",sync)
    local events = CreateFrame("Frame")
    events:RegisterEvent("PLAYER_REGEN_ENABLED")
    events:SetScript("OnEvent",Hover.Clear)
end

function Hover.Show(hooks,pulse)
    if InCombatLockdown() or not hooks.GetHover or type(RegisterStateDriver) ~= "function" then return end
    if not button then initialize() end
    active = hooks
    if sync() and pulse then pulseAt(button) end
end
