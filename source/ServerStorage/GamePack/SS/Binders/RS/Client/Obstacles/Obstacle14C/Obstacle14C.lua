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

local Obstacle14C = {}
Obstacle14C.__index = Obstacle14C
Obstacle14C.className = "Obstacle14"
Obstacle14C.TAG_NAME = Obstacle14C.className

function Obstacle14C.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, Obstacle14C)

    if not self:getFields() then return end
    self:startObstacle()

    return self
end

local Promise = Mod:find({"Promise", "Promise"})
local TweenUtils = Mod:find({"Tween", "Utils"})
local TweenGroup = Mod:find({"Tween", "TweenGroup"})

function Obstacle14C:fadeIn()
    local tweenInfo = TweenInfo.new(self.RootModel:GetAttribute("FadeInDuration"), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local tweens = {}
    for _, Trap in ipairs(self.Traps.Model:GetChildren()) do
        table.insert(tweens, TweenUtils.DilateSurfaceTween(Trap, tweenInfo, "top", self.RootModel:GetAttribute("FadeInSize")))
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

function Obstacle14C:fadeOut()
    local tweenInfo = TweenInfo.new(self.RootModel:GetAttribute("FadeOutDuration"), Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
    local tweens = {}
    for _, Trap in ipairs(self.Traps.Model:GetChildren()) do
        table.insert(tweens, TweenUtils.DilateSurfaceTween(Trap, tweenInfo, "top", self.RootModel:GetAttribute("FadeOutSize")))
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

local TweenService = game:GetService("TweenService")
local LocalDebounce = Mod:find({"Debounce", "Local"})
function Obstacle14C:setFloor(Floor, floorIdx)
    local maid = self._maid:Add2(Maid.new(), ("Floor%s"):format(floorIdx))
    maid:Add2(Floor.Touched:Connect(LocalDebounce.playerExecution(
        function()
            local NewFloor = Floor:Clone()
            local FloorParent = Floor.Parent
            local tweenInfo = TweenInfo.new(self.RootModel:GetAttribute("FadeOutDuration"), Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0)
            local goal = {
                CFrame = Floor.CFrame - 64 * Vector3.yAxis,
                Transparency = 1,
            }
            local tween = maid:Add(TweenService:Create(Floor, tweenInfo, goal))
            maid:Add(tween.Completed:Connect(function()
                Floor:Destroy()
                maid:Add(Promise.delay(self.RootModel:GetAttribute("CooldownBeforeFadeIn"))
                :andThen(function()
                    NewFloor.Parent = FloorParent
                    self:setFloor(NewFloor, floorIdx)
                end))
            end))
            task.wait(self.RootModel:GetAttribute("CooldownBeforeFadeOut"))
            tween:Play()
        end),
        0.2
    ))
end


function Obstacle14C:startObstacle()
    for i, Floor in ipairs(self.Floors.Model:GetChildren()) do
        self:setFloor(Floor, i)
    end
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function Obstacle14C:getFields()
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

function Obstacle14C:Destroy()
    self._maid:Destroy()
end

return Obstacle14C