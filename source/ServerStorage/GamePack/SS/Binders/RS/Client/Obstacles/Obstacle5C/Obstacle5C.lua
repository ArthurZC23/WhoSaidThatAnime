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

local Obstacle5C = {}
Obstacle5C.__index = Obstacle5C
Obstacle5C.className = "Obstacle5"
Obstacle5C.TAG_NAME = Obstacle5C.className

function Obstacle5C.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, Obstacle5C)

    if not self:getFields() then return end
    self:handleCaveTraps()

    return self
end

local Promise = Mod:find({"Promise", "Promise"})
local TweenUtils = Mod:find({"Tween", "Utils"})
local TweenGroup = Mod:find({"Tween", "TweenGroup"})

function Obstacle5C:expand()
    local tweenInfo = TweenInfo.new(self.RootModel:GetAttribute("ExpandDuration"), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local tweens = {}
    for _, Trap in ipairs(self.Traps.Model:GetChildren()) do
        table.insert(tweens, TweenUtils.DilateSurfaceTween(Trap, tweenInfo, "bottom", self.RootModel:GetAttribute("ExpandSize")))
    end

    local tweenGroup = TweenGroup.new(tweens)
    tweenGroup:Play()
    local ok, err = tweenGroup:AllCompletedOnce()
    :timeout(60)
    :andThen(function()
        for _, Sand in ipairs(self.Traps.Model:GetChildren()) do
            CollectionService:AddTag(Sand, "KillBlock")
        end
    end)
    :await()
    if not ok then warn(tostring(err)) end
end

function Obstacle5C:contract()
    local tweenInfo = TweenInfo.new(self.RootModel:GetAttribute("ContractDuration"), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local tweens = {}
    for _, Trap in ipairs(self.Traps.Model:GetChildren()) do
        table.insert(tweens, TweenUtils.DilateSurfaceTween(Trap, tweenInfo, "bottom", self.RootModel:GetAttribute("ContractSize")))
    end

    local tweenGroup = TweenGroup.new(tweens)
    tweenGroup:Play()
    local ok, err = tweenGroup:AllCompletedOnce()
    :timeout(60)
    :andThen(function()
        for _, Trap in ipairs(self.Traps.Model:GetChildren()) do
            CollectionService:RemoveTag(Trap, "KillBlock")
        end
    end)
    :await()
    if not ok then warn(tostring(err)) end
end

function Obstacle5C:handleCaveTraps()
    self._maid:Add(Promise.try(function()
        while true do
            task.wait(self.RootModel:GetAttribute("CooldownBeforeExpand"))
            self:expand()
            task.wait(self.RootModel:GetAttribute("CooldownBeforeContract"))
            self:contract()
        end
    end))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function Obstacle5C:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.Traps = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="Traps"})
            if not self.Traps then return end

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

function Obstacle5C:Destroy()
    self._maid:Destroy()
end

return Obstacle5C