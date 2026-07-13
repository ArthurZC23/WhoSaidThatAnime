local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        setMusic = SignalE.new(),
        setFastMode = SignalE.new(),
        setHideOtherPets = SignalE.new(),
        setHideAllPets = SignalE.new(),
        toggle = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        setMusic = {
            events.setMusic,
            events.toggle,
        },
        setFastMode = {
            events.setFastMode,
            events.toggle,
        },
        setHideOtherPets = {
            events.setHideOtherPets,
            events.toggle,
        },
        setHideAllPets = {
            events.setHideAllPets,
            events.toggle,
        },
    }

    return signals
end

return module