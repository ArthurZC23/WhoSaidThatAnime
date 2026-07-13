local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})

local HitboxSpatialQuery = {}
HitboxSpatialQuery.__index = HitboxSpatialQuery
HitboxSpatialQuery.className = "HitboxSpatialQuery"

function HitboxSpatialQuery.new(basePart, kwargs)
    kwargs = kwargs or {}
    local self = {
        callbacks = {
            preQuery = {},
            postQuery = {},
        },
        hitbox = basePart,
        owner = kwargs.owner,
        _maid = Maid.new(),
        spatialQueryMethod = kwargs.spatialQueryMethod or "GetPartBoundsInBox",
        overlapParams = OverlapParams.new(),
        result = {},
        queryProcessors = {},
        debug = kwargs.debug or {},
    }
    setmetatable(self, HitboxSpatialQuery)

    if kwargs.overlapParamsProps then
        self:setOverlapParams(kwargs.overlapParamsProps)
    end

    return self
end

function HitboxSpatialQuery:setOverlapParams(props)
    TableUtils.setInstance(self.overlapParams, props)
end

function HitboxSpatialQuery:query(kwargs)
    local result
    if self.spatialQueryMethod == "GetPartBoundsInBox" then
        result = workspace:GetPartBoundsInBox(self.hitbox.CFrame, self.hitbox.Size, self.overlapParams)
    elseif self.spatialQueryMethod == "GetPartBoundsInRadius" then
        result = workspace:GetPartBoundsInRadius(self.hitbox.Position, kwargs.Size, self.overlapParams)
    elseif self.spatialQueryMethod == "GetPartsInPart" then
        result = workspace:GetPartsInPart(self.hitbox, self.overlapParams)
    else
        error(("Spatial Query %s is not supported."):format(self.spatialQueryMethod))
    end

    return result
end

function HitboxSpatialQuery:addQueryProcessor(processor)
    table.insert(self.queryProcessors, processor)
end

function HitboxSpatialQuery:queryEachTick(runServiceMethod, tickType, tickCooldown)
    tickType = tickType or "frame"
    tickCooldown = tickCooldown or 1

    local function _query(step)
        for _, cb in ipairs(self.callbacks.preQuery) do
            cb(self)
        end

        local newResult = self:query()
        local previousResult = self.result

        if self.debug.printQuery then
            if next(newResult) ~= nil then
                print(("%s Query for hitbox %s"):format(BigBen.tickType.frame, self.hitbox:GetFullName()))
                for _, result in ipairs(newResult) do
                    print(result:GetFullName())
                end
            end
        end

        local acc = {}
        for _, processor in ipairs(self.queryProcessors) do
            acc = processor:processQuery(previousResult, newResult, acc)
        end

        self.result = newResult

        for _, cb in ipairs(self.callbacks.postQuery) do
            cb(self)
        end
    end
    self._maid:Add(BigBen.every(tickCooldown, runServiceMethod, tickType, true):Connect(_query), "Disconnect", "queryEachTick")
    -- Execute in the same frame
    -- self._maid:Add(
    --     _query,
    --     nil,
    --     "lastQuery"
    -- )
end

function HitboxSpatialQuery:addPreQueryCallback(id, cb)
    self.callbacks.preQuery[id] = cb
end

function HitboxSpatialQuery:removePreQueryCallback(id)
    self.callbacks.preQuery[id] = nil
end

function HitboxSpatialQuery:addPostQueryCallback(id, cb)
    self.callbacks.postQuery[id] = cb
end

function HitboxSpatialQuery:removePostQueryCallback(id)
    self.callbacks.postQuery[id] = nil
end

function HitboxSpatialQuery:Destroy()
    for _, processor in ipairs(self.queryProcessors) do
        processor:Destroy()
    end
    self._maid:Remove("queryEachTick")
    -- self._maid:Remove("lastQuery")
    self._maid:Destroy()
end

return HitboxSpatialQuery