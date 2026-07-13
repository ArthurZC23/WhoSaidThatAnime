local actions = {}

function actions.add(state, action)
    state.cur = state.cur + action.value
    return state
end

return actions