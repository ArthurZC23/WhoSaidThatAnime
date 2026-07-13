local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        setSpeed = SignalE.new(),
        setHealth = SignalE.new(),
        setMapRewardMoney_1 = SignalE.new(),
        anyUpdate = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        setSpeed = {
            events.setSpeed,
            events.anyUpdate,
        },
        setHealth = {
            events.setHealth,
            events.anyUpdate,
        },
        setMapRewardMoney_1 = {
            events.setMapRewardMoney_1,
            events.anyUpdate,
        },
    }

    return signals
end

return module