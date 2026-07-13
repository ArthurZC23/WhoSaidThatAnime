local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local BigBen = Mod:find({"Cronos", "BigBen"})
local Cronos = Mod:find({"Cronos", "Cronos"})
local TimeFormatter = Mod:find({"Formatters", "TimeFormatter"})

local function setAttributes()

end
setAttributes()

local CollectableSpawnMapC = {}
CollectableSpawnMapC.__index = CollectableSpawnMapC
CollectableSpawnMapC.className = "CollectableSpawnMap"
CollectableSpawnMapC.TAG_NAME = CollectableSpawnMapC.className

function CollectableSpawnMapC.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableSpawnMapC)

    if not self:getFields() then return end
    self:setGui()
    self:viewTimer()

    return self
end

function CollectableSpawnMapC:setGui()
    self.CollectableTimerGui = ReplicatedStorage.Assets.Guis.CollectableTimer:Clone()
    self.CollectableTimerGui.Parent = self.AttachmentTimer
    self.Timer = self.CollectableTimerGui.Timer
end

function CollectableSpawnMapC:viewTimer()
  self._maid:Add(BigBen.every(1, "Heartbeat", "time_", true):Connect(function()
      local timeLeft = math.max(self.t1 - Cronos:getTime(), 0)
      self.Timer.Text = ("%s"):format(TimeFormatter.formatSecondsToMMSS(timeLeft))
  end))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableSpawnMapC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.t1 = self.RootModel:GetAttribute("t1")
            if not self.t1 then return end

            self.AttachmentTimer = ComposedKey.getFirstDescendant(self.RootModel, {"HumanoidRootPart", "AttachmentTimer"})
            if not self.AttachmentTimer then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableSpawnMapC:Destroy()
    self._maid:Destroy()
end

return CollectableSpawnMapC