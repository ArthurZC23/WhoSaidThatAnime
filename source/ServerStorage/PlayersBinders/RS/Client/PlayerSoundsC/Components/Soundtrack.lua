local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local Bach = Mod:find({"Bach", "Bach"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local S = Data.Strings.Strings

local localPlayer = Players.LocalPlayer
local binderPlayerGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerGameState"})
local playerGameState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binderPlayerGameState, inst=localPlayer})

local Soundtrack = {}
Soundtrack.__index = Soundtrack
Soundtrack.className = "Soundtrack"
Soundtrack.TAG_NAME = Soundtrack.className

function Soundtrack.new(playerSounds)
    local self = {
        _maid = Maid.new(),
        playerSounds = playerSounds,
    }
    setmetatable(self, Soundtrack)

    if not self:getFields() then return end

    self:handleSoundtrack()

    return self
end

function Soundtrack:handleSoundtrack()
    local function update()
        if self._maid.isDestroyed then return end
        if Data.Engine.Engine.noMusic then return end
        local playerSoundtrack = localPlayer:GetAttribute("Soundtrack")
        local gameSoundtrack = workspace:GetAttribute("Soundtrack")
        if playerSoundtrack == gameSoundtrack then return end
        localPlayer:SetAttribute("Soundtrack", gameSoundtrack)
        local soundtracks = workspace.Audio.Soundtracks[gameSoundtrack]:GetChildren()
        Bach:play(
            soundtracks[Random.new():NextInteger(1, #soundtracks)],
            Bach.SoundTypes.Soundtrack,
            {soundtrackType = gameSoundtrack}
        )
    end
    self._maid:Add(workspace:GetAttributeChangedSignal("Soundtrack"):Connect(update))
    update()
end

function Soundtrack:getFields()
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

function Soundtrack:Destroy()
    self._maid:Destroy()
end

return Soundtrack