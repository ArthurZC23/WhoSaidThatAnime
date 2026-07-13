local actions = {}

function actions.eq(state, action)
    state.eq = action.id
    return state
end

function actions.unequip(state, action)
    state.eq = nil
    return state
end

return actions