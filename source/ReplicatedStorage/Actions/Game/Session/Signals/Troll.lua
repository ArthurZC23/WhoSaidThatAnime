local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        setBlind = SignalE.new(),
        setFreeze = SignalE.new(),
        setJumpScare = SignalE.new(),
        setLowGravity = SignalE.new(),
        setPushEveryone = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        setBlind = {
            events.setBlind,
        },
        setFreeze = {
            events.setFreeze,
        },
        setJumpScare = {
            events.setJumpScare,
        },
        setLowGravity = {
            events.setLowGravity,
        },
        setPushEveryone = {
            events.setPushEveryone,
        },
    }

    return signals
end

return module