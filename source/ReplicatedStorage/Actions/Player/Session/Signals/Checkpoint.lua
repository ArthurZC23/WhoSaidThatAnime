local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        setCheckpoint = SignalE.new(),
        resetCheckpoint = SignalE.new(),
        removeProtection = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        setCheckpoint = {
            events.setCheckpoint,
        },
        resetCheckpoint = {
            events.resetCheckpoint,
        },
        removeProtection = {
            events.removeProtection,
        },
    }

    return signals
end

return module