local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local Collisions = Mod:find({"Collisions"})
local CollisionsGroups = Data.Collisions.CollisionGroupsData
local Cronos = Mod:find({"Cronos", "Cronos"})
local BigBen = Mod:find({"Cronos", "BigBen"})

local function setAttributes()

end
setAttributes()

local CollectableSpawnerS = {}
CollectableSpawnerS.__index = CollectableSpawnerS
CollectableSpawnerS.className = "CollectableSpawner"
CollectableSpawnerS.TAG_NAME = CollectableSpawnerS.className

CollectableSpawnerS.bag = {}

function CollectableSpawnerS.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableSpawnerS)

    if not self:getFields() then return end
    self:getSpawns()
    self:start()
    self:addObjToBag()

    return self
end

function CollectableSpawnerS:addObjToBag()
    CollectableSpawnerS.bag[self.rarity] = self
end


function CollectableSpawnerS:getSpawns()
    self.emptySpawns = {}
    self.numSpawns = 0
    for i, desc in ipairs(self.RootModel:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        table.insert(self.emptySpawns, desc)
    end
end

function CollectableSpawnerS:spawn(kwargs)
    if self.numSpawns >= 7 then
        return
    end
    local Collectable = Data.Collectables.Collectables.idData[kwargs.id].Model:Clone()
    Collisions.setCollisionGroupRecursive(Collectable, CollisionsGroups.names.Collectable)
    local idx, Spawn = self:sampleEmptySpawn()
    local maid = self._maid:Add2(Maid.new(), ("Collectable_%s"):format(idx))
    local duration =  kwargs.duration or 60
    local t0 = Cronos:getTime()
    Collectable:SetAttribute("t1", t0 + duration)
    Collectable:SetAttribute("duration", duration)
    Collectable:SetAttribute("lvl", kwargs.lvl)
    Collectable:AddTag("CollectableSpawnMap")
    maid:Add2(Collectable.Destroying:Connect(function()
        self.numSpawns -= 1
        self.emptySpawns[idx] = Spawn
    end))
    Collectable:PivotTo(Spawn:GetPivot())
    Collectable.Parent = workspace.Tmp.CollectablesSpawnMap
end

function CollectableSpawnerS:spawnRandom()
    local kwargs = {
        id = self:sampleCollectable(),
        lvl = 1,
    }
    -- if RunService:IsStudio() then
    --     kwargs.duration = 8
    -- end
    self:spawn(kwargs)
end

function CollectableSpawnerS:start()
    self._maid:Add(BigBen.every(6, "Heartbeat", "time_", true):Connect(function()
        self:spawnRandom()
    end))
end

local Sampler = Mod:find({"Math", "Sampler"})
function CollectableSpawnerS:sampleCollectable()
    local CollectablesData = Data.Collectables.Collectables
    local assets = CollectablesData.assetsIdsByRarity[self.rarity]
    self.samplerCollectable = self.samplerCollectable or Sampler.new()
    local assetId = self.samplerCollectable:sampleArray(assets)

    return assetId
end

function CollectableSpawnerS:sampleEmptySpawn()
    self.samplerEmptySpawn = self.samplerEmptySpawn or Sampler.new()
    local Spawn, idx = self.samplerEmptySpawn:sampleArray(self.emptySpawns)
    self.numSpawns += 1
    table.remove(self.emptySpawns, idx)
    return idx, Spawn
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableSpawnerS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.Skeleton = self.RootModel:FindFirstAncestor("Skeleton")
            if not self.Skeleton then return end

            self.Area = self.Skeleton.Parent
            if not self.Area then return end

            self.rarity = self.Area:GetAttribute("rarity")
            if not self.rarity then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableSpawnerS:Destroy()
    self._maid:Destroy()
end

return CollectableSpawnerS