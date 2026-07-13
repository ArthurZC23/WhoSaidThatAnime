local actions = {}

function actions.add(state, action)
    state.st[action.id] = state.st[action.id] or 0
    state.st[action.id] = state.st[action.id] + action.value
    return state
end

function actions.remove(state, action)
    state.st[action.id] = state.st[action.id] - action.value
    return state
end


return actions