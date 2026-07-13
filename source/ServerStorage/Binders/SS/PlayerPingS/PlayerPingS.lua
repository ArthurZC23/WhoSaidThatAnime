local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Queue = Mod:find({"DataStructures", "Queue"})
local GaiaServer = Mod:find({"Gaia", "Server"})

local PlayerPingS = {}
PlayerPingS.__index = PlayerPingS
PlayerPingS.className = "PlayerPing"
PlayerPingS.TAG_NAME = PlayerPingS.className

function PlayerPingS.new(player)
    local self = {
        player = player,
        _maid = Maid.new(),
    }
    setmetatable(self, PlayerPingS)

    self:createRemotes()

    self.pingQueue = Queue.new({}, {
        maxSize=10,
        fullQueueHandler=Queue.FullQueueHandlers.ReplaceOld,
    })

    self._maid:Add2(self.SendPingRE.OnServerEvent:Connect(function(plr, ping)
        if player ~= plr then return end
        self:updatePing(ping)
    end))

    self:handlePingRequest()

    return self
end

function PlayerPingS:handlePingRequest()
    self._maid:Add2(self.PingRE.OnServerEvent:Connect(function(plr)
        if self.player ~= plr then return end
        self.PingRE:FireClient(self.player)
    end))
end

function PlayerPingS:updatePing(ping)
    self.pingQueue:pushLeft(ping)

    self.pingAvg = 0
    local size = 0
    for _, sample in pairs(self.pingQueue._queue) do
        self.pingAvg = self.pingAvg + sample
        size = size + 1
    end
    self.pingAvg = self.pingAvg / size
    --print(("%s Ping: %s"):format(self.player.Name, self.pingAvg))
end

function PlayerPingS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {"Ping", "SendPing"},
        functions = {},
    }))
end

function PlayerPingS:Destroy()
    self._maid:Destroy()
end

return PlayerPingS