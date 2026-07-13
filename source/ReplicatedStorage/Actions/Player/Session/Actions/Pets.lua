local actions = {}

function actions.IncrementHatchedEggs(state, action)
    state.EggsHatched = state.EggsHatched + action.value
    return state
end

function actions.IncrementEqLimit(state, action)
    state.limits.eq = state.limits.eq + action.value
    return state
end

function actions.IncrementStashLimit(state, action)
    state.limits.st = state.limits.st + action.value
    return state
end

function actions.setStashLimit(state, action)
    state.limits.st = action.value
    return state
end

function actions.SetCurrentEq(state, action)
    state.currents.eq = action.value
    return state
end

function actions.UpdateCurrentEq(state, action)
    state.currents.eq = state.currents.eq + action.value
    return state
end

function actions.SetCurrentSt(state, action)
    state.currents.st = action.value
    return state
end

function actions.UpdateCurrentSt(state, action)
    state.currents.st = state.currents.st + action.value
    return state
end

function actions.removeFromPetAggregation(state, action)
    local sizes = {}
    for i, cId in ipairs(action.cIds) do
        local petId = action.petsIds[i]
        local idx = table.find(state.aggregation[cId][action.lockType].petsIds, petId)
        table.remove(state.aggregation[cId][action.lockType].petsIds, idx)
        if not sizes[cId] then sizes[cId] = 0 end
        sizes[cId] = sizes[cId] + 1
    end
    for cId, size in pairs(sizes) do
        state.aggregation[cId][action.lockType].size = state.aggregation[cId][action.lockType].size - size
    end
    return state
end

-- This is a very interesting approach because it gives the action + initial state
-- functionality
function actions.addToPetAggregation(state, action)
    local sizes = {}
    for i, cId in ipairs(action.cIds) do
        local petId = action.petsIds[i]
        -- Lazy loading of cId need to be performed in a action. Is better than having a lot of empty tables, specially for low end devices.
        if not state.aggregation[cId] then
            state.aggregation[cId] = {
                unlocked = {
                    petsIds = {}, size = 0
                },
                locked = {
                    petsIds = {}, size = 0
                },
            }
        end
        table.insert(state.aggregation[cId][action.lockType].petsIds, petId)
        if not sizes[cId] then sizes[cId] = 0 end
        sizes[cId] = sizes[cId] + 1
    end
    for cId, size in pairs(sizes) do
        state.aggregation[cId][action.lockType].size = state.aggregation[cId][action.lockType].size + size
    end
    return state
end

function actions.addPet(state, action)
    state.st[action.petId] = {}
    return state
end

function actions.deletePet(state, action)
    action.petData = state.st[action.petId]
    state.st[action.petId] = nil
    return state
end

function actions.massPetDelete(state, action)
    action.petsData = {}
    for _, petId in ipairs(action.petIds) do
        action.petsData[petId] = state.st[petId]
        state.st[petId] = nil
    end
    return state
end

function actions.setLevel(state, action)
    state.st[action.petId].lvl = action.lvl
    return state
end

function actions.startAutoHatch(state, action)
    state.autoHatch.isRunning = true
    return state
end

function actions.stopAutoHatch(state, action)
    state.autoHatch.isRunning = false
    state.autoHatch.stopAutoHatch = true
    return state
end

function actions.resetAutoHatch(state, action)
    state.autoHatch.isRunning = false
    state.autoHatch.stopAutoHatch = nil
    return state
end

function actions.setSortingScores(state, action)
    for scoreName, scoreValue in pairs(action.scores) do
        state.sorting.scores[scoreName][action.petId] = scoreValue
    end
    return state
end

function actions.setSortingCriteria(state, action)
    state.sorting.criteria = action.criteria
    return state
end

return actions