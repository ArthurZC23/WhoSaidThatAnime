local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local Set = Mod:find({"DataStructures", "Set"})
local SignalE = Mod:find({"Signal", "Event"})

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
        _maid = Maid.new(),
        spatialQueryMethod = kwargs.spatialQueryMethod or "GetPartBoundsInBox",
        overlapParams = OverlapParams.new(),
        result = {},
        -- monitors = {
        --     enter = false,
        --     exit = false,
        --     kept = false,
        --     unique = false,
        -- },
        -- groups = {},
        -- enabledGroups = {},
        -- touchers = {},
        queryProcessors = {}
    }
    setmetatable(self, HitboxSpatialQuery)

    -- if kwargs.monitors then
    --     for monitor, val in pairs(kwargs.monitors) do
    --         self:setMonitor(monitor, val)
    --     end
    -- end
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

    self._maid:Add(BigBen.every(tickCooldown, runServiceMethod, tickType, true):Connect(function()
        for _, cb in ipairs(self.callbacks.preQuery) do
            cb(self)
        end

        local newResult = self:query()
        local previousResult = self.result

        ------------------------------------------------
        -- process result according with the processors I put for this hitbox
        local acc = {}
        for _, processor in ipairs(self.queryProcessors) do
            acc = processor:processQuery(self, previousResult, newResult, acc)
        end

        -- Processor is an obj that has events that I connect to. Decouple hitbox from the type of processing you can make on top of the basic funcitonality
        ------------------------------------------------

        -- local updatedSets = false
        -- local newResultSet
        -- local previousResultSet

        -- for monitor, isMonitorActive in ipairs(self.monitors) do
        --     if isMonitorActive then
        --         if not updatedSets then
        --             newResultSet = Set.new(newResult, {
        --                 createSetFrom = "Values"
        --             })
        --             previousResultSet = Set.new(previousResult, {
        --                 createSetFrom = "Values"
        --             })
        --             updatedSets = true
        --         end
        --         self.updateMonitor[monitor](self, newResultSet, previousResultSet)
        --     end
        -- end

        self.result = newResult
        -- self.resultSet = newResultSet
        -- for _, cb in ipairs(self.callbacks) do
        --     task.spawn(cb, self)
        -- end

        for _, cb in ipairs(self.callbacks.postQuery) do
            cb(self)
        end

    end))
end

-- function HitboxSpatialQuery:addGroup(groupName, groupCriteria)
    -- self.groups[groupName] = {
        -- groupCriteria = groupCriteria,
        -- members = {},
    -- }
-- end

-- function HitboxSpatialQuery:enableGroup(groupName, groupCriteria)
    -- self.enabledGroups[groupName] = true
-- end

-- function HitboxSpatialQuery:groupParts(parts, groupName)
    -- local group = self.groups[groupName]
    -- for _, part in pairs(parts) do
        -- local isFromGroup, inGroupKey = group.groupCriteria(part)
        -- if isFromGroup then
            -- group.members[inGroupKey] = group.members[inGroupKey] or {}
            -- group.members[inGroupKey][part] = true
        -- end
    -- end
-- end

-- function HitboxSpatialQuery:TouchedGroup(group, monitor)
    -- monitor = monitor or "all"
    -- self.touchers[group] = self.touchers[group] or {}
    -- self.touchers[group][monitor].signal = self.touchers[group][monitor].signal or self._maid:Add(SignalE.new())
    -- return self.touchers[group][monitor].signal
-- end

-- HitboxSpatialQuery.updateMonitor = {
    -- enter = function(self, newResultSet, previousResultSet)
        -- self.enterHits = Set.difference(newResultSet, previousResultSet)
    -- end,
    -- exit = function(self, newResultSet, previousResultSet)
        -- self.exitHits = Set.difference(previousResultSet, newResultSet)
    -- end,
    -- kept = function(self, newResultSet, previousResultSet)
        -- local keptHits = Set.intersection(newResultSet, previousResultSet)
        -- local repeatedHits = Set.intersection(keptHits, self.keptHits)
        -- for hitPart in pairs(keptHits) do
            -- if repeatedHits[hitPart] then
                -- self.keptHits[hitPart] += 1
            -- else
                -- self.keptHits[hitPart] = 1
            -- end
        -- end
    -- end,
    -- unique = function(self, newResultSet, previousResultSet)
        -- if self.unique then
            -- self.uniqueHits = Set.union(self.uniqueHits, newResultSet)
        -- else
            -- self.uniqueHits = self.uniqueHits or previousResultSet
        -- end
    -- end,
-- }

-- function HitboxSpatialQuery:setMonitor(key, value)
    -- self.monitors[key] = value
-- end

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
    self._maid:Destroy()
end

return HitboxSpatialQuery