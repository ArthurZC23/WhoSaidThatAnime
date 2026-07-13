local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Cronos = Mod:find({"Cronos", "Cronos"})
local Maid = Mod:find({"Maid"})
local BinderUtils = Mod:find({"Binder", "Utils"})

local localPlayer = Players.LocalPlayer

local PlayerRaceInviteGuiC = {}
PlayerRaceInviteGuiC.__index = PlayerRaceInviteGuiC
PlayerRaceInviteGuiC.className = "PlayerRaceInviteGui"
PlayerRaceInviteGuiC.TAG_NAME = PlayerRaceInviteGuiC.className

function PlayerRaceInviteGuiC.new(player)
    if player ~= localPlayer then return end

    local self = {
        player = player,
        _maid = Maid.new(),
    }
    setmetatable(self, PlayerRaceInviteGuiC)
    if not self:getFields() then return end
    self:openGui()

    return self
end

function PlayerRaceInviteGuiC:openGui()
    self.view:open()
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PlayerRaceInviteGuiC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerGuis", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            self.controller = self.playerGuis.controllers["RaceInviteController"]
            if not self.controller then return end
            self.view = self.controller.view
            if not self.view then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=nil
    })
end

function PlayerRaceInviteGuiC:Destroy()
    self._maid:Destroy()
end

return PlayerRaceInviteGuiC