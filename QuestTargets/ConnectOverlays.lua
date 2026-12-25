local _, NS = ...
local Overlay, Contract, Core = NS.TrackerOverlay, NS.SourceContract, NS.Core
local Service = {}
NS.ConnectOverlays = Service

-- The engine grants this channel only to Connect during registration.
-- A plugin receives no frame or live quest entry.
local records, owners, pool, free = {}, {}, {}, {}
local fields = Contract.Keys("rowId questID x y size level strata")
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
            or not Overlay.Number(r.x) or not Overlay.Number(r.y)
            or math.abs(r.x)>65536 or math.abs(r.y)>65536
            or not Overlay.Number(r.size) or r.size<8 or r.size>64
            or (r.level~=nil and not Contract.Integer(r.level,0)) or (r.level or 0)>10000
            or (r.strata~=nil and not strata[r.strata]) then return end
        seen[r.rowId] = true
        output[i]={rowId=r.rowId, questID=r.questID, x=r.x, y=r.y, size=r.size,
            level=r.level or 3, strata=r.strata or "MEDIUM", GetFrameLevel=level, GetFrameStrata=layer}
    end
    return output
end

local function entryFor(questID)
    local app = NS.app
    if not app or not app.loggedIn or app.dirty then return end
    if app.turnInEntries and app.turnInEntries[questID] then return app.turnInEntries[questID] end
    for _, entry in ipairs(Core.QuestEntriesFor(app,true)) do
        if entry.questID == questID and entry.name then return entry end
    end
end

local function valid(button)
    local record, row = button.provider, button.slot
    if not record or not row or InCombatLockdown() or entryFor(row.questID) ~= button.entry then return false end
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
    Overlay.Clear(button)
    record.buttons[index], button.provider = nil,nil
    free[#free+1] = button
end

local function render(record)
    local settings = Core.TargetFeedbackSettings(NS.app.db,record.feedback)
    for i=1,32 do
        local row = record.rows[i]
        local entry = row and not row.expired and entryFor(row.questID)
        if entry then
            local button = record.buttons[i]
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
            local hovered = (button.entry ~= entry or button.x ~= row.x or button.y ~= row.y
                or button.size ~= row.size) and GameTooltip:IsOwned(button)
            Overlay.Place(button,row,entry,row.x,row.y,row.size,settings,true)
            if hovered then
                if NS.app.db.showTooltips and button:IsMouseOver() and valid(button) then NS.UI.Tooltip(button)
                elseif GameTooltip:IsOwned(button) then GameTooltip:Hide() end
            end
        else
            release(record,i)
        end
    end
    return true
end

function Service.Open(logical,current,id)
    if InCombatLockdown() or not Contract.Text(logical,96) or not logical:match("^tracker:[a-z][a-z0-9._%-]*$")
        or type(current) ~= "function" then return nil,"INVALID_OVERLAY" end
    if owners[logical] or NS.SourceRegistry.Reserved(logical,id) then return nil,"DUPLICATE_SOURCE" end
    local handle = {}
    records[handle] = {logical=logical, current=current, rows={}, buttons={},
        feedback=logical == "tracker:questie" and "questie" or "questList"}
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
    return true
end

function Service.Sync(app)
    if not next(records) or InCombatLockdown() then return end
    for _, record in pairs(records) do render(record) end
    Overlay.UpdateFocusMarks(pool,app)
end

function Service.Focus(app)
    if #pool > 0 and not InCombatLockdown() then Overlay.UpdateFocusMarks(pool,app) end
end
