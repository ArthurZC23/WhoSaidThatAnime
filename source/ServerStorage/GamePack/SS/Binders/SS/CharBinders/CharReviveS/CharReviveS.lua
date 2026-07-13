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

local CharReviveS = {}
CharReviveS.__index = CharReviveS
CharReviveS.className = "CharRevive"
CharReviveS.TAG_NAME = CharReviveS.className

function CharReviveS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharReviveS)

    if not self:getFields() then return end
    -- self:handleRevive()
    self:handleCheckpointReset()

    return self
end

local Promise = Mod:find({"Promise", "Promise"})
function CharReviveS:handleRevive()
    local pos_1 = self.playerState:get(S.Session, "Checkpoint").pos
    if not pos_1 then return end
    Promise.delay(15):andThen(function()
        local pos_2 = self.playerState:get(S.Session, "Checkpoint").pos
        if not (pos_1.X == pos_2.X and pos_1.Y == pos_2.Y and pos_1.Z == pos_2.Z) then return end
        do
            local action = {
                name="resetCheckpoint",
                purchasedCheckpoint = true,
            }
            self.playerState:set(S.Session, "Checkpoint", action)
        end
    end)
end

function CharReviveS:handleCheckpointReset()
    local checkState = self.playerState:get(S.Session, "Checkpoint")
    if checkState.protected then
        do
            local action = {
                name="removeProtection",
            }
            self.playerState:set(S.Session, "Checkpoint", action)
        end
    else
        do
            local action = {
                name="resetCheckpoint",
                purchasedCheckpoint = true,
            }
            self.playerState:set(S.Session, "Checkpoint", action)
        end
    end
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharReviveS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.player = PlayerUtils:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            self.rootJoint = ComposedKey.getFirstDescendant(self.char, {"LowerTorso", "Root"})
            if not self.rootJoint then return end

            local bindersData = {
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

function CharReviveS:Destroy()
    self._maid:Destroy()
end

return CharReviveS