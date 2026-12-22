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
local metadata = NS.GazetteReleases
metadata["1.9.19"].types = {
    {"added", "changed", "added"}, -- Mrrml's exercises, replay and effects
}
metadata["1.9.18"].types = {
    {"fixed"}, -- Questie tracker
    {"fixed"}, -- Feedback diagnostics
}
metadata["1.9.17"].types = {
    {"changed", "changed"}, -- RareScanner zone search and removed marks
    {"fixed"}, -- WoW-Pro module status
}
metadata["1.9.16"].types = {
    {"fixed"}, -- RareScanner area overlays
    {"added"}, -- WoW-Pro
    {"added"}, -- OpenXP
    {"added"}, -- Patch notes window
}
metadata["1.9.15"].types = {
    {"important"}, -- Temporary RareScanner targeting pause
}
metadata["1.9.14"].types = {
    {"fixed"}, -- Performance
}
metadata["1.9.13"].types = {
    {"important"}, -- QuestieDB update for WoW Forever
}
metadata["1.9.12"].types = {
    {"fixed"}, -- Macros
}
metadata["1.9.11"].types = {
    {"fixed"}, -- Gamepad
}
metadata["1.9.10"].types = {
    {"added"}, -- Gamepad
    {"changed"}, -- Macros
}
metadata["1.9.9"].types = {
    {"fixed", "fixed"}, -- Macros
    {"fixed"}, -- Targeting
    {"changed"}, -- Addon Gazette
}
metadata["1.9.8"].types = {
    {"fixed", "changed"}, -- Macros
    {"fixed", "fixed", "fixed"}, -- Targeting
    {"fixed", "changed"}, -- Quest Tracker
    {"changed"}, -- Patch Notes
}
metadata["1.9.7"].types = {
    {"added", "fixed"}, -- Macros
    {"fixed", "fixed"}, -- Targeting
    {"fixed", "changed"}, -- RareScanner
    {"fixed", "fixed"}, -- Quest Tracker
    {"fixed", "fixed", "changed", "important", "changed", "added"}, -- Controls and diagnostics
}

local legacyTypes = {
    added = "new", changed = "improved", fixed = "fixed", important = "important",
    deprecated = "important", removed = "important", security = "important",
}

local function makeRelease(entry, id, locale, modern, withdrawals)
    local lines, markdown = {}, {}
    local info = metadata[entry.version]
    local types = info.types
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
                local kind = types[i][j]
                changes[#changes + 1] = {type = modern and kind or legacyTypes[kind], text = title .. " – " .. text}
            end
        end
        if section.items.paragraph then
            lines[#lines + 1] = plainText(section.items.paragraph)
            markdown[#markdown + 1] = ""
            markdown[#markdown + 1] = section.items.paragraph
        end
    end
    return {
        id = id, version = entry.version, date = info.date, locale = entry.locale or locale,
        yanked = withdrawals and info.yanked or nil,
        lines = lines, markdown = table.concat(markdown, "\n"), changes = changes,
    }
end

local function supportsV11(api)
    return type(api) == "table" and api.apiVersion == 1
        and type(api.apiMinorVersion) == "number" and api.apiMinorVersion >= 1
end

local function supports(api, feature)
    return supportsV11(api) and (type(api.features) ~= "table" or api.features[feature] ~= false)
end

local function getReleases(entries, locale, current, after, api)
    local releases = {}
    local modern = supports(api, "keepAChangelog")
    local withdrawals = supports(api, "yankedReleases")
    for _, entry in ipairs(entries) do
        local id = releaseId(entry.version)
        if id and id <= current and (not after or id > after) then
            releases[#releases + 1] = makeRelease(entry, id, locale, modern, withdrawals)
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
    if not metadata[version] or metadata[version].yanked then return end
    local found, yankedIds = false, {}
    for _, entry in ipairs(entries) do
        if entry.version == version then found = true end
        if metadata[entry.version].yanked then
            local id = releaseId(entry.version)
            if id and id < current then yankedIds[#yankedIds + 1] = id end
        end
    end
    if not found then return end

    local provider = {
        -- Both generations accept a v1 queue entry. The receiver is available
        -- by the time it asks for the body, even if Next! loaded first.
        schemaVersion = supportsV11(receiver) and 1.1 or 1,
        currentReleaseId = current,
        currentVersion = version,
        getReleases = function(after)
            return getReleases(entries, locale, current, after, receiver or _G.AddonGazette)
        end,
        profile = {
            title = "Next!", category = "quests", logo = "Textures/QuestCompassUp.tga",
            author = getMetadata(addonName, "Author"), description = NS.L("masterTip1"),
            locale = locale, refreshLocale = true,
        },
    }
    -- Cached imports may never ask for the withdrawn row. v1 ignores this
    -- optional field when it drains the shared queue.
    if #yankedIds > 0 and (receiver == nil or supports(receiver, "yankedReleases")) then
        provider.yankedIds = yankedIds
    end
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
