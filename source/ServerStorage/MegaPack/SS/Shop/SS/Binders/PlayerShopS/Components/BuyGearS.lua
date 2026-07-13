local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local Sampler = Mod:find({"Math", "Sampler"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local TableUtils = Mod:find({"Table", "Utils"})
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events","NotificationStream"})

local BuyGearS = {}
BuyGearS.__index = BuyGearS
BuyGearS.className = "BuyGear"

function BuyGearS.new(playerShop)
    local self = {
        _maid = Maid.new(),
        playerShop = playerShop,
        player = playerShop.player,
        samplers = {
            rarity = Sampler.new(),
        },
    }
    setmetatable(self, BuyGearS)

    if not self:getFields() then return end
    self:setPlayerNetwork()
    self:createRemotes()
    self:handleRequest()

    return self
end

local CollectionService = game:GetService("CollectionService")
function BuyGearS:handleRequest()
    self.network:Connect(self.RequestBuyGearWithMoneyRE.OnServerEvent, function(player, shopId, assetId)
        local shopData = Data.Shop.GearShop.idData[shopId]
        local gearState = self.playerState:get(S.Session, "Gear")
        local assetData = shopData.assetDataScope.idData[assetId]
        if assetData.buyMultiple then
            local max = Data.Tools.BasicTools.BasicTools.maxQty[assetData.name]
            local tagged = #CollectionService:GetTagged((("Trap_%s"):format(assetData.name, self.player.UserId)))
            local backpack = gearState.st[assetId] or 0
            if tagged + backpack >= max
            then
                NotificationStreamRE:FireClient(self.player, {
                    Text = ("Max number reached!"),
                })
                return
            end
        else
            if gearState.st[assetId] and gearState.st[assetId] > 0 then
                NotificationStreamRE:FireClient(self.player, {
                    Text = ("Already have it!"),
                })
                return
            end
        end

        local moneyType = "Money_1"
        local currentMoney = self.playerState:get(S.Stores, moneyType).current
        local price = shopData.assets[assetId].price
        if currentMoney < price then
            NotificationStreamRE:FireClient(self.player, {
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
            self.playerState:set(S.Stores, moneyType, action)
        end

        do
            local action = {
                name = "add",
                assetId = assetId,
            }
            self.playerState:set(S.Session, "Gear", action)
        end
    end)
end

function BuyGearS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
    self.network:addDebounce({
        args={self.player, 0.1},
    })
end

function BuyGearS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.playerShop.player, {
        events = {"RequestBuyGearWithMoney"},
        functions = {},
    }))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})
function BuyGearS:getFields()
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


function BuyGearS:Destroy()
    self._maid:Destroy()
end

return BuyGearS