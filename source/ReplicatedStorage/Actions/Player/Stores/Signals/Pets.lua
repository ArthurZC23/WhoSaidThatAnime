local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        addPet = SignalE.new(),
        deletePet = SignalE.new(),
        equipPet = SignalE.new(),
        unequipPet = SignalE.new(),
        setXp = SignalE.new(),
        addXp = SignalE.new(),
        setLock = SignalE.new(),
        massPetDelete = SignalE.new(),
        unequipAllPets = SignalE.new(),
        setBossDropOdds = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        addPet = {
            events.addPet
        },
        deletePet = {
            events.deletePet,
        },
        equipPet = {
            events.equipPet
        },
        unequipPet = {
            events.unequipPet
        },
        unequipAllPets = {
            events.unequipAllPets
        },
        setXp = {
            events.setXp
        },
        addXp = {
            events.addXp
        },
        setLock = {
            events.setLock
        },
        massPetDelete = {
            events.massPetDelete
        },
        setBossDropOdds = {
            events.setBossDropOdds
        },
    }

    return signals
end

return module