-- Read-only replay of the pre-2.0 announcement. The 2.0 welcome window
-- owns navigation and the addon list. No login listener or saved state here.
local _, NS = ...
if NS.engineBlocked then return end
local L, Notes = NS.L, NS.PatchNotes
local TEXT = 560
local gold, mint = {1, .83, .51}, {.60, .91, .82}
local brass, teal = {.59, .45, .24}, {.26, .55, .50}
local rule = {.31, .29, .25}

local function label(parent, width, align, color, font)
    local text = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    text:SetWidth(width)
    text:SetJustifyH(align or "LEFT")
    text:SetSpacing(3)
    if color then text:SetTextColor(unpack(color)) end
    return text
end

local function texture(parent, color, layer)
    local region = parent:CreateTexture(nil, layer or "BACKGROUND")
    region:SetColorTexture(color[1], color[2], color[3], 1)
    return region
end

-- Reuse the same anchors when switching language or page.
local function place(region, x, y, width, height)
    region:SetPoint("TOPLEFT", region:GetParent(), "TOPLEFT", x, -y)
    if width then region:SetSize(width, height) end
end

local function write(text, value, x, y)
    text:SetText(Notes.Highlight(value))
    place(text, x, y)
    text:Show()
    return math.ceil(text:GetStringHeight() or 0)
end

-- Center arrows on the nodes, independently of the caption's translated height.
local function leftArrow(parent, tip, tail)
    if not parent.CreateLine then
        local text = label(parent, tail - tip, "CENTER", gold)
        text:SetPoint("CENTER", parent, "LEFT", (tip + tail) / 2, 0)
        text:SetText("<--")
        return
    end
    local function stroke(x, y)
        local line = parent:CreateLine(nil, "ARTWORK")
        line:SetColorTexture(1, .83, .51, 1)
        line:SetThickness(2)
        line:SetStartPoint("LEFT", parent, tip, 0)
        line:SetEndPoint("LEFT", parent, x, y)
    end
    stroke(tail, 0)
    stroke(tip + 7, 6)
    stroke(tip + 7, -6)
end

local NODE, GAP = 162, 37
local STRIDE = NODE + GAP
local TIP, TAIL = 2 * STRIDE - GAP + 5, 2 * STRIDE - 5

local function diagram(parent)
    local d = CreateFrame("Frame", nil, parent)
    d.glow, d.tiles = {}, {}
    local function node(index)
        local tile = {outline = texture(d, rule), face = texture(d, {.065, .085, .105}, "BORDER")}
        local glow = texture(d, index == 1 and teal or brass, "ARTWORK")
        glow:SetAlpha(0)
        d.glow[index], d.tiles[index] = glow, tile
        return label(d, NODE - 12, "CENTER")
    end
    d.plugin, d.connect, d.core = node(1), node(2), node(3)
    d.core:SetText("Next!")
    d.connect:SetText("Next! Connect")
    d.target = label(d, NODE - 12, "CENTER", gold)
    d.bridge = label(d, NODE - 12, "CENTER", gold)
    d.required = label(d, NODE + STRIDE, "CENTER", gold)
    d.example = label(d, NODE, "CENTER", mint)
    d.required:SetPoint("BOTTOM", d, "TOPLEFT", (NODE + STRIDE) / 2, 7)
    d.example:SetPoint("BOTTOM", d, "TOPRIGHT", -NODE / 2, 7)
    d.plus = label(d, GAP, "CENTER", gold, "GameFontNormalLarge")
    d.plus:SetPoint("CENTER", d, "LEFT", NODE + GAP / 2, 0)
    d.plus:SetText("+")
    d.arrow = CreateFrame("Frame", nil, d)
    d.arrow:SetAllPoints(d)
    leftArrow(d.arrow, TIP, TAIL)
    d.pulse = texture(d, {1, .98, .83}, "OVERLAY")
    d.pulse:SetSize(9, 3)
    d.pulse:Hide()
    return d
end

local function stop(d)
    d:SetScript("OnUpdate", nil)
    d.pulse:Hide()
    for _, glow in ipairs(d.glow) do glow:SetAlpha(0) end
end

