local _, NS = ...
local UI, L = NS.UI, NS.L

local function button(parent, text, width, callback)
    local frame = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    frame:SetSize(width, 22)
    frame:SetText(text)
    frame:SetScript("OnClick", callback)
    return frame
end

-- Forever routes native popups through the protected gamepad input stack.
-- Both startup notices remain usable if the player changes input devices.
local function startupNotice()
    local notice = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    notice:Hide()
    notice:SetFrameStrata("DIALOG")
    notice:SetPoint("TOP", UIParent, "TOP", 0, -96)
    notice:SetSize(460, 180)
    notice:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", tile=true, tileSize=16, edgeSize=16,
        insets={left=4, right=4, top=4, bottom=4}})
    notice:SetBackdropColor(0.06, 0.06, 0.06, 1)
    notice.title = notice:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    notice.title:SetWidth(420)
    notice.title:SetPoint("TOPLEFT", 20, -18)
    notice.title:SetJustifyH("LEFT")
    notice.detail = notice:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    notice.detail:SetWidth(420)
    notice.detail:SetJustifyH("LEFT")
    local function dismiss()
        notice:UnregisterEvent("PLAYER_STARTED_MOVING")
        if notice.editBox and notice.editBox:HasFocus() then notice.editBox:ClearFocus() end
        notice:Hide()
    end
    notice.ok = button(notice, OKAY or "OK", 174, dismiss)
    notice:SetScript("OnEvent", function()
        if NS.Gamepad.Enabled() then dismiss() end
    end)
    return notice, dismiss
end

local function showNotice(notice, title, detail, action)
    notice.title:SetText(title)
    local top = 28 + math.max(18, notice.title:GetStringHeight() or 0)
    notice.detail:SetPoint("TOPLEFT", 20, -top)
    notice.detail:SetText(detail)
    notice:SetHeight(top + math.max(48, notice.detail:GetStringHeight() or 0) + (notice.editBox and 92 or 60))
    local okOffset = notice.editBox and 92 or 154
    notice.ok:SetPoint("BOTTOM", action and okOffset or 0, 18)
    notice:RegisterEvent("PLAYER_STARTED_MOVING")
    notice:Show()
end

function UI.DatabaseNoticeActive()
    return (NS.app and NS.app.databaseNoticePending) or (UI.databaseNotice and UI.databaseNotice:IsShown())
end

function UI.ShowDatabaseNotice(url)
    if UI.databaseNotice or InCombatLockdown() then return end
    local notice, dismiss = startupNotice()
    UI.databaseNotice = notice
    local edit = CreateFrame("EditBox", nil, notice, "InputBoxTemplate")
    notice.editBox = edit
    edit:SetAutoFocus(false)
    edit:SetSize(410, 24)
    edit:SetPoint("BOTTOM", 0, 54)
    edit:SetText(url)
    edit:SetScript("OnEscapePressed", dismiss)
    edit:SetScript("OnEnterPressed", dismiss)
    notice.selectLink = button(notice, L("selectLink"), 174, function()
        edit:SetText(url)
        edit:SetFocus()
        edit:HighlightText()
    end)
    notice.selectLink:SetPoint("BOTTOM", -92, 18)
    showNotice(notice, L("dbInstallForeverTitle"), L("dbInstallForeverText"), true)
end

function UI.ShowConnectNotice(message, enable)
    if InCombatLockdown() then return end
    local notice = UI.connectNotice
    if not notice then
        local dismiss
        notice, dismiss = startupNotice()
        UI.connectNotice = notice
        notice.action = button(notice, L("connectEnable"), 296, function()
            if InCombatLockdown() or not notice.enable then return end
            dismiss()
            notice.enable()
        end)
        notice.action:SetPoint("BOTTOM", -62, 18)
    end
    notice.enable = enable
    notice.action:SetShown(enable ~= nil)
    notice.ok:SetWidth(enable and 112 or 174)
    notice.ok:SetText(enable and (CANCEL or "Cancel") or (OKAY or "OK"))
    showNotice(notice, "Next! Connect", message, enable)
end
