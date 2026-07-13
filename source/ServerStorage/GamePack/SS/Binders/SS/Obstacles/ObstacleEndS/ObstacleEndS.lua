local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})

local function setAttributes()

end
setAttributes()

local ObstacleEndS = {}
ObstacleEndS.__index = ObstacleEndS
ObstacleEndS.className = "ObstacleEnd"
ObstacleEndS.TAG_NAME = ObstacleEndS.className

function ObstacleEndS.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, ObstacleEndS)

    if not self:getFields() then return end
    self:createRemotes()
    self:handleObstacleReward()

    return self
end

function ObstacleEndS:handleRebirth(playerState, baseValueMoney_1, baseValueMoney_2)
    local rebirthState = playerState:get(S.Stores, "Rebirth")
    local rebirth = rebirthState.cur
    if rebirth <= 0 then return end
    local rebirthData = Data.Rebirth.Rebirth.idData[tostring(rebirth)]
    if not rebirthData then return end
    baseValueMoney_1 *= rebirthData.rewards.money_1Multiplier
    baseValueMoney_2 *= rebirthData.rewards.money_2Multiplier
    return {baseValueMoney_1, baseValueMoney_2}
end

local Debounce = Mod:find({"Debounce", "Debounce"})
local Giver = Mod:find({"Hamilton", "Giver", "Giver"})
function ObstacleEndS:handleObstacleReward()
    self.GetObstacleRewardRE.OnServerEvent:Connect(Debounce.remotesCooldownPerPlayer(
        function(player)
            local char = player.Character
            if not (char and char.Parent) then return end

            local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag="PlayerState", inst = player})
            if not playerState then return end

            if (self.Toucher:GetPivot().Position - char:GetPivot().Position).Magnitude > 128 then return end

            local World = SharedSherlock:find({"EzRef", "Get"}, {inst=workspace, refName=("World%s"):format(self.worldId)})
            local MapTeleportTargets = SharedSherlock:find({"EzRef", "Get"}, {inst=World, refName=("MapTeleportTargets")})
            local CharTeleportSE = SharedSherlock:find({"Bindable", "async"}, {root = char, signal = "CharTeleport"})
            CharTeleportSE:Fire({
                Targets = MapTeleportTargets.Model:GetChildren()
            })

            local baseValueMoney_1 = playerState:get(S.Stores, "Upgrades").ups.MapRewardMoney_1
            local baseValueMoney_2 = Data.Worlds.Worlds.idData[self.worldId].reward.Money_2

            local res = self:handleRebirth(playerState, baseValueMoney_1, baseValueMoney_2)
            if res then
                baseValueMoney_1 = res[1]
                baseValueMoney_2 = res[2]
            end

            local money_1 = Giver.give(playerState, S.Money_1, baseValueMoney_1, S.MapReward, {
                ux = true
            }).value

            local money_2 = Giver.give(playerState, S.Money_2, baseValueMoney_2, S.MapReward, {
                ux = false
            }).value

            local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
            NotificationStreamRE:FireClient(player,
                {
                    Text = ("You earned %s %s"):format(money_1, Data.Money.Money[S.Money_1].prettyName),
                    TextColor3 = Color3.fromRGB(0, 200, 0),
                },
                {
                    Root = "Center",
                    lifetime = 6,
                }
            )
            task.wait(10) -- Avoid touch on client before teleport
        end,
        0.5
    ))
end

function ObstacleEndS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.RootModel, {
        events = {"GetObstacleReward"},
        functions = {},
    }))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function ObstacleEndS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.worldId = self.RootModel:GetAttribute("worldId")
            if not self.worldId then return end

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

function ObstacleEndS:Destroy()
    self._maid:Destroy()
end

return ObstacleEndS