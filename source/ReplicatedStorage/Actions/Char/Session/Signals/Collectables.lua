local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        startSurf = SignalE.new(),
        stopSurf = SignalE.new(),
        startGrab = SignalE.new(),
        stopGrab = SignalE.new(),
        startSteal = SignalE.new(),
        stopSteal = SignalE.new(),
        startStolen = SignalE.new(),
        stopStolen = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        startSurf = {
            events.startSurf,
        },
        stopSurf = {
            events.stopSurf,
        },
        startGrab = {
            events.startGrab,
        },
        stopGrab = {
            events.stopGrab,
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