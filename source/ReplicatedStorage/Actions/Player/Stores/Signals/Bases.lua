local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        addMoneyToPool = SignalE.new(),
        resetMoneyPool = SignalE.new(),
        setMoneyPool = SignalE.new(),
        addMoneyToOfflinePool = SignalE.new(),
        resetMoneyOfflinePool = SignalE.new(),
        setMoneyOfflinePool = SignalE.new(),
        setBaseUpgrade = SignalE.new(),
        setNumPositions = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        addMoneyToPool = {
            events.addMoneyToPool,
            events.setMoneyPool,
        },
        resetMoneyPool = {
            events.resetMoneyPool,
            events.setMoneyPool,
        },
        addMoneyToOfflinePool = {
            events.addMoneyToOfflinePool,
            events.setMoneyOfflinePool,
        },
        resetMoneyOfflinePool = {
            events.resetMoneyOfflinePool,
            events.setMoneyOfflinePool,
        },
        setBaseUpgrade = {
            events.setBaseUpgrade,
        },
        setNumPositions = {
            events.setNumPositions,
        },
    }

    return signals
end

return module