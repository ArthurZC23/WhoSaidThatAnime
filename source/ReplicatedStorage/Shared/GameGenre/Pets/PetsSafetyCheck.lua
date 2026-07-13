local module = {}

function module.canPlayerEquip(playerState, numPets)
    local petsSessionState = playerState:get("Session", "Pets")
    local current = petsSessionState.currents.eq
    local limit = petsSessionState.limits.eq
    local totalNumPets = current + numPets
    --print(totalNumPets <= petsSessionState.limits.eq)
    --print("Finish")
    return totalNumPets <= limit
end

function module.canPlayerAcquireNewPets(playerState, numPets)
    local petsSessionState = playerState:get("Session", "Pets")
    local current = petsSessionState.currents.st
    local limit = petsSessionState.limits.st

    local totalNumPets = current + numPets
    return totalNumPets <= limit
end

return module