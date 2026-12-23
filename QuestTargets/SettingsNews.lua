local addonName, NS = ...
local SettingsNews = {}
NS.SettingsNews = SettingsNews

-- List the changed setting keys for each release that introduces them.
local changes = {
    ["1.9.19"] = {pickerOpenDown = true, pickerOpenLeft = true, pickerOpenRight = true},
    ["1.9.16"] = {rareScannerIntegration = true, wowProIntegration = true, openXPIntegration = true},
    ["1.9.15"] = {rareScannerIntegration = true},
    ["1.9.8"] = {patchNotes = true},
    ["1.9.7"] = {
        pickerBinding = true, rareScannerZone = true, introSettings = true,
        questieTrackerButtons = true, ellesmereTrackerButtons = true, flareUITrackerButtons = true,
        oneMoreQuestTrackerButtons = true, daylightUITrackerButtons = true, questonTrackerButtons = true,
    },
    ["1.9.6"] = {actionBarMacros = true, showPickerMacroArrow = true},
    ["1.9.3"] = {questonTrackerButtons = true},
    ["1.9.1"] = {
        pickerBinding = true, showPickerArrow = true, showPickerMacroArrow = true, pickerCloseOutside = true,
        myTargetsIntegration = true, showMyTargetsButton = true, myTargetsAddCurrent = true,
        daylightUITrackerButtons = true,
        myTargetsTitle = true, masterDividerStyle = true,
        masterSpacing = true, masterBackground = true, masterBorder = true,
    },
    ["1.9.0"] = {
        actionBarMacros = true,
        adventureGuideIntegration = true,
        restedXPIntegration = true,
        restedXPBinding = true,
        itemTreeIntegration = true,
        rareScannerIntegration = true,
    },
    ["1.8.7"] = {oneMoreQuestTrackerButtons = true, showRareScannerButton = true, guidelimeIntegration = true},
    ["1.8.6"] = {
        introSettings = true,
        transparencyMode = true,
        groupQuestZones = true,
        questHighContrast = true,
        questContrastIntensity = true,
    },
}

function SettingsNews.Attach(category, pages, keys)
    local getMetadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
    local installed = getMetadata and getMetadata(addonName, "Version")
    local release = type(installed) == "string" and installed:match("^%d+%.%d+%.%d+")
    local changed = changes[release]
    if not changed or not SettingsPanel or not SettingsPanel.GetCategoryList then return end
    local list = SettingsPanel:GetCategoryList()
    if not list or not list.FindCategoryElementData or not list.ScrollBox or not list.ScrollBox.FindFrame then return end

    local seen = QuestTargetsNewsDB.settingsSeen
    if type(seen) ~= "table" or seen.release ~= release then
        seen = {release = release}
        QuestTargetsNewsDB.settingsSeen = seen
    end
    local remaining = 0
    for _, key in pairs(keys) do
        if changed[key] and not seen[key] then remaining = remaining + 1 end
    end
    if remaining == 0 then return end

    local watcher = CreateFrame("Frame", nil, SettingsPanel)
    local sidebar = CreateFrame("Frame", nil, watcher, "NewFeatureLabelTemplate")
    sidebar:SetScale(.8)
    sidebar:SetFrameStrata("HIGH")
    local badges, presented = {}, {}
    local elapsed = 0
    local anchor, offset

    watcher:SetScript("OnUpdate", function(_, delta)
        if InCombatLockdown() then return end
        elapsed = elapsed + delta
        if elapsed < .1 then return end
        elapsed = 0

        for _, page in ipairs(pages) do
            if page:IsVisible() and page.ScrollBox and page.ScrollBox.ForEachFrame then
                page.ScrollBox:ForEachFrame(function(row)
                    local key = keys[row:GetElementData()]
                    local badge = badges[row]
                    if key and changed[key] and row:IsVisible() and (not seen[key] or presented[key]) then
                        if not badge then
                            badge = CreateFrame("Frame", nil, row, "NewFeatureLabelTemplate")
                            badge:SetScale(.8)
                            badge:SetPoint("CENTER", row, "LEFT", 19, 0)
                            badges[row] = badge
                        end
                        badge:Show()
                        if not seen[key] then
                            seen[key], presented[key] = true, true
                            remaining = remaining - 1
                        end
                    elseif badge then
                        badge:Hide()
                    end
                end)
            end
        end

        local data = (remaining > 0 or next(presented)) and list:FindCategoryElementData(category)
        local row = data and list.ScrollBox:FindFrame(data)
        local label = row and row:IsVisible() and row.Label
        local width = label and label:GetStringWidth()
        if label and (label ~= anchor or width ~= offset) then
            sidebar:ClearAllPoints()
            sidebar:SetPoint("LEFT", label, "LEFT", (width + 5) / .8, 0)
        end
        anchor, offset = label, width
        sidebar:SetShown(not not label)
    end)
    watcher:SetScript("OnHide", function()
        sidebar:Hide()
        for _, badge in pairs(badges) do badge:Hide() end
        presented = {}
        if remaining == 0 then watcher:SetScript("OnUpdate", nil) end
    end)
end
