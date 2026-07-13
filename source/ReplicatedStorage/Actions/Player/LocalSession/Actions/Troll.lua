local actions = {}

function actions.activate(state, action)
    state.on = action.value
    state.target = action.data
    return state
end

function actions.setTarget(state, action)
    state.target = action.data
    return state
end

return actions