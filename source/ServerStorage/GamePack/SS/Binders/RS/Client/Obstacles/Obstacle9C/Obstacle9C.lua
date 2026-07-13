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

local Obstacle9C = {}
Obstacle9C.__index = Obstacle9C
Obstacle9C.className = "Obstacle9"
Obstacle9C.TAG_NAME = Obstacle9C.className

function Obstacle9C.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, Obstacle9C)

    if not self:getFields() then return end
    self:startObstacle()

    return self
end

local Promise = Mod:find({"Promise", "Promise"})
local TweenService = game:GetService("TweenService")
local TweenUtils = Mod:find({"Tween", "Utils"})
local TweenGroup = Mod:find({"Tween", "TweenGroup"})

function Obstacle9C:fadeIn()
    local tweenInfo = TweenInfo.new(self.RootModel:GetAttribute("FadeInDuration"), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local tweens = {}
    local goal = {
        Transparency = 0,
    }
    for _, KillBlock in ipairs(self.KillBlocks.Model:GetChildren()) do
        table.insert(tweens, TweenService:Create(KillBlock, tweenInfo, goal))
    end
    local tweenGroup = TweenGroup.new(tweens)
    tweenGroup:Play()
    local ok, err = tweenGroup:AllCompletedOnce()
    :timeout(60)
    :andThen(function()
        for _, KillBlock in ipairs(self.KillBlocks.Model:GetChildren()) do
            CollectionService:AddTag(KillBlock, "KillBlock")
            KillBlock.Material = Enum.Material.Neon
        end
    end)
    :await()
    if not ok then warn(tostring(err)) end
end

function Obstacle9C:fadeOut()
    local tweenInfo = TweenInfo.new(self.RootModel:GetAttribute("FadeOutDuration"), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local tweens = {}
    local goal = {
        Transparency = 1,
    }
    for _, KillBlock in ipairs(self.KillBlocks.Model:GetChildren()) do
        KillBlock.Material = Enum.Material.SmoothPlastic
        table.insert(tweens, TweenService:Create(KillBlock, tweenInfo, goal))
    end
    local tweenGroup = TweenGroup.new(tweens)
    tweenGroup:Play()
    local ok, err = tweenGroup:AllCompletedOnce()
    :timeout(60)
    :andThen(function()
        for _, KillBlock in ipairs(self.KillBlocks.Model:GetChildren()) do
            CollectionService:RemoveTag(KillBlock, "KillBlock")
        end
    end)
    :await()
    if not ok then warn(tostring(err)) end
end

function Obstacle9C:startObstacle()
    self._maid:Add(Promise.try(function()
        while true do
            task.wait(self.RootModel:GetAttribute("CooldownBeforeFadeIn"))
            self:fadeIn()
            task.wait(self.RootModel:GetAttribute("CooldownBeforeFadeOut"))
            self:fadeOut()
        end
    end))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function Obstacle9C:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.KillBlocks = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="KillBlocks"})
            if not self.KillBlocks then return end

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

function Obstacle9C:Destroy()
    self._maid:Destroy()
end

return Obstacle9C