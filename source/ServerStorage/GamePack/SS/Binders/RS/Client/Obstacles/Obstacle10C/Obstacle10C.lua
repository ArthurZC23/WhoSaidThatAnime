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

local Obstacle10C = {}
Obstacle10C.__index = Obstacle10C
Obstacle10C.className = "Obstacle10"
Obstacle10C.TAG_NAME = Obstacle10C.className

function Obstacle10C.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, Obstacle10C)

    if not self:getFields() then return end
    self:startObstacle()

    return self
end

local Promise = Mod:find({"Promise", "Promise"})
local TweenService = game:GetService("TweenService")
local TweenGroup = Mod:find({"Tween", "TweenGroup"})

function Obstacle10C:fadeIn()
    local tweenInfo = TweenInfo.new(self.RootModel:GetAttribute("FadeInDuration"), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local tweens = {}
    local goal = {
        Transparency = 0,
    }
    for _, Floor in ipairs(self.Floors.Model:GetChildren()) do
        table.insert(tweens, TweenService:Create(Floor, tweenInfo, goal))
    end
    local tweenGroup = TweenGroup.new(tweens)
    tweenGroup:Play()
    local ok, err = tweenGroup:AllCompletedOnce()
    :timeout(60)
    :andThen(function()
        for _, Floor in ipairs(self.Floors.Model:GetChildren()) do
            Floor.CanCollide = true
        end
    end)
    :await()
    if not ok then warn(tostring(err)) end
end

function Obstacle10C:fadeOut()
    local tweenInfo = TweenInfo.new(self.RootModel:GetAttribute("FadeOutDuration"), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local tweens = {}
    local goal = {
        Transparency = 1,
    }
    for _, Floor in ipairs(self.Floors.Model:GetChildren()) do
        table.insert(tweens, TweenService:Create(Floor, tweenInfo, goal))
    end
    local tweenGroup = TweenGroup.new(tweens)
    tweenGroup:Play()
    local ok, err = tweenGroup:AllCompletedOnce()
    :timeout(60)
    :andThen(function()
        for _, Floor in ipairs(self.Floors.Model:GetChildren()) do
            Floor.CanCollide = false
        end
    end)
    :await()
    if not ok then warn(tostring(err)) end
end

function Obstacle10C:startObstacle()
    self._maid:Add(Promise.try(function()
        while true do
            task.wait(self.RootModel:GetAttribute("CooldownBeforeFadeOut"))
            self:fadeOut()
            task.wait(self.RootModel:GetAttribute("CooldownBeforeFadeIn"))
            self:fadeIn()
        end
    end))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function Obstacle10C:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.Floors = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="Floors"})
            if not self.Floors then return end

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

function Obstacle10C:Destroy()
    self._maid:Destroy()
end

return Obstacle10C