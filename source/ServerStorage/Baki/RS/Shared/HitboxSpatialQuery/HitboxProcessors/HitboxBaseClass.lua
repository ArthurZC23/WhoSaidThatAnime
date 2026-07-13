local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SignalE = Mod:find({"Signal", "Event"})
local TableUtils = Mod:find({"Table", "Utils"})
local BigBen = Mod:find({"Cronos", "BigBen"})

local HitboxBaseClass = {}
HitboxBaseClass.__index = HitboxBaseClass
HitboxBaseClass.className = "HitboxBaseClass"

function HitboxBaseClass.new(hitboxObj, kwargs)
    local self = {
        hitboxObj = hitboxObj,
        _maid = Maid.new(),
        hits = {},
        uniqueHits = {},
        hitCounter = {},
        signals = {},
        timestamps = {},
        kwargs = kwargs or {},
        filters = {},
        criteria = {},
    }
    setmetatable(self, HitboxBaseClass)

    return self
end

function HitboxBaseClass:addTouchEveryWithMaxTouchesCriteria(kwargs)
    self.criteria.TouchEveryWithMaxTouches = function()
        -- print("Touch every")
        -- print(self.hitboxObj.hitbox:GetFullName())
        -- print(self.queryHits)
        local cd = kwargs.cd
        local maxTouches = kwargs.maxTouches
        local touchCriteria = "TouchEveryWithMaxTouches"
        if not self.signals[touchCriteria] then return end
        local hits = TableUtils.deepCopy(self.queryHits)
        local filteredHits = {}
        for root in pairs(hits) do
            -- print(("[HitboxBaseClass:addTouchEveryCriteria] cd %s"):format(cd))
            -- print(self.timestamps[root][2])
            -- print(self.timestamps[root][1])
            -- print(self.timestamps[root][2] - self.timestamps[root][1])
            -- print(self.timestamps[root][2] - self.timestamps[root][1] >= cd)
            if self.timestamps[root][2] - self.timestamps[root][1] >= cd then
                self.hitCounter[root] = self.hitCounter[root] or 0
                if self.hitCounter[root] >= maxTouches then continue end
                self.hitCounter[root] += 1

                -- print(("Root: %s"):format(root:GetFullName()))
                self.timestamps[root][1] = self.timestamps[root][2]
                filteredHits[root] = true

            end
        end
        self.signals[touchCriteria] = self.signals[touchCriteria] or self._maid:Add(SignalE.new())
        self.signals[touchCriteria]:Fire(filteredHits, self.hitCounter, BigBen.tickType.frame)
    end
end

function HitboxBaseClass:addTouchEveryCriteria(kwargs)
    self.criteria.TouchEvery = function()
        -- print("Touch every")
        -- print(TableUtils.stringify(kwargs))
        -- print(debug.traceback(nil, 2))
        -- print(self.hitboxObj.hitbox:GetFullName())
        -- print(self.queryHits)
        local cd = kwargs.cd
        local touchCriteria = "TouchEvery"
        if not self.signals[touchCriteria] then return end
        local hits = TableUtils.deepCopy(self.queryHits)
        local filteredHits = {}
        for root in pairs(hits) do
            -- print(("[HitboxBaseClass:addTouchEveryCriteria] cd %s"):format(cd))
            -- print(self.timestamps[root][2])
            -- print(self.timestamps[root][1])
            -- print(self.timestamps[root][2] - self.timestamps[root][1])
            -- print(self.timestamps[root][2] - self.timestamps[root][1] >= cd)
            if self.timestamps[root][2] - self.timestamps[root][1] >= cd then
                -- print(("Root: %s"):format(root:GetFullName()))
                self.timestamps[root][1] = self.timestamps[root][2]
                filteredHits[root] = true
            end
        end
        self.signals[touchCriteria] = self.signals[touchCriteria] or self._maid:Add(SignalE.new())
        self.signals[touchCriteria]:Fire(filteredHits, BigBen.tickType.frame)
    end
end

HitboxBaseClass.criteria = {
    OneTouch = function(self)
        local touchCriteria = "OneTouch"
        if not self.signals[touchCriteria] then return end
        if next(self.isNew) == nil then return end
        local hit, _ = next(self.isNew)
        self.signals[touchCriteria] = self.signals[touchCriteria] or self._maid:Add(SignalE.new())
        self.signals[touchCriteria]:Fire(hit, BigBen.tickType.frame)
    end,
    FirstTouch = function(self)
        -- print("[FirstTouch] 1")
        local touchCriteria = "FirstTouch"
        if not self.signals[touchCriteria] then return end
        -- print("[FirstTouch] 2")
        if next(self.isNew) == nil then return end
        -- print("[FirstTouch] 3")
        local hits = TableUtils.deepCopy(self.isNew)
        self.signals[touchCriteria] = self.signals[touchCriteria] or self._maid:Add(SignalE.new())
        self.signals[touchCriteria]:Fire(hits, BigBen.tickType.frame)
        -- print("[FirstTouch] 4")
    end,
    AnyTouch = function(self)
        local touchCriteria = "AnyTouch"
        if not self.signals[touchCriteria] then return end
        local hits = TableUtils.deepCopy(self.queryHits)
        self.signals[touchCriteria]:Fire(hits, BigBen.tickType.frame)
    end,
}
HitboxBaseClass.criteria.__index = HitboxBaseClass.criteria

function HitboxBaseClass:Touched(touchCriterion, cb)
    -- local mt1 = getmetatable(self)
    -- local mt = getmetatable(self.criteria)
    assert(self.criteria[touchCriterion], ("Touch criterion %s doesn't exist."):format(touchCriterion))
    self.signals[touchCriterion] = self.signals[touchCriterion] or self._maid:Add(SignalE.new())
    self.signals[touchCriterion]:Connect(cb)
end

function HitboxBaseClass:Destroy()
    self._maid:Destroy()
end

return HitboxBaseClass