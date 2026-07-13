local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local Promise = Mod:find({"Promise", "Promise"})
local Bach = Mod:find({"Bach", "Bach"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local CharUtils = Mod:find({"CharUtils", "CharUtils"})

local Blur = Lighting.Blur

local localPlayer = Players.LocalPlayer

local camera = workspace.CurrentCamera

local CharTrollC = {}
CharTrollC.__index = CharTrollC
CharTrollC.className = "CharTroll"
CharTrollC.TAG_NAME = CharTrollC.className

local function setAttributes()
    script:SetAttribute("PushForceMag", 1.5e3)
end
setAttributes()

function CharTrollC.new(char)
    local isLocalChar = CharUtils.isLocalChar(char)
    if not isLocalChar then return end

    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharTrollC)

    if not self:getFields() then return end
    self:createSignals()
    self:handleBlind()
    self:handleFreeze()
    self:handleJumpScare()
    self:handleFling()

    return self
end

function CharTrollC:handleFling()
    local function update(state)
        local maid = self._maid:Add2(Maid.new(), "TrollBlind")
        if state.fling.on then
            local dir = -self.charParts.hrp.CFrame.LookVector
            self.charRagdoll:setRagdoll(true, {
                Impulse = {
                    dir = dir,
                    mag = script:GetAttribute("PushForceMag")
                },
            })
        else
            self.charRagdoll:setRagdoll(false)
        end
    end
    self._maid:Add(self.playerState:getEvent(S.Session, "Troll", "setFling"):Connect(update))
    local state = self.playerState:get(S.Session, "Troll")
    update(state)
end

function CharTrollC:handleBlind()
    local function update(state)
        local maid = self._maid:Add2(Maid.new(), "TrollBlind")
        if not state.blind.on then return end
        if state.blind.playerId and self.player.UserId == state.blind.playerId  then return end
        maid:Add2(function()
            Blur.Size = 0
        end)
        Blur.Size = 56
    end
    self._maid:Add(self.playerState:getEvent(S.Session, "Troll", "setBlind"):Connect(update))
    local state = self.playerState:get(S.Session, "Troll")
    update(state)
end

function CharTrollC:handleFreeze()

end

local binderPlayerGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerGameState"})
local playerGameState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binderPlayerGameState, inst=localPlayer})
function CharTrollC:handleJumpScare()
    local function update(state)
        local view = self.charGuis.controllers["TrollController"].view
        view:startJumpScare()
    end
    self._maid:Add(playerGameState:getEvent(S.Session, "Troll", "setJumpScare"):Connect(update))
end


function CharTrollC:createSignals()
    return self._maid:Add(GaiaShared.createBinderSignals(self, self.char, {
        events = {},
    }))
end

local Devices = ReplicatedStorage.Devices
function CharTrollC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            self.player = Players:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            local bindersData = {
                {"CharParts", self.char},
                {"CharRagdoll", self.char},
                {"CharGuis", self.char},
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent and self.char:HasTag(CharTrollC.TAG_NAME)
        end,
        cooldown=1
    })
    return ok
end

function CharTrollC:Destroy()
    self._maid:Destroy()
end

return CharTrollC