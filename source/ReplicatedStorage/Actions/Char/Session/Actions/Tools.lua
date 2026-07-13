local actions = {}

function actions.enableTool(state, action)
    state.enabled = action.value
    return state
end

return actions