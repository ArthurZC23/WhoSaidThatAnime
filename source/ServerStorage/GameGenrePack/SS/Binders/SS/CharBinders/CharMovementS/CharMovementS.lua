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

local CharMovementS = {}
CharMovementS.__index = CharMovementS
CharMovementS.className = "CharMovement"
CharMovementS.TAG_NAME = CharMovementS.className

function CharMovementS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharMovementS)

    if not self:getFields() then return end
    self:handleSpeed()

    return self
end


function CharMovementS:handleSpeed()
    local prop = self.charProps.props[self.charParts.humanoid]
    if prop then
        prop:set("WalkSpeed", "Default", Data.Char.Char.speed.default)
    end

    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateStealing")
        if state.stealing then
            prop = self.charProps.props[self.charParts.humanoid]
            if prop then
                uMaid:Add2(function()
                    prop:removeCause("WalkSpeed", "Stealing")
                end)
                prop:set("WalkSpeed", "Stealing", 16)
            end
        end
    end
    self._maid:Add2(self.playerState:getEvent(S.Session, "Collectables", "stopSteal"):Connect(update))
    self._maid:Add2(self.playerState:getEvent(S.Session, "Collectables", "startSteal"):Connect(update))
    local state = self.playerState:get(S.Session, "Collectables")
    update(state)
end

function CharMovementS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.char, {
        events = {},
        functions = {},
    }))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharMovementS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.player = PlayerUtils:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            local bindersData = {
                {"CharParts", self.char},
                {"CharState", self.char},
                {"CharProps", self.char},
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

function CharMovementS:Destroy()
    self._maid:Destroy()
end

return CharMovementS