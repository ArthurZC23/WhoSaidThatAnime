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

local CharRaceS = {}
CharRaceS.__index = CharRaceS
CharRaceS.className = "CharRace"
CharRaceS.TAG_NAME = CharRaceS.className

function CharRaceS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharRaceS)

    if not self:getFields() then return end
    self:setConfig()
    self:teleport()
    self:setSpeed()

    return self
end

function CharRaceS:setConfig()
    self._maid:Add2(function()
        -- self.char:SetAttribute("TrollProtect", nil)
        task.delay(5, function()
            self.player:SetAttribute("CannotRevive", nil)
        end)
        self.player:SetAttribute(("blockNotificationStream%s"):format("Monster"), nil)
        self.char:SetAttribute("isRacing", nil)
    end)
    -- self.char:SetAttribute("TrollProtect", "Cannot troll while on race!")
    self.player:SetAttribute("CannotRevive", true)
    self.player:SetAttribute(("blockNotificationStream%s"):format("Monster"), true)
    self.char:SetAttribute("isRacing", true)
end

function CharRaceS:teleport()
    self.charTeleportInGame.CharTeleportSE:Fire({
        Targets = self.RaceMapTeleportTargets.Model:GetChildren()
    })
end

function CharRaceS:setSpeed()
    local humanoid = self.charParts.humanoid
    local lowerLimit = 120
    if humanoid.WalkSpeed < lowerLimit then
        local prop = self.charProps.props[self.charParts.humanoid]
        local cause = "GameEvent"
        self._maid:Add2(function()
            prop:removeCause("WalkSpeed", cause)
        end)
        prop:set("WalkSpeed", cause, lowerLimit)
    end
end

function CharRaceS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.char, {
        events = {},
        functions = {},
    }))
end

function CharRaceS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharRaceS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.player = PlayerUtils:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            local bindersData = {
                {"CharTeleportInGame", self.char},
                {"CharParts", self.char},
                {"CharProps", self.char},
                -- {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            local raceWorldName = workspace:GetAttribute("raceWorldName")
            if not raceWorldName then return end
            local RaceWorld = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName=("RaceWorld%s"):format(raceWorldName)})
            if not RaceWorld then return end
            self.RaceMapTeleportTargets = SharedSherlock:find({"EzRef", "GetSync"}, {inst=RaceWorld, refName=("MapTeleportTargets")})
            if not self.RaceMapTeleportTargets then return end

            local World = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName=("World1"):format()})
            if not World then return end
            self.MapTeleportTargets = SharedSherlock:find({"EzRef", "GetSync"}, {inst=World, refName=("MapTeleportTargets")})
            if not self.MapTeleportTargets then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=nil
    })
end

function CharRaceS:Destroy()
    self.char:SetAttribute("raceCountdown", nil)
    if self.charTeleportInGame.CharTeleportSE then
        self.charTeleportInGame.CharTeleportSE:Fire({
            Targets = self.MapTeleportTargets.Model:GetChildren()
        })
    end
    self._maid:Destroy()
end

return CharRaceS