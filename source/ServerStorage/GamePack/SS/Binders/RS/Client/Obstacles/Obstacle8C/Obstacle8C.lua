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

local Obstacle8C = {}
Obstacle8C.__index = Obstacle8C
Obstacle8C.className = "Obstacle8"
Obstacle8C.TAG_NAME = Obstacle8C.className

function Obstacle8C.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, Obstacle8C)

    if not self:getFields() then return end
    self:handleSand()

    return self
end

local Promise = Mod:find({"Promise", "Promise"})
local TweenService = game:GetService("TweenService")
local TweenUtils = Mod:find({"Tween", "Utils"})
local TweenGroup = Mod:find({"Tween", "TweenGroup"})

function Obstacle8C:riseSand()
    local tweenInfo = TweenInfo.new(self.RootModel:GetAttribute("SandRiseDuration"), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local tweens = {}
    for _, Sand in ipairs(self.Sands.Model:GetChildren()) do
        table.insert(tweens, TweenUtils.DilateSurfaceTween(Sand, tweenInfo, "top", self.RootModel:GetAttribute("RiseSandSize")))
    end
    for _, Wall in ipairs(self.Walls.Model:GetChildren()) do
        table.insert(tweens, TweenUtils.DilateSurfaceTween(Wall, tweenInfo, "top", self.RootModel:GetAttribute("RiseSandSize")))
    end

    local tweenGroup = TweenGroup.new(tweens)
    tweenGroup:Play()
    local ok, err = tweenGroup:AllCompletedOnce()
    :timeout(60)
    :andThen(function()
        for _, Sand in ipairs(self.Sands.Model:GetChildren()) do
            CollectionService:AddTag(Sand, "KillBlock")
        end
    end)
    :await()
    if not ok then warn(tostring(err)) end
end

function Obstacle8C:fallSand()
    local tweenInfo = TweenInfo.new(self.RootModel:GetAttribute("SandFallDuration"), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local tweens = {}
    for _, Sand in ipairs(self.Sands.Model:GetChildren()) do
        table.insert(tweens, TweenUtils.DilateSurfaceTween(Sand, tweenInfo, "top", self.RootModel:GetAttribute("FallSandSize")))
    end
    for _, Wall in ipairs(self.Walls.Model:GetChildren()) do
        table.insert(tweens, TweenUtils.DilateSurfaceTween(Wall, tweenInfo, "top", self.RootModel:GetAttribute("FallSandSize")))
    end

    local tweenGroup = TweenGroup.new(tweens)
    tweenGroup:Play()
    local ok, err = tweenGroup:AllCompletedOnce()
    :timeout(60)
    :andThen(function()
        for _, Sand in ipairs(self.Sands.Model:GetChildren()) do
            CollectionService:RemoveTag(Sand, "KillBlock")
        end
    end)
    :await()
    if not ok then warn(tostring(err)) end
end

function Obstacle8C:handleSand()
    self._maid:Add(Promise.try(function()
        while true do
            task.wait(self.RootModel:GetAttribute("CooldownBeforeRise"))
            self:riseSand()
            task.wait(self.RootModel:GetAttribute("CooldownBeforeFall"))
            self:fallSand()
        end
    end))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function Obstacle8C:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.Sands = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="Sands"})
            if not self.Sands then return end

            self.Walls = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="Walls"})
            if not self.Walls then return end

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

function Obstacle8C:Destroy()
    self._maid:Destroy()
end

return Obstacle8C