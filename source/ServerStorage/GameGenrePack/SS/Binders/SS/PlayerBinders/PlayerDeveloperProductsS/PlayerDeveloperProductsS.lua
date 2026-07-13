local Players = game:GetService("Players")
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
local GaiaShared = Mod:find({"Gaia", "Shared"})

local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local function setAttributes()

end
setAttributes()

local PlayerDeveloperProductsS = {}
PlayerDeveloperProductsS.__index = PlayerDeveloperProductsS
PlayerDeveloperProductsS.className = "PlayerDeveloperProducts"
PlayerDeveloperProductsS.TAG_NAME = PlayerDeveloperProductsS.className

function PlayerDeveloperProductsS.new(player)
    local self = {
        player = player,
        _maid = Maid.new(),
    }
    setmetatable(self, PlayerDeveloperProductsS)

    if not self:getFields() then return end
    self:setPlayerNetwork()
    self:createRemotes()
    self:handleTargetDeveloperPurchase()

    return self
end

local ServerStorage = game:GetService("ServerStorage")
local TryDeveloperPurchaseBE = ServerStorage.Bindables.Events:WaitForChild("TryDeveloperPurchase")
local BigTable = Mod:find({"BigTable", "BigTable"})
function PlayerDeveloperProductsS:handleTargetDeveloperPurchase()
    self.network:Connect(self.TryTargetDeveloperPurchaseRE.OnServerEvent, function(_, productId, kwargs)
        local targetType = kwargs.targetType
        local targets = {}
        if targetType == "playerState" then
            for _, playerId in ipairs(kwargs.playerIds) do
                local target = Players:GetPlayerByUserId(playerId)
                if not target then return end
                local targetPlayerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = target})
                if not targetPlayerState then return end
                table.insert(targets, targetPlayerState)
            end
        end

        self._maid:Add(BigTable.set(("DevProductTargets_%s"):format(self.player.UserId), kwargs.targetName, targets))
        TryDeveloperPurchaseBE:Fire(self.player, productId)
    end)
end

function PlayerDeveloperProductsS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {"TryTargetDeveloperPurchase"},
        functions = {},
    }))
end

function PlayerDeveloperProductsS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PlayerDeveloperProductsS:getFields()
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

function PlayerDeveloperProductsS:Destroy()
    self._maid:Destroy()
end

return PlayerDeveloperProductsS