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

local function setAttributes()

end
setAttributes()

local ObstacleEndC = {}
ObstacleEndC.__index = ObstacleEndC
ObstacleEndC.className = "ObstacleEnd"
ObstacleEndC.TAG_NAME = ObstacleEndC.className

function ObstacleEndC.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, ObstacleEndC)

    if not self:getFields() then return end
    -- self:setPrizeView()
    self:handlePrizeToucher()

    return self
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function ObstacleEndC:setPrizeView()
    WaitFor.Ref("Gui", {inst=self.RootModel})
    :andThen(function(Gui)
        Gui.MaxDistance = 256
    end)
    WaitFor.Ref("Money_1Frame", {inst=self.RootModel})
    :andThen(function(Money_1Frame)
        Money_1Frame.Amount.Text = Data.Obstacles.Obstacles.idData[self.obstacleId].reward
        Money_1Frame.ImageLabel.Image = Data.Money.Money[S.Money_1].thumbnail
    end)
end

local Players = game:GetService("Players")
local LocalDebounce = Mod:find({"Debounce", "Local"})

function ObstacleEndC:handlePrizeToucher()
    self._maid:Add(self.Toucher.Touched:Connect(LocalDebounce.playerHrpCooldown(
        function()
            local event = ComposedKey.getEvent(self.RootModel, "GetObstacleReward")
            if not event then return end
            event:FireServer(self.obstacleId)
        end,
        0.1
    )))
end

function ObstacleEndC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.obstacleId = self.RootModel:GetAttribute("obstacleId")
            if not self.obstacleId then return end

            self.Toucher = ComposedKey.getFirstDescendant(self.RootModel, {"Skeleton", "Toucher"})
            if not self.Toucher then return end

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

function ObstacleEndC:Destroy()
    self._maid:Destroy()
end

return ObstacleEndC