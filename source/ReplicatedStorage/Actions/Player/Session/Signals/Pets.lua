local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SignalE = Mod:find({"Signal", "Event"})

local module = {}

function module.createSignals()
    local signals = {}

    signals.events = {
        IncrementHatchedEggs = SignalE.new(),
        IncrementEqLimit = SignalE.new(),
        IncrementStashLimit = SignalE.new(),
        setStashLimit = SignalE.new(),
        UpdateCurrentEq = SignalE.new(),
        UpdateCurrentSt = SignalE.new(),
        removeFromPetAggregation = SignalE.new(),
        addToPetAggregation = SignalE.new(),
        addPet = SignalE.new(),
        deletePet = SignalE.new(),
        massPetDelete = SignalE.new(),
        setLevel = SignalE.new(),
        startAutoHatch = SignalE.new(),
        stopAutoHatch = SignalE.new(),
        resetAutoHatch = SignalE.new(),
        setSortingScores = SignalE.new(),
        setSortingCriteria = SignalE.new(),
    }

    local events = signals.events

    signals.bindedToAction = {
        IncrementHatchedEggs = {
            events.IncrementHatchedEggs
        },
        IncrementEqLimit = {
            events.IncrementEqLimit
        },
        IncrementStashLimit = {
            events.IncrementStashLimit,
            events.setStashLimit,
        },
        setStashLimit = {
            events.setStashLimit,
        },
        UpdateCurrentEq = {
            events.UpdateCurrentEq,
        },
        UpdateCurrentSt = {
            events.UpdateCurrentSt,
        },
        SetCurrentEq = {
            events.UpdateCurrentEq,
        },
        SetCurrentSt = {
            events.UpdateCurrentSt,
        },
        removeFromPetAggregation = {
            events.removeFromPetAggregation,
        },
        addToPetAggregation = {
            events.addToPetAggregation,
        },
        addPet = {
            events.addPet,
        },
        deletePet = {
            events.deletePet,
        },
        massPetDelete = {
            events.massPetDelete,
        },
        setLevel = {
            events.setLevel,
        },
        startAutoHatch = {
            events.startAutoHatch,
        },
        stopAutoHatch = {
            events.stopAutoHatch,
        },
        resetAutoHatch = {
            events.resetAutoHatch,
        },
        setSortingScores = {
            events.setSortingScores,
        },
        setSortingCriteria = {
            events.setSortingCriteria,
        },
    }

    return signals
end

return module