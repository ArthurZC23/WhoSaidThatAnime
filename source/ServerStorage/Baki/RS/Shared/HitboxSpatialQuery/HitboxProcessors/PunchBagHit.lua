local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local TableUtils = Mod:find({"Table", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local RootF = script.Parent
local BaseClass = require(RootF:WaitForChild("HitboxBaseClass"))

local binderHitDetector = SharedSherlock:find({"Binders", "getBinder"}, {tag="HitDetector"})
local binderCharState = SharedSherlock:find({"Binders", "getBinder"}, {tag="CharState"})

local PunchBagHit = {}
PunchBagHit.__index = PunchBagHit
setmetatable(PunchBagHit, BaseClass)
PunchBagHit.className = "PunchBagHit"

PunchBagHit.criteria  = {}
PunchBagHit.criteria.__index = PunchBagHit.criteria
setmetatable(PunchBagHit.criteria , BaseClass.criteria)

function PunchBagHit.new(hitboxObj, kwargs)
    local self = BaseClass.new(hitboxObj, kwargs)
    setmetatable(self, PunchBagHit)
    setmetatable(self.criteria, PunchBagHit.criteria)
    return self
end

function PunchBagHit:isCombatGroupValid(root)
    if not self.hitboxObj.owner then return true end
    local attackerId = self.hitboxObj.owner:GetAttribute("uid")
    local charState = binderCharState:getObj(root)
    if not charState then return true end
    local charCombatState = charState:get(S.Session, "Combat")
    local combatGroup = charCombatState.combatGroup
    if combatGroup.whitelist[attackerId] then return true end
    if combatGroup.blacklist[attackerId] then return false end
    if not next(combatGroup.whitelist) then return true end
end

function PunchBagHit:processQuery(previousResult, newResult, acc)
    self.queryHits = {}
    self.isNew = {}

    for _, hit in ipairs(newResult) do
        -- print(hit:GetFullName())
        local hitType = hit:GetAttribute("HitType")
        if hitType ~= "Hurtbox" then continue end

        local hitDetector = binderHitDetector:getObj(hit)
        if not hitDetector then continue end
        local root = hitDetector.refs.root
        local isHitValid = CollectionService:HasTag(root, "PunchBag")
        if not isHitValid then continue end

        local isModGhost = root:GetAttribute("isModGhost")
        if isModGhost then continue end

        if not self:isCombatGroupValid(root) then continue end

        self.queryHits[root] = true

        self.timestamps[root] = self.timestamps[root] or {-math.huge, -math.huge}
        self.timestamps[root][2] = os.clock()

        if not self.uniqueHits[root] then
            self.isNew[root] = true
        end
        self.uniqueHits[root] = true
    end

    for touchCriterion in pairs(self.signals) do
        self.criteria[touchCriterion](self)
        if self._maid.isDestroyed then return end
    end

    self.hits = self.queryHits
end

function PunchBagHit:Destroy()
    self._maid:Destroy()
end

return PunchBagHit