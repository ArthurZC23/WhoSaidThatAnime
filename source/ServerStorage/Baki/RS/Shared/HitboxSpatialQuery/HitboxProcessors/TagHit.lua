local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SignalE = Mod:find({"Signal", "Event"})
local TableUtils = Mod:find({"Table", "Utils"})
local BigBen = Mod:find({"Cronos", "BigBen"})

local RootF = script.Parent
local BaseClass = require(RootF:WaitForChild("HitboxBaseClass"))

local TagHit = {}
TagHit.__index = TagHit
setmetatable(TagHit, BaseClass)
TagHit.className = "TagHit"

TagHit.criteria  = {}
TagHit.criteria.__index = TagHit.criteria
setmetatable(TagHit.criteria , BaseClass.criteria)

function TagHit.new(hitboxObj, tags, kwargs)
    local self = BaseClass.new(hitboxObj, kwargs)
    self.tags = tags
    setmetatable(self, TagHit)
    setmetatable(self.criteria, TagHit.criteria)
    return self
end

function TagHit:processQuery(previousResult, newResult, acc)
    self.queryHits = {}
    self.isNew = {}

    for _, hit in ipairs(newResult) do
        -- print(hit:GetFullName())
        local hasTags = true
        for _, tag in ipairs(self.tags) do
            -- print(tag)
            -- print(CollectionService:HasTag(hit, tag))
            if not CollectionService:HasTag(hit, tag) then
                hasTags = false
                break
            end
        end
        if not hasTags then continue end
        self.queryHits[hit] = true

        self.timestamps[hit] = self.timestamps[hit] or {-math.huge, -math.huge}
        self.timestamps[hit][2] = os.clock()

        if not self.uniqueHits[hit] then
            self.isNew[hit] = true
        end
        self.uniqueHits[hit] = true
    end

    for touchCriterion in pairs(self.signals) do
        self.criteria[touchCriterion](self)
        if self._maid.isDestroyed then return end
    end

    self.hits = self.queryHits
end

function TagHit:Destroy()
    self._maid:Destroy()
end

return TagHit