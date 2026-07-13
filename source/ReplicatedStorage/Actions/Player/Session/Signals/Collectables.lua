local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        groupByTierPosId = SignalE.new(),
        addMoving = SignalE.new(),
        removeMoving = SignalE.new(),
        startSteal = SignalE.new(),
        stopSteal = SignalE.new(),
        startStolen = SignalE.new(),
        stopStolen = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        groupByTierPosId = {
            events.groupByTierPosId,
        },
        addMoving = {
            events.addMoving,
        },
        removeMoving = {
            events.removeMoving,
        },
        startSteal = {
            events.startSteal,
        },
        stopSteal = {
            events.stopSteal,
        },
        startStolen = {
            events.startStolen,
        },
        stopStolen = {
            events.stopStolen,
        },
    }

    return signals
end

return module