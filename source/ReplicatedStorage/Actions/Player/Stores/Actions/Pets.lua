-- Pet data model

-- local newData = {
--     cId: id for that particular pet model (base pet and evol (like shiny) have different cIds)
--     xp: Total experience (level is not stored)
--     p: Power
--     ptyName: Name that the user sees (deprectad. It takes too much memory per pet)
-- }

-- eq is a set
-- st is a dict. Since nextId is always a string-number (remember that I should not have sparse arrays)
-- and start in 0, pets is an array (NO!). However, as soon
-- as one pet is removed, it's no longer an array.

local actions = {}

function actions.addPet(state, action)
    local petId = tostring(state.nextId)
    state.st[petId] = action.petData

    state.nextId = tostring(tonumber(state.nextId) + 1)
    action.petId = petId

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

function actions.equipPet(state, action)
    state.eq[action.petId] = true
    return state
end

function actions.unequipPet(state, action)
    state.eq[action.petId] = nil
    return state
end

function actions.unequipAllPets(state, action)
    action.petsIds = {}
    for petId, _ in pairs(state.eq) do
        table.insert(action.petsIds, petId)
    end
    state.eq = {}
    return state
end

function actions.setXp(state, action)
    local petData = state.st[action.petId]
    petData.xp = math.floor(action.xp)
    return state
end

function actions.addXp(state, action)
    local petData = state.st[action.petId]
    petData.xp = math.floor(petData.xp + action.xp)
    return state
end

function actions.setLock(state, action)
    local petData = state.st[action.petId]
    petData.lock = action.value

    return state
end

function actions.setBossDropOdds(state, action)
    state.boss.dropsOdds = action.dropsOdds

    return state
end

return actions