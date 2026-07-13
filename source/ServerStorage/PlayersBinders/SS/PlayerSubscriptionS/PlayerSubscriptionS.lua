local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local RootF = script.Parent
local SubHandlers = require(RootF.SubHandlers)

local PlayerSubscriptionS = {}
PlayerSubscriptionS.__index = PlayerSubscriptionS
PlayerSubscriptionS.className = "PlayerSubscription"
PlayerSubscriptionS.TAG_NAME = PlayerSubscriptionS.className

function PlayerSubscriptionS.new(player)
    local self = {
        _maid = Maid.new(),
        player = player,
    }
    setmetatable(self, PlayerSubscriptionS)
    if not self:getFields() then return end

    self:handleSub()
    self:checkAllSubStatus()
    return self
end

function PlayerSubscriptionS:handleSub()
    local function remove(subId)
        local subName = Data.Subscriptions.Subscriptions.idData[subId]["name"]
        if SubHandlers[subName] then
            SubHandlers[subName].stop(self)
        end
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Sub", "remove"):Connect(function(state, action)
        remove(action.id)
    end))

    local function add(subId)
        local subName = Data.Subscriptions.Subscriptions.idData[subId]["name"]
        if SubHandlers[subName] then
            SubHandlers[subName].start(self)
        end
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Sub", "add"):Connect(function(state, action)
        add(action.id)
    end))
end

local Promise = Mod:find({"Promise", "Promise"})
local ServerTypesData = Data.Game.ServerTypes
function PlayerSubscriptionS:checkSubStatus(subId)
    local function getStatus()
        return function ()
            return Promise.new(function(resolve, reject)
                local ok, response = pcall(function()
                    return MarketplaceService:GetUserSubscriptionStatusAsync(self.player, subId)
                end)
                if ok then
                    resolve(response)
                else
                    local err = response
                    reject(err)
                end
            end)
        end
    end
    Promise.retryWithDelay(getStatus(), 3, 10)
    :andThen(function(response)
        if response.IsSubscribed then
            do
                local action = {
                    name = "add",
                    id = subId,
                }
                self.playerState:set(S.Stores, "Sub", action)
            end
        else
            do
                local action = {
                    name = "remove",
                    id = subId,
                }
                self.playerState:set(S.Stores, "Sub", action)
            end
        end
    end)
    :catchAndPrint()
end


function PlayerSubscriptionS:checkAllSubStatus()
    local envs = {
        [ServerTypesData.sTypes.StudioNotPublished] = true,
    }
    if envs[ServerTypesData.ServerType] then return end

    for subId in pairs(Data.Subscriptions.Subscriptions.idData) do
        self:checkSubStatus(subId)
    end
end

function PlayerSubscriptionS:getFields()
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

function PlayerSubscriptionS:Destroy()
    self._maid:Destroy()
end

GaiaServer.createRemotes(ReplicatedStorage, {
    events = {"PurchaseSub"}
})

GaiaShared.createBindables(ReplicatedStorage, {
    events = {"PurchaseSub"},
})


local function handleSubPurchase()
    local PurchaseSubSE = SharedSherlock:find({"Bindable", "async"}, {root=ReplicatedStorage, signal="PurchaseSub"})
    PurchaseSubSE:Connect(function(player, subId)
        MarketplaceService:PromptSubscriptionPurchase(player, subId)
    end)

    local PurchaseSubRE = ComposedKey.getEvent(ReplicatedStorage, "PurchaseSub")
    PurchaseSubRE.OnServerEvent:Connect(function(player, subId)
        MarketplaceService:PromptSubscriptionPurchase(player, subId)
    end)
end
handleSubPurchase()

local function handleSubChange()
    local function handle(player, subId)
        local playerSubObj = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerSubscription", inst = player})
        if not playerSubObj then return end
        playerSubObj:checkSubStatus(subId)
    end
    Players.UserSubscriptionStatusChanged:Connect(handle)
end
handleSubChange()

return PlayerSubscriptionS