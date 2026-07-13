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

local Obstacle1C = {}
Obstacle1C.__index = Obstacle1C
Obstacle1C.className = "Obstacle1"
Obstacle1C.TAG_NAME = Obstacle1C.className

function Obstacle1C.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, Obstacle1C)

    if not self:getFields() then return end
    self:startObstacle()

    return self
end

local Promise = Mod:find({"Promise", "Promise"})
function Obstacle1C:startObstacle()
    Promise.try(function()
        local maid = self._maid:Add2(Maid.new(), "SetupMonster")
        local monsterSpeed = self.RootModel:GetAttribute("monsterSpeed")
        local Monster = maid:Add(ReplicatedStorage.Assets.Obstacles.Obstacle1.Monster:Clone())
        local MainPlatform = self.Obstacle.MainPlatform.Part
        local monsterMaxLifetime = 10 + MainPlatform.Size.Z / monsterSpeed
        Monster:PivotTo(self.Obstacle.Monster.MonsterP0:GetPivot())
        local MonsterP1 = self.Obstacle.Monster.MonsterP1
        Monster.AlignPosition.MaxVelocity = monsterSpeed
        Monster.AlignPosition.Attachment1 = MonsterP1.A1
        Monster.AlignOrientation.Attachment1 = MonsterP1.A1
        Monster.Parent = self.Obstacle.Monster
        CollectionService:AddTag(Monster, "KillBlock")
        return Promise.race({
            Promise.fromEvent(Monster.Touched, function(hit)
                return hit == MonsterP1
            end),
            Promise.delay(monsterMaxLifetime)
        })
    end)
    :finally(function()
        self._maid:Remove("SetupMonster")
        task.wait(self.RootModel:GetAttribute("monsterIntermission"))
        task.spawn(function() self:startObstacle() end)
    end)
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function Obstacle1C:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.Obstacle = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="Obstacle"})
            if not self.Obstacle then return end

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

function Obstacle1C:Destroy()
    self._maid:Destroy()
end

return Obstacle1C