local function play(d)
    if not d.arrow:IsShown() then return end
    local get = C_CVar and C_CVar.GetCVarBool or GetCVarBool
    if type(get) == "function" and get("CameraReduceUnexpectedMovement") then return end
    local elapsed = 0
    d:SetScript("OnUpdate", function(self, dt)
        elapsed = elapsed + dt
        if elapsed >= 2 then stop(self); return end
        local phase = (elapsed - .72) / .55
        if phase >= 0 and phase <= 1 then
            self.pulse:SetPoint("CENTER", self, "LEFT", TAIL + (TIP - TAIL) * phase, 0)
            self.pulse:Show()
        else
            self.pulse:Hide()
        end
        local alpha = .58 * math.abs(math.sin(elapsed * math.pi))
        self.glow[1]:SetAlpha(elapsed < 1 and alpha or 0)
        self.glow[2]:SetAlpha(elapsed >= 1 and alpha or 0)
        self.glow[3]:SetAlpha(elapsed >= 1 and alpha or 0)
    end)
end

local function height(text)
    return math.ceil(text:GetStringHeight() or 0)
end

-- Use the 2.0 snapshot. Direct integrations do not have a plugin tile.
local function exampleFor(items)
    if not items then return "RestedXP" end
    for _, item in ipairs(items) do
        if item.status == "active" then return item.title end
    end
    for _, item in ipairs(items) do
        if item.status ~= "builtin" and item.status ~= "unavailable" then return item.title end
    end
end

local function layout(w, items)
    local y = write(w.heading, L("noticeTitle"), 0, 0) + 16
    for i, key in ipairs({"noticeHello", "noticeWhy", "noticeChange", "noticeTarget"}) do
        y = y + write(w.lines[i], L(key), 0, y) + 10
    end
    local d = w.diagram
    local example = exampleFor(items)
    d.required:SetText(L("noticeRequired"))
    d.example:SetText(example and L("noticeExample"):format(example) or L("noticeSetup"))
    d.plugin:SetText(example and "Next! for " .. example or L("noticeEmpty"))
    d.arrow:SetShown(not not example)
    d.target:SetText(L("noticeTargeting"))
    d.bridge:SetText(L("noticeBridge"))
    local h = math.max(54, height(d.plugin) + 16, height(d.core) + height(d.target) + 20,
        height(d.connect) + height(d.bridge) + 20)
    y = y + 9 + math.max(height(d.required), height(d.example)) + 7
    place(d, 0, y, TEXT, h)
    for i, tile in ipairs(d.tiles) do
        local x = (3 - i) * STRIDE
        place(tile.outline, x, 0, NODE, h)
        place(tile.face, x + 1, 1, NODE - 2, h - 2)
        place(d.glow[i], x + 1, 1, NODE - 2, h - 2)
    end
    local function pair(title, subtitle, x)
        local center = x + NODE / 2
        title:SetPoint("CENTER", d, "LEFT", center, (height(subtitle) + 4) / 2)
        subtitle:SetPoint("CENTER", d, "LEFT", center, -(height(title) + 4) / 2)
    end
    pair(d.core, d.target, 0)
    pair(d.connect, d.bridge, STRIDE)
    d.plugin:SetPoint("CENTER", d, "LEFT", 2 * STRIDE + NODE / 2, 0)
    y = y + h + 16
    w.today:SetText(L("noticeToday"))
    local band = height(w.today) + 16
    place(w.band, 0, y, TEXT, band)
    w:SetHeight(y + band)
    return y + band
end

function NS.CreateConnectAnnouncement(parent)
    local page = CreateFrame("Frame", nil, parent)
    page:SetPoint("TOP", parent, "TOP", 0, -40)
    page:SetWidth(TEXT)
    page.heading = label(page, TEXT, "CENTER", gold, "GameFontNormalLarge")
    page.lines = {}
    for i = 1, 4 do page.lines[i] = label(page, TEXT) end
    page.diagram = diagram(page)
    page.band = texture(page, {.065, .18, .16}, "BORDER")
    page.today = label(page, TEXT - 18, "CENTER", mint)
    page.today:SetPoint("CENTER", page.band, "CENTER", 0, 0)
    page.Layout = layout
    function page:Play() play(self.diagram) end
    function page:Stop() stop(self.diagram) end
    page:SetScript("OnHide", page.Stop)
    return page
end
