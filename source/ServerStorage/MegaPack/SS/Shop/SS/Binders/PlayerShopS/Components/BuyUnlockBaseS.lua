local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local Sampler = Mod:find({"Math", "Sampler"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local TableUtils = Mod:find({"Table", "Utils"})
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local BigTable = Mod:find({"BigTable", "BigTable"})

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
local TryDeveloperPurchaseBE = ServerStorage.Bindables.Events:WaitForChild("TryDeveloperPurchase")

local BuyUnlockBaseS = {}
BuyUnlockBaseS.__index = BuyUnlockBaseS
BuyUnlockBaseS.className = "BuyUnlockBase"

function BuyUnlockBaseS.new(playerShop)
    local self = {
        _maid = Maid.new(),
        playerShop = playerShop,
        player = playerShop.player,
        samplers = {
            rarity = Sampler.new(),
        },
    }
    setmetatable(self, BuyUnlockBaseS)

    if not self:getFields() then return end
    self:setPlayerNetwork()
    self:createRemotes()
    self:handleRequest()

    return self
end

local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
function BuyUnlockBaseS:handleRequest()
    self.network:Connect(self.RequestBuyRobuxUnlockBaseRE.OnServerEvent, function(player, targetPlayer)
        local targetPlayerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = targetPlayer})
        if not targetPlayerState then return end
        local targets = {
            targetPlayerState,
        }
        self._maid:Add(BigTable.set(("DevProductTargets_%s"):format(self.player.UserId), "unlockBase", targets))
        local productId = Data.DataStoreShared.DeveloperProducts.nameData["UnlockBase_1"].productId
        TryDeveloperPurchaseBE:Fire(player, productId)
    end)
end

function BuyUnlockBaseS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
    self.network:addDebounce({
        args={self.player, 0.1},
    })
end

function BuyUnlockBaseS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.playerShop.player, {
        events = {"RequestBuyRobuxUnlockBase"},
        functions = {},
    }))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})
function BuyUnlockBaseS:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.playerShop.player.Parent
        end,
        cooldown=nil
    })
    return ok
end


function BuyUnlockBaseS:Destroy()
    self._maid:Destroy()
end

return BuyUnlockBaseS