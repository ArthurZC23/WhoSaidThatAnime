local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Cronos = Mod:find({"Cronos", "Cronos"})
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})

local function setAttributes()

end
setAttributes()

local Obstacle2C = {}
Obstacle2C.__index = Obstacle2C
Obstacle2C.className = "Obstacle2"
Obstacle2C.TAG_NAME = Obstacle2C.className

function Obstacle2C.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, Obstacle2C)

    if not self:getFields() then return end
    self:handleSpikes()


    return self
end

local Promise = Mod:find({"Promise", "Promise"})
local Functional = Mod:find({"Functional"})
local TweenFactory = Mod:find({"Tween", "TweenFactory"})
local TweenGroup = Mod:find({"Tween", "TweenGroup"})

function Obstacle2C:spikeIn(spikes)
    local maid = self._maid:Add2(Maid.new(), "SpikeIn")
    local tweenInfo = TweenInfo.new(
        self.RootModel:GetAttribute("SpikeInDuration"),
        Enum.EasingStyle.Linear,
        Enum.EasingDirection.Out,
        0,
        false,
        0
    )
    local tweens = TweenFactory.createArrayTweens(
        spikes,
        tweenInfo,
        function(spike)
            return {
                CFrame = spike.CFrame + 15 * spike.CFrame.UpVector,
            }
        end,
        function(v)
            return true
        end
    )
    local tweenGroup = TweenGroup.new(tweens)
    tweenGroup:Play()
    local ok, err = tweenGroup:AllCompletedOnce()
        :timeout(60 + self.RootModel:GetAttribute("SpikeInDuration"))
        :finally(function()
            maid:Add2(function()
                for _, killBlock in ipairs(self.killBlocks) do
                    CollectionService:RemoveTag(killBlock, "KillBlock")
                end
            end)
            for _, killBlock in ipairs(self.killBlocks) do
                CollectionService:AddTag(killBlock, "KillBlock")
            end
        end)
        :await()
    if not ok then warn(tostring(err)) end
end

function Obstacle2C:spikeOut(spikes)
    self._maid:Remove("SpikeIn")
    local tweenInfo = TweenInfo.new(
        self.RootModel:GetAttribute("SpikeOutDuration"),
        Enum.EasingStyle.Linear,
        Enum.EasingDirection.Out,
        0,
        false,
        0
    )
    local tweens = TweenFactory.createArrayTweens(
        spikes,
        tweenInfo,
        function(spike)
            return {
                CFrame = spike.CFrame - 15 * spike.CFrame.UpVector,
            }
        end,
        function(v)
            return true
        end
    )
    local tweenGroup = TweenGroup.new(tweens)
    tweenGroup:Play()
    local ok, err = tweenGroup:AllCompletedOnce()
        :timeout(60 + self.RootModel:GetAttribute("SpikeOutDuration"))
        :await()
    if not ok then warn(tostring(err)) end
end

function Obstacle2C:handleSpikes()
    local spikesTbl = {}
    self.killBlocks = {}
    for _, SpikesRootModel in ipairs(self.Spikes:GetChildren()) do
        if not SpikesRootModel:IsA("Model") then continue end
        table.insert(spikesTbl, SpikesRootModel.Spikes)
        table.insert(self.killBlocks, SpikesRootModel.Kill)
    end
    local spikes = Functional.map(spikesTbl,
        function(v)
            v.CanCollide = false
            v.CanTouch = false
            v.CanQuery = false
            return v
        end
    )

    self.killBlocks = Functional.map(self.killBlocks,
        function(v)
            v.CanTouch = true
            v.CanCollide = false
            v.Transparency = 1
            return v
        end
    )
    self._maid:Add(Promise.try(function()
        while true do
            task.wait(self.RootModel:GetAttribute("CooldownBeforeSpikeIn"))
            self:spikeIn(spikes)
            task.wait(self.RootModel:GetAttribute("CooldownBeforeSpikeOut"))
            self:spikeOut(spikes)
        end
    end))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function Obstacle2C:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.Spikes = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="Spikes"})
            if not self.Spikes then return end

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

function Obstacle2C:Destroy()
    self._maid:Destroy()
end

return Obstacle2C