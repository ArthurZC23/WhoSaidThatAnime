 local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        setTarget = SignalE.new(),
        purchaseTroll = SignalE.new(),
        setBlind = SignalE.new(),
        setFreeze = SignalE.new(),
        setJumpScare = SignalE.new(),
        setFling = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        setTarget = {
            events.setTarget
        },
        purchaseTroll = {
            events.purchaseTroll
        },
        setBlind = {
            events.setBlind
        },
        setFreeze = {
            events.setFreeze
        },
        setJumpScare = {
            events.setJumpScare
        },
        setFling = {
            events.setFling
        },
    }

    return signals
end

return module