local actions = {}

function actions.addPlayerBase(state, action)
    state.hasPlayer[action.id] = action.playerId
    state.empty[action.id] = nil

    return state
end

function actions.removePlayerBase(state, action)
    state.hasPlayer[action.id] = nil
    state.empty[action.id] = true

    return state
end

return actions