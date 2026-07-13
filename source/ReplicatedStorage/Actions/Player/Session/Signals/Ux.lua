local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        robuxPurchase = SignalE.new(),
        playSfx = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        robuxPurchase = {
            events.robuxPurchase,
        },
        playSfx = {
            events.playSfx,
        },
    }

    return signals
end

return module