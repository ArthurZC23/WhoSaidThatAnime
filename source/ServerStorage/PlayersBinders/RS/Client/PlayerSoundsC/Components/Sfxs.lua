local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local Bach = Mod:find({"Bach", "Bach"})
local Debounce = Mod:find({"Debounce", "Debounce"})
local S = Data.Strings.Strings
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})

local localPlayer = Players.LocalPlayer
local binderPlayerGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerGameState"})
local playerGameState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binderPlayerGameState, inst=localPlayer})

local Sfxs = {}
Sfxs.__index = Sfxs
Sfxs.className = "Sfxs"
Sfxs.TAG_NAME = Sfxs.className

function Sfxs.new(playerSounds)
    local self = {
        _maid = Maid.new(),
        playerSounds = playerSounds,
    }
    setmetatable(self, Sfxs)

    if not self:getFields() then return end
    self:sfxForPurchase()
    self:handleSfxRequest()

    return self
end

function Sfxs:handleSfxRequest()
    local function update(state, action)
        local sfxName = action.sfx
        local Sfx = ComposedKey.getFirstDescendant(workspace, {"Audio", "Sfx", sfxName})
        if not Sfx then
            Sfx = ComposedKey.getFirstDescendant(workspace, {"Audio", "SfxGui", sfxName})
        end
        if not Sfx then
            return
        end
        Sfx:Play()
    end
    self._maid:Add2(self.playerState:getEvent(S.Session, "Ux", "playSfx"):Connect(update))
end

function Sfxs:sfxForPurchase()
    local function playSfx()
        Bach:play("ChaChing", Bach.SoundTypes.SfxGui)
    end

    playSfx = Debounce.standard(playSfx)
    self.playerState:getEvent(S.Stores, "GamePasses", "addGamePass"):Connect(playSfx)
    self.playerState:getEvent(S.Stores, "Money_1", "Update"):Connect(function(_, action)
        if action.ux then
            playSfx()
        end
    end)
    self.playerState:getEvent(S.Stores, "SpinWheels", "addSpin"):Connect(function(_, action)
        if action.ux then
            playSfx()
        end
    end)
    self.playerState:getEvent(S.Stores, S.Rebirth, "add"):Connect(function(_, action)
        if action.ux then
            playSfx()
        end
    end)
    self.playerState:getEvent(S.Stores, "Upgrades", "anyUpdate"):Connect(function(_, action)
        if action.ux then
            playSfx()
        end
    end)
    playerGameState:getEvent(S.Session, "Collectables", "setLuck"):Connect(function(_, action)
        if action.ux then
            playSfx()
        end
    end)
    self.playerState:getEvent(S.Session, "Checkpoint", "resetCheckpoint"):Connect(function(_, action)
        if action.purchasedCheckpoint then
            playSfx()
        end
    end)
end

function Sfxs:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end
            return true
        end,
        keepTrying=function()
            return self.playerSounds.player.Parent
        end,
        cooldown=nil
    })
end

function Sfxs:Destroy()
    self._maid:Destroy()
end

return Sfxs