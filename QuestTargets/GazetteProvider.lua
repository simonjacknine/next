local addonName, NS = ...

local function releaseId(version)
    local major, minor, patch = version:match("^(%d+)%.(%d+)%.(%d+)$")
    if not major then return end
    major, minor, patch = tonumber(major), tonumber(minor), tonumber(patch)
    if major > 2146 or minor > 999 or patch > 999 then return end
    return major * 1000000 + minor * 1000 + patch
end

local function plainText(value)
    return (value:gsub("%*%*(.-)%*%*", "%1"))
end

local getMetadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
local installed = getMetadata and getMetadata(addonName, "Version")
local version = installed and installed:match("^%d+%.%d+%.%d+")
local current = version and releaseId(version)
if not current then return end

local entries = NS.PatchNotesData[NS.LanguageCode(GetLocale())] or NS.PatchNotesData.enUS
local function getReleases(after)
    local releases = {}
    for _, entry in ipairs(entries) do
        local id = releaseId(entry.version)
        if id and id <= current and (not after or id > after) then
            local lines, markdown = {}, {}
            for _, section in ipairs(entry.sections) do
                lines[#lines + 1] = plainText(section.title)
                markdown[#markdown + 1] = "### " .. section.title
                for _, item in ipairs(section.items) do
                    lines[#lines + 1] = "• " .. plainText(item)
                    markdown[#markdown + 1] = "- " .. item
                end
                if section.items.paragraph then
                    lines[#lines + 1] = plainText(section.items.paragraph)
                    markdown[#markdown + 1] = ""
                    markdown[#markdown + 1] = section.items.paragraph
                end
            end
            releases[#releases + 1] = {
                id = id, version = entry.version, date = entry.date,
                lines = lines, markdown = table.concat(markdown, "\n"),
            }
        end
    end
    return releases
end

local provider = {
    schemaVersion = 1,
    currentReleaseId = current,
    currentVersion = version,
    getReleases = getReleases,
    profile = {
        title = "Next!",
        category = "quests",
        description = getMetadata(addonName, "Notes"),
        logo = "Textures/QuestCompassUp.tga",
    },
}
local receiver = _G.AddonGazette
if type(receiver) == "table" and receiver.apiVersion == 1 and type(receiver.Register) == "function" then
    receiver.Register(addonName, provider)
else
    local pending = _G.AddonGazettePendingV1
    if type(pending) ~= "table" then
        pending = {}
        _G.AddonGazettePendingV1 = pending
    end
    pending[#pending + 1] = { addonName, provider }
end