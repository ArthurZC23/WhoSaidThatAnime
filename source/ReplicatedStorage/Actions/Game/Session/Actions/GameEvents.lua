local actions = {}

function actions.setGameEvent(state, action)
    state.gEvId = action.gEvId
    return state
end

function actions.resetGameEvent(state, action)
    state.lastGEvId = state.gEvId
    state.gEvId = nil
    return state
end

return actions