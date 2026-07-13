local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        setGameEvent = SignalE.new(),
        resetGameEvent = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        setGameEvent = {
            events.setGameEvent,
        },
        resetGameEvent = {
            events.resetGameEvent,
        },
    }

    return signals
end

return module