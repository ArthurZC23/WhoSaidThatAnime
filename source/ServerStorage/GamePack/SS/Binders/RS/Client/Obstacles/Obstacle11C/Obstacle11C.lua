local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local function setAttributes()

end
setAttributes()

local Obstacle11C = {}
Obstacle11C.__index = Obstacle11C
Obstacle11C.className = "Obstacle11"
Obstacle11C.TAG_NAME = Obstacle11C.className

function Obstacle11C.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, Obstacle11C)

    if not self:getFields() then return end
    self:startObstacle()

    return self
end

local Promise = Mod:find({"Promise", "Promise"})
function Obstacle11C:spawn()
    local maid = self._maid:Add2(Maid.new(), "Spawn")
    self.KillBlockMover = maid:Add(ReplicatedStorage.Assets.Obstacles.Obstacle11.KillBlockMover:Clone())
    local blockSpeed = self.RootModel:GetAttribute("blockSpeed")
    self.KillBlockMover:PivotTo(self.BlockP0:GetPivot())
    self.Block = self.KillBlockMover.Model.Block
    self.Block.CanTouch = true
    self.Block.CanCollide = false
    self.Ref = self.KillBlockMover.Skeleton.Ref
    self.Ref.CanTouch = true
    self.Block.AlignPosition.MaxVelocity = blockSpeed
    self.Block.AlignPosition.Attachment1 = self.BlockP1.A1
    self.Block.AlignOrientation.Attachment1 = self.BlockP1.A1
    CollectionService:AddTag(self.Block, "KillBlock")
    self.KillBlockMover.Parent = self.BlockContainer
end

function Obstacle11C:waitForSpawnToReachGoal()
    local monsterMaxLifetime = 60
    local ok, err = Promise.race({
        Promise.fromEvent(self.Ref.Touched, function(hit)
            return hit == self.BlockP1
        end),
        Promise.delay(monsterMaxLifetime)
    })
    :await()
    if not ok then warn(tostring(err)) end
end

function Obstacle11C:despawn()
    self._maid:Remove("Spawn")
end

function Obstacle11C:startObstacle()
    self._maid:Add(Promise.try(function()
        while true do
            task.wait(self.RootModel:GetAttribute("CooldownBeforeSpawn"))
            self:spawn()
            self:waitForSpawnToReachGoal()
            self:despawn()
        end
    end))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function Obstacle11C:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.BlockP0 = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="BlockP0"})
            if not self.BlockP0 then return end

            self.BlockP1 = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="BlockP1"})
            if not self.BlockP1 then return end

            self.BlockContainer = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="BlockContainer"})
            if not self.BlockContainer then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function Obstacle11C:Destroy()
    self._maid:Destroy()
end

return Obstacle11C