local actions = {}

function actions.setMorph(state, action)
    state.morph.id = action.value
    return state
end

return actions