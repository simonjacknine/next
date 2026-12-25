local _, NS = ...
local Overlay, Contract, Core = NS.TrackerOverlay, NS.SourceContract, NS.Core
local Service = {}
NS.ConnectOverlays = Service

-- The engine grants this channel only to Connect during registration.
-- A plugin receives no frame or live quest entry.
local records, owners, pool, free = {}, {}, {}, {}
local fields = Contract.Keys("rowId questID x y size level strata turnIn")
local strata = Contract.Keys("BACKGROUND LOW MEDIUM HIGH DIALOG")
local function level(row) return row.level end
local function layer(row) return row.strata end

local function validate(rows)
    local n = Contract.Length(rows,32)
    if not n then return end
    local output, seen = {}, {}
    for i=1,n do
        local r = rows[i]
        if not Contract.Fields(r,fields) or not Contract.Text(r.rowId,80) or seen[r.rowId]
            or not Contract.Integer(r.questID,1)
            or (r.turnIn~=nil and type(r.turnIn)~="boolean")
            or not Overlay.Number(r.x) or not Overlay.Number(r.y)
            or math.abs(r.x)>65536 or math.abs(r.y)>65536
            or not Overlay.Number(r.size) or r.size<8 or r.size>64
            or (r.level~=nil and not Contract.Integer(r.level,0)) or (r.level or 0)>10000
            or (r.strata~=nil and not strata[r.strata]) then return end
        seen[r.rowId] = true
        output[i]={rowId=r.rowId, questID=r.questID, turnIn=r.turnIn, x=r.x, y=r.y, size=r.size,
            level=r.level or 3, strata=r.strata or "MEDIUM", GetFrameLevel=level, GetFrameStrata=layer}
    end
    return output
end

-- Rebuild the ID lookup once per native snapshot. Drag/scroll callbacks
-- use the existing entries and never enumerate the log or query QuestieDB.
local source, readySource, index, readyIndex, revision
local function changed(before, after)
    if not before then return true end
    for id in pairs(before) do if not after[id] then return true end end
    for id in pairs(after) do if not before[id] then return true end end
    return false
end

local function refreshIndex(forLayout)
    local app = NS.app
    if not app or not app.loggedIn or InCombatLockdown() then return end
    -- A tracker can publish its only layout before the batched quest update.
    -- Keep the last complete eligibility set for placement only. A dirty
    -- snapshot must never validate clicks or replace the committed index.
    if app.dirty then return forLayout and index ~= nil end
    local entries = Core.QuestEntriesFor(app,true)
    if entries ~= source or app.turnInEntries ~= readySource then
        local current, ready = {}, app.turnInEntries or {}
        for _, entry in ipairs(entries) do
            if entry.name then current[entry.questID] = entry end
        end
        if changed(index,current) or changed(readyIndex,ready) then revision = (revision or 0) + 1 end
        source, readySource, index, readyIndex = entries, app.turnInEntries, current, ready
    end
    return true
end

function Service.HasTarget(id, turnIn)
    if not Contract.Integer(id,1) or not refreshIndex(true) then return false end
    if turnIn then return readyIndex[id] ~= nil end
    return index[id] ~= nil
end

local function entryFor(row)
    if row.turnIn == true then return readyIndex[row.questID] end
    -- Existing v1 providers without a role retain their original fallback.
    if row.turnIn == nil and readyIndex[row.questID] then return readyIndex[row.questID] end
    return index[row.questID]
end

local function valid(button, forLayout)
    local record, row = button.provider, button.slot
    if not record or not row or not refreshIndex(forLayout) or entryFor(row) ~= button.entry then return false end
    local ok, current = pcall(record.current,row.rowId,row.questID)
    if button.slot ~= row or button.provider ~= record then return false end
    if ok and Core.Readable(current) and current == true then return true end
    -- A recycled row must stay detached until the host publishes fresh geometry.
    row.expired = true
    Overlay.Clear(button)
    return false
end

local function release(record,index)
    local button = record.buttons[index]
    if not button then return end
    -- A replacement can arrive as detach then attach in one rendered frame.
    -- Remember only that an owned tooltip was visible. Never keep its text.
    if GameTooltip:IsOwned(button) then record.hoverFrame = GetTime() end
    Overlay.Clear(button)
    record.buttons[index], button.provider = nil,nil
    free[#free+1] = button
end

local function render(record)
    local app = NS.app
    local ready = refreshIndex(true)
    local settings = Core.TargetFeedbackSettings(app.db,record.feedback)
    for i=1,32 do
        local row = record.rows[i]
        local entry = ready and row and not row.expired and entryFor(row)
        local button = record.buttons[i]
        -- Follow the same visible quest during the update. Keep new positions
        -- in record.rows, but disarm recycled and removed rows until Sync.
        if entry and app.dirty and (not button or not button:IsShown() or button.entry ~= entry
            or (app.removedQuests and app.removedQuests[row.questID])) then entry = nil end
        if entry then
            if not button then
                button = table.remove(free)
                if not button then
                    if #pool >= 96 then return false end
                    button = Overlay.Create("QuestTargetsConnectOverlay"..(#pool+1),16,valid)
                    pool[#pool+1] = button
                end
                record.buttons[i],button.provider = button,record
                button.feedbackKey = record.feedback
            end
            local moved = button.entry ~= entry or button.x ~= row.x or button.y ~= row.y or button.size ~= row.size
            local hovered = moved and (GameTooltip:IsOwned(button)
                or (record.hoverFrame and record.hoverFrame == GetTime() and not GameTooltip:IsShown()))
            Overlay.Place(button,row,entry,row.x,row.y,row.size,settings,true)
            if hovered then
                if NS.app.db.showTooltips and button:IsMouseOver() and valid(button,true) then
                    record.hoverFrame = nil
                    NS.UI.Tooltip(button)
                elseif GameTooltip:IsOwned(button) then GameTooltip:Hide() end
            end
        else
            release(record,i)
        end
    end
    return true
end

local feedback = {["tracker:questie"]="questie", ["tracker:ellesmere"]="ellesmere"}

function Service.Open(logical,current,id,onTargets)
    if InCombatLockdown() or not Contract.Text(logical,96) or not logical:match("^tracker:[a-z][a-z0-9._%-]*$")
        or type(current) ~= "function" or (onTargets and type(onTargets) ~= "function") then return nil,"INVALID_OVERLAY" end
    if owners[logical] or NS.SourceRegistry.Reserved(logical,id) then return nil,"DUPLICATE_SOURCE" end
    local handle = {}
    records[handle] = {logical=logical, current=current, rows={}, buttons={},
        feedback=feedback[logical] or "questList", onTargets=onTargets}
    owners[logical] = handle
    return handle
end

function Service.Update(handle,rows)
    local record = records[handle]
    if not record or InCombatLockdown() then return nil,"INACTIVE" end
    local safe = validate(rows)
    record.rows = safe or {}
    if not render(record) then
        record.rows = {}
        render(record)
        return nil,"LIMIT"
    end
    Overlay.UpdateFocusMarks(pool,NS.app)
    if not safe then return nil,"INVALID_ROWS" end
    return true
end

function Service.Close(handle)
    local record = records[handle]
    if not record or InCombatLockdown() then return nil,"INACTIVE" end
    records[handle], owners[record.logical] = nil,nil
    for i=1,32 do release(record,i) end
    if not next(records) then source, readySource, index, readyIndex = nil, nil, nil, nil end
    return true
end

-- Hide is owned by the secure state driver. Only discard Lua assignments
-- here. No pre-combat layout can be replayed if Core resumes before Connect.
function Service.Suspend()
    for _, record in pairs(records) do
        record.rows, record.revision = {}, nil
        for _, button in pairs(record.buttons) do
            if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
        end
    end
end

function Service.Sync(app)
    if not next(records) or InCombatLockdown() then return end
    local ready = refreshIndex()
    for handle, record in pairs(records) do
        if ready and record.onTargets and record.revision ~= revision then
            record.revision = revision
            record.onTargets()
        end
        if records[handle] == record then render(record) end
    end
    Overlay.UpdateFocusMarks(pool,app)
end

function Service.Focus(app)
    if #pool > 0 and not InCombatLockdown() then Overlay.UpdateFocusMarks(pool,app) end
end
