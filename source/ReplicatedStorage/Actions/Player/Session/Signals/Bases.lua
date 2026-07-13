local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        setBase = SignalE.new(),
        setLock = SignalE.new(),
        setMoneyRate = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        setBase = {
            events.setBase,
        },
        setLock = {
            events.setLock,
        },
        setMoneyRate = {
            events.setMoneyRate,
        },
    }

    return signals
end

return module