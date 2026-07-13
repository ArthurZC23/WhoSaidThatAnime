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

local localPlayer = Players.LocalPlayer

local PlayerBaseC = {}
PlayerBaseC.__index = PlayerBaseC
PlayerBaseC.className = "PlayerBase"
PlayerBaseC.TAG_NAME = PlayerBaseC.className

function PlayerBaseC.new(player)
    if localPlayer ~= player then return end
    local self = {
        player = player,
        _maid = Maid.new(),
    }
    setmetatable(self, PlayerBaseC)

    if not self:getFields() then return end
    -- self:handleLockBaseTimer()

    return self
end

local Cronos = Mod:find({"Cronos", "Cronos"})
local TimeFormatter = Mod:find({"Formatters", "TimeFormatter"})
local BigBen = Mod:find({"Cronos", "BigBen"})
function PlayerBaseC:handleLockBaseTimer()

    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateBaseTimer")

        uMaid:Add2(function()
            self.LockBaseTimer.Text = ""
            self.LockBaseTimer.Visible = false
        end)

        local t1 = state.lock.timer
        if not t1 then
            self._maid:Remove("UpdateBaseTimer")
            return
        end
        self.LockBaseTimer.Visible = true

        uMaid:Add(BigBen.every(1, "Heartbeat", "time_", true):Connect(function()
            local timeLeft = math.max(t1 - Cronos:getTime(), 0)
            self.LockBaseTimer.Text = TimeFormatter.formatToHHMMSS(timeLeft)
            if timeLeft <= 0 then self._maid:Remove("UpdateBaseTimer") end
        end))
    end
    self._maid:Add2(self.playerState:getEvent(S.Session, "Bases", "setLock"):Connect(update))
    local state = self.playerState:get(S.Session, "Bases")
    update(state)
end

function PlayerBaseC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            if not self.TycoonArea then return end

            self.BasesF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="Bases"})
            if not self.BasesF then return end
            self.BasesF = self.BasesF:FindFirstChild("Bases")
            if not self.BasesF then return end

            local baseState = self.playerState:get(S.Session, "Bases")
            self.baseId = baseState.base
            if not self.baseId then return end

            self.Base = ComposedKey.getFirstDescendant(self.BasesF, {self.baseId, "Base"})
            if not self.Base then return end

            -- self.LockBaseGui = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.Base, refName=("LockBaseGui")})
            -- if not self.LockBaseGui then return end

            -- self.LockBaseTimer = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.LockBaseGui, refName=("Timer")})
            -- if not self.LockBaseTimer then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=1
    })
    return ok
end

function PlayerBaseC:Destroy()
    self._maid:Destroy()
end

return PlayerBaseC