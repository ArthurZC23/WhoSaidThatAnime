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
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local TableUtils = Mod:find({"Table", "Utils"})
local PlayerUtils = Mod:find({"PlayerUtils", "PlayerUtils"})

local function setAttributes()

end
setAttributes()

local CharTrailsS = {}
CharTrailsS.__index = CharTrailsS
CharTrailsS.className = "CharTrails"
CharTrailsS.TAG_NAME = CharTrailsS.className

function CharTrailsS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharTrailsS)

    if not self:getFields() then return end
    self:createRemotes()
    self:setPlayerNetwork()
    self:handleTrailAttachToChar()
    self:handleTrailPurchase()
    self:handleTrailEquip()

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function CharTrailsS:handleTrailAttachToChar()
    local function update(state)
        local maid = self._maid:Add2(Maid.new(), "UpdateTrailAttachToChar")
        local A0 = self.charAttachments.attachs.NeckRigAttachment_UpperTorso
        local A1 = self.charAttachments.attachs.WaistRigAttachment_LowerTorso
        local trailId = state.eq
        if not trailId then return end
        local trailData = Data.Trails.Trails.idData[trailId]
        local Trail = maid:Add(GaiaShared.create("Trail", trailData.trailProps))

        Trail.Attachment0 = A0
        Trail.Attachment1 = A1
        Trail.Parent = self.char
    end
    self._maid:Add(self.playerState:getEvent(S.Stores, "Trails", "unequip"):Connect(update))
    self._maid:Add(self.playerState:getEvent(S.Stores, "Trails", "equip"):Connect(update))
    local state = self.playerState:get(S.Stores, "Trails")
    update(state)
end

local ServerStorage = game:GetService("ServerStorage")
local TryDeveloperPurchaseBE = ServerStorage.Bindables.Events:WaitForChild("TryDeveloperPurchase")
function CharTrailsS:handleTrailPurchase()
    self.network:Connect(self.PurchaseTrailRE.OnServerEvent, function(player, trailId)
        local trailState = self.playerState:get(S.Stores, "Trails")
        if trailState.st[trailId] then return end

        local trailData = Data.Trails.Trails.idData[trailId]
        local rewardData = trailData.reward
        if rewardData._type == "Money" then
            local trailPrice = rewardData.price
            local moneyType = rewardData.moneyType
            local money_1State = self.playerState:get(S.Stores, "Money_1")
            if trailPrice > money_1State.current then
                local delta = trailPrice - money_1State.current
                if delta == 1 then
                    TryDeveloperPurchaseBE:Fire(player, "1678807278")
                elseif delta <= 10 then
                    TryDeveloperPurchaseBE:Fire(player, "1678807375")
                elseif delta <= 50 then
                    TryDeveloperPurchaseBE:Fire(player, "1678807479")
                elseif delta <= 100 then
                    TryDeveloperPurchaseBE:Fire(player, "1678807547")
                elseif delta <= 250 then
                    TryDeveloperPurchaseBE:Fire(player, "1678807766")
                elseif delta <= 500 then
                    TryDeveloperPurchaseBE:Fire(player, "1678807873")
                else
                    TryDeveloperPurchaseBE:Fire(player, "1678808154")
                end

                return
            end
            do
                local action = {
                    name = "Decrement",
                    value = trailPrice,
                    ux = true,
                }
                self.playerState:set(S.Stores, moneyType, action)
            end
            do
                local action = {
                    name = "add",
                    id = trailId,
                    ux = true,
                }
                self.playerState:set(S.Stores, "Trails", action)
            end
        elseif rewardData._type == "Gamepass" then
            local gpState = self.playerState:get(S.Stores, "GamePasses")
            if gpState.st[rewardData.gpId] then
                do
                    local action = {
                        name = "add",
                        id = trailId,
                        ux = true,
                    }
                    self.playerState:set(S.Stores, "Trails", action)
                end
            else
                local PurchaseGpSE = SharedSherlock:find({"Bindable", "sync"}, {root = ReplicatedStorage, signal = "PurchaseGp"})
                if not PurchaseGpSE then return end
                PurchaseGpSE:Fire(self.playerState.player, rewardData.gpId)
            end
        end
    end)
end

function CharTrailsS:handleTrailEquip()
    self.network:Connect(self.EquipTrailRE.OnServerEvent, function(player, trailId, kwargs)
        kwargs = kwargs or {}
        local trailState = self.playerState:get(S.Stores, "Trails")
        if kwargs.unequip then
            do
                local action = {
                    name = "unequip",
                }
                self.playerState:set(S.Stores, "Trails", action)
            end
            return
        end
        if not trailState.st[trailId] then
            return
        end
        do
            local action = {
                name = "unequip",
            }
            self.playerState:set(S.Stores, "Trails", action)
        end
        do
            local action = {
                name = "equip",
                id = trailId,
            }
            self.playerState:set(S.Stores, "Trails", action)
        end
    end)
end

function CharTrailsS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.char, {
        events = {"EquipTrail", "PurchaseTrail"},
        functions = {},
    }))
end

function CharTrailsS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
    self.network:addDebounce({
        args={self.player, 0.5},
    })
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharTrailsS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.player = PlayerUtils:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            local bindersData = {
                {"CharParts", self.char},
                {"CharState", self.char},
                {"CharProps", self.char},
                {"CharAttachments", self.char},
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=nil
    })
end

function CharTrailsS:Destroy()
    self._maid:Destroy()
end

return CharTrailsS