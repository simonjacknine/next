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

-- One row per section, in the same order for every translation. Older
-- releases keep their published Markdown, including any closing paragraphs.
local changeTypes = {
    ["1.9.8"] = {
        {"fixed", "improved"}, -- Macros
        {"fixed", "fixed", "fixed"}, -- Targeting
        {"fixed", "improved"}, -- Quest Tracker
        {"improved"}, -- Patch Notes
    },
    ["1.9.7"] = {
        {"new", "fixed"}, -- Macros
        {"fixed", "fixed"}, -- Targeting
        {"fixed", "improved"}, -- RareScanner
        {"fixed", "fixed"}, -- Quest Tracker
        {"fixed", "fixed", "improved", "important", "improved", "new"}, -- Controls and diagnostics
    },
}

local function makeRelease(entry, id, locale)
    local lines, markdown = {}, {}
    local types = changeTypes[entry.version]
    local changes = types and #types == #entry.sections and {} or nil
    for i, section in ipairs(entry.sections) do
        local title = plainText(section.title)
        lines[#lines + 1] = title
        markdown[#markdown + 1] = "### " .. section.title
        -- Fall back to the full Markdown if a draft has unmapped content.
        if changes and (#types[i] ~= #section.items or section.items.paragraph) then changes = nil end
        for j, item in ipairs(section.items) do
            local text = plainText(item)
            lines[#lines + 1] = "• " .. text
            markdown[#markdown + 1] = "- " .. item
            if changes then
                changes[#changes + 1] = {type = types[i][j], text = title .. " – " .. text}
            end
        end
        if section.items.paragraph then
            lines[#lines + 1] = plainText(section.items.paragraph)
            markdown[#markdown + 1] = ""
            markdown[#markdown + 1] = section.items.paragraph
        end
    end
    return {
        id = id, version = entry.version, date = entry.date, locale = entry.locale or locale,
        lines = lines, markdown = table.concat(markdown, "\n"), changes = changes,
    }
end

local function getReleases(entries, locale, current, after)
    local releases = {}
    for _, entry in ipairs(entries) do
        local id = releaseId(entry.version)
        if id and id <= current and (not after or id > after) then
            releases[#releases + 1] = makeRelease(entry, id, locale)
        end
    end
    return releases
end

local queued

-- Register after preferences have loaded, and again when the player changes
-- language. Each callback keeps the language advertised by its own profile.
function NS.RegisterGazette()
    local receiver = _G.AddonGazette
    if receiver == nil and C_AddOns and type(C_AddOns.DoesAddOnExist) == "function" then
        if not C_AddOns.DoesAddOnExist("AddonGazette") then return end
        if type(C_AddOns.GetAddOnEnableState) == "function"
            and C_AddOns.GetAddOnEnableState("AddonGazette") == 0 then return end
    end

    local getMetadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
    local installed = getMetadata and getMetadata(addonName, "Version")
    local version = type(installed) == "string" and installed:match("^%d+%.%d+%.%d+")
    local current = version and releaseId(version)
    if not current or current == 0 then return end
    local locale = NS.LANGUAGES[NS.Language()]
    local entries = NS.PatchNotesData[locale]
    local found = false
    for _, entry in ipairs(entries) do
        if entry.version == version then found = true; break end
    end
    if not found then return end

    local provider = {
        schemaVersion = 1,
        currentReleaseId = current,
        currentVersion = version,
        getReleases = function(after) return getReleases(entries, locale, current, after) end,
        profile = {
            title = "Next!", category = "quests", logo = "Textures/QuestCompassUp.tga",
            author = getMetadata(addonName, "Author"), description = NS.L("masterTip1"),
            locale = locale, refreshLocale = true,
        },
    }
    if receiver ~= nil then
        queued = nil
        if type(receiver) == "table" and receiver.apiVersion == 1 and type(receiver.Register) == "function" then
            pcall(receiver.Register, addonName, provider)
        end
        return
    end

    local pending = _G.AddonGazettePendingV1
    if pending == nil then
        pending = {}
        _G.AddonGazettePendingV1 = pending
    end
    if type(pending) ~= "table" then return end
    if queued and type(pending[queued]) == "table" and pending[queued][1] == addonName then
        pending[queued][2] = provider
    else
        queued = #pending + 1
        pending[queued] = {addonName, provider}
    end
end
