local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        setLuck = SignalE.new(),
        resetLuck = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        setLuck = {
            events.setLuck,
        },
        resetLuck = {
            events.resetLuck,
        },
    }

    return signals
end

return module