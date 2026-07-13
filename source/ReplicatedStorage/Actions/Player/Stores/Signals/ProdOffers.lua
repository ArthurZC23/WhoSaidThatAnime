local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        startOffer = SignalE.new(),
        showOffers = SignalE.new(),
        finishOffer = SignalE.new(),
        resetOffers = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        startOffer = {
            events.startOffer
        },
        showOffers = {
            events.showOffers
        },
        finishOffer = {
            events.finishOffer
        },
        resetOffers = {
            events.resetOffers
        },
    }

    return signals
end

return module