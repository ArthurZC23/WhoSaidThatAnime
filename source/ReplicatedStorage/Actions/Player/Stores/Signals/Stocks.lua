local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        setStock = SignalE.new(),
        setStockQty = SignalE.new(),
        setAutoRestock = SignalE.new(),
        resetAutoRestock = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        setStock = {
            events.setStock
        },
        setStockQty = {
            events.setStockQty
        },
        setAutoRestock = {
            events.setAutoRestock
        },
        resetAutoRestock = {
            events.resetAutoRestock
        },
    }

    return signals
end

return module