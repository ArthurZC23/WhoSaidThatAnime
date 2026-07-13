local actions = {}

function actions.setPlayerEqPets(state, action)
    state.players[action.playerId] = action.pets
    return state
end

return actions