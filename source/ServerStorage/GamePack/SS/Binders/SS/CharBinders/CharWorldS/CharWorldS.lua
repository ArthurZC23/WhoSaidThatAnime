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

local CharWorldS = {}
CharWorldS.__index = CharWorldS
CharWorldS.className = "CharWorld"
CharWorldS.TAG_NAME = CharWorldS.className

function CharWorldS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharWorldS)

    if not self:getFields() then return end
    self:createRemotes()
    self:setPlayerNetwork()
    self:handleRegion()

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})


local ServerStorage = game:GetService("ServerStorage")
local TryDeveloperPurchaseBE = ServerStorage.Bindables.Events:WaitForChild("TryDeveloperPurchase")

function CharWorldS:handleRegion()
    local function add(regionState, action, regionName)
        if self._maid.isDestroyed then return end
        self.char:SetAttribute("worldId", action.worldId)
    end
    self._maid:Add2(self.charState:getEvent(S.Session, "Regions", "addWorldId"):Connect(add))

    local function remove(regionState, action, regionName)
        if self._maid.isDestroyed then return end
        local worldId = self.char:GetAttribute("worldId")
        if worldId ~= action.worldId then return end
        self.char:SetAttribute("worldId", nil)
    end
    self._maid:Add2(self.charState:getEvent(S.Session, "Regions", "removeWorldId"):Connect(remove))
    local regionState = self.charState:get(S.Session, "Regions")

    for worldId in pairs(Data.Worlds.Worlds.idData) do
        if regionState.regions[("World%s"):format(worldId)] then
            add(nil, {
                worldId = worldId,
            })
        end
    end
end

function CharWorldS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.char, {
        events = {},
        functions = {},
    }))
end

function CharWorldS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
    self.network:addDebounce({
        args={self.player, 0.5},
    })
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharWorldS:getFields()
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

function CharWorldS:Destroy()
    self._maid:Destroy()
end

return CharWorldS