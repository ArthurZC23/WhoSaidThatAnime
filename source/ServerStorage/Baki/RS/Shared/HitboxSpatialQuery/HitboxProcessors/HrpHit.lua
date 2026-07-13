local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local TableUtils = Mod:find({"Table", "Utils"})

local RootF = script.Parent
local BaseClass = require(RootF:WaitForChild("HitboxBaseClass"))

local HrpHit = {}
HrpHit.__index = HrpHit
setmetatable(HrpHit, BaseClass)
HrpHit.className = "HrpHit"

HrpHit.criteria  = {}
HrpHit.criteria.__index = HrpHit.criteria
setmetatable(HrpHit.criteria , BaseClass.criteria)

function HrpHit.new(hitboxObj, kwargs)
    local self = BaseClass.new(hitboxObj, kwargs)
    setmetatable(self, HrpHit)
    setmetatable(self.criteria, HrpHit.criteria)
    return self
end

function HrpHit:processQuery(previousResult, newResult, acc)
    self.queryHits = {}
    self.isNew = {}

    for _, hit in ipairs(newResult) do
        -- print(hit:GetFullName())
        if hit.Name ~= "HumanoidRootPart" then continue end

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

function HrpHit:Destroy()
    self._maid:Destroy()
end

return HrpHit