local actions = {}

function actions.addToPetCIndex(state, action)
    state.Pets[action.cId] = true
    return state
end

return actions