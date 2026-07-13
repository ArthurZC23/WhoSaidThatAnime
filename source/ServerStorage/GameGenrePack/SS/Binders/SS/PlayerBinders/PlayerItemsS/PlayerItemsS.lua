local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local function setAttributes()

end
setAttributes()

local PlayerItemsS = {}
PlayerItemsS.__index = PlayerItemsS
PlayerItemsS.className = "PlayerItems"
PlayerItemsS.TAG_NAME = PlayerItemsS.className

function PlayerItemsS.new(player)
    local self = {
        player = player,
        _maid = Maid.new(),
    }
    setmetatable(self, PlayerItemsS)

    if not self:getFields() then return end
    self:setPlayerNetwork()
    self:createRemotes()
    self:resetItems()

    return self
end

function PlayerItemsS:resetItems()
    local itemState = self.playerState:get(S.Stores, "Items")
    for id in pairs(itemState.st) do
        do
            local action = {
                name = "remove",
                id = id,
            }
            self.playerState:get(S.Stores, "Items", action)
        end
    end
end

function PlayerItemsS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {},
        functions = {},
    }))
end

function PlayerItemsS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

function PlayerItemsS:getFields()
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

function PlayerItemsS:Destroy()
    self._maid:Destroy()
end

return PlayerItemsS