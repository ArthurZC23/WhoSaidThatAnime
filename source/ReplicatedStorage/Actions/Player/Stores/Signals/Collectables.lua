local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        add = SignalE.new(),
        remove = SignalE.new(),
        setLevel = SignalE.new(),
        setMutators = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        add = {
            events.add,
            events.set,
        },
        remove = {
            events.remove,
            events.set,
        },
        eq = {
            events.setLevel,
        },
        setMutators = {
            events.setMutators,
        },
    }

    return signals
end

return module