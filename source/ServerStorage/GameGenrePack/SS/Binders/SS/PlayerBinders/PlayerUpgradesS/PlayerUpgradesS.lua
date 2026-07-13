local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Cronos = Mod:find({"Cronos", "Cronos"})
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local TableUtils = Mod:find({"Table", "Utils"})
local Promise = Mod:find({"Promise", "Promise"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local function setAttributes()

end
setAttributes()

local PlayerUpgradesS = {}
PlayerUpgradesS.__index = PlayerUpgradesS
PlayerUpgradesS.className = "PlayerUpgrades"
PlayerUpgradesS.TAG_NAME = PlayerUpgradesS.className

function PlayerUpgradesS.new(player)
    local self = {
        player = player,
        _maid = Maid.new(),
    }
    setmetatable(self, PlayerUpgradesS)

    if not self:getFields() then return end
    self:setPlayerNetwork()
    self:createRemotes()
    self:handleBuySpeed()

    return self
end

local StringsUtils = Mod:find({"Strings", "Utils"})
local UpgradesUtils = Mod:find({"Upgrades", "Shared", "Utils"})
function PlayerUpgradesS:handleBuySpeed()
    self.network:Connect(self.BuyUpgradeRE.OnServerEvent, function(player, id)
        local playerUpgrades = self.playerState:get(S.Stores, "Upgrades")
        local upgradeName = "Speed"
        local current = playerUpgrades.ups[upgradeName]
        local newValue = current + tonumber(id)
        local price = UpgradesUtils.getPrice(upgradeName, current)
        local curMoney = self.playerState:get(S.Stores, "Money_1").current
        if curMoney < price then
            NotificationStreamRE:FireClient(player, {
                Text = ("Not enough money!"),
            })
            return
        end

        do
            local action = {
                name = "Decrement",
                value = price,
                ux = true,
            }
            self.playerState:set(S.Stores, "Money_1", action)
        end
        do
            local action = {
                name = ("set%s"):format(upgradeName),
                value = newValue,
            }
            self.playerState:set(S.Stores, "Upgrades", action)
        end
    end)

    self.network:Connect(self.BuySpeedRobuxRE.OnServerEvent, function(player, upgradeName)
        
        local playerUpgrades = self.playerState:get(S.Stores, "Upgrades")
        local current = playerUpgrades.ups[upgradeName]
        local idx = UpgradesUtils.getUpgradeIdx(upgradeName, current)
        local upgradeData = Data.Upgrades.Upgrades.upgrades[upgradeName]
        local newValue = upgradeData.baseValue + (idx + 1) * upgradeData.increase

        local price = UpgradesUtils.getPrice(upgradeName, current)
        local curMoney = self.playerState:get(S.Stores, "Money_1").current
        if curMoney < price then
            NotificationStreamRE:FireClient(player, {
                Text = ("Not enough money!"),
            })
            return
        end

        do
            local action = {
                name = "Decrement",
                value = price,
                ux = true,
            }
            self.playerState:set(S.Stores, "Money_1", action)
        end
        do
            local action = {
                name = ("set%s"):format(upgradeName),
                value = newValue,
            }
            self.playerState:set(S.Stores, "Upgrades", action)
        end
    end)
end

function PlayerUpgradesS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {"BuySpeedRobux", "BuyUpgrade"},
        functions = {},
    }))
end

function PlayerUpgradesS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

function PlayerUpgradesS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=nil
    })
end

function PlayerUpgradesS:Destroy()
    self._maid:Destroy()
end

return PlayerUpgradesS