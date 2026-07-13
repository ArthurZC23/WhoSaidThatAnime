local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Promise = Mod:find({"Promise", "Promise"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local localPlayer = Players.LocalPlayer

local PlayerPingC = {}
PlayerPingC.__index = PlayerPingC
PlayerPingC.className = "PlayerPing"
PlayerPingC.TAG_NAME = PlayerPingC.className

function PlayerPingC.new(player)
    if player ~= localPlayer then return end

    local self = {
        player = player,
        _maid = Maid.new(),
        lastPing = 0,
    }
    setmetatable(self, PlayerPingC)

    if not self:getFields() then return end

    self.pingArray = {}
    self.pingAvg = 0
    self.lastPing = 0
    self:addPing()
    self:flush()

    return self
end

function PlayerPingC:flush()
    self._maid:Add(BigBen.every(1, "Heartbeat", "time_", true):Connect(function()
        self.pingAvg = 0
        for _, sample in ipairs(self.pingArray) do
            self.pingAvg = self.pingAvg + sample
        end
        self.pingAvg = self.pingAvg / #self.pingArray
        self.SendPingRE:FireServer(self.pingAvg)
        self.pingArray = {}
        -- if self.player.UserId == 1700355376 or self.player.UserId == 925418276 then
        --     --print("FPS: ", self.pingAvg )
        -- end
    end))
end

function PlayerPingC:addPing()
    self._maid:Add(BigBen.every(1, "Heartbeat", "time_", true):Connect(function()
        local t0 = os.clock()
        Promise.fromEvent(self.PingRE.OnClientEvent):andThen(function()
            local t1 = os.clock()
            local ping = t1 - t0
            self.lastPing = ping
            table.insert(self.pingArray, ping)
        end)
        self.PingRE:FireServer()
    end))
end

function PlayerPingC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end
            local remotes = {
                "Ping", "SendPing"
            }
            local root = self.player
            if not BinderUtils.addRemotesToTable(self, root, remotes) then return end
            return true
        end,
        keepTrying=function()
            return self.player.Parent and self.player:HasTag(PlayerPingC.TAG_NAME)
        end,
        cooldown=nil
    })
end


function PlayerPingC:Destroy()
    self._maid:Destroy()
end

return PlayerPingC