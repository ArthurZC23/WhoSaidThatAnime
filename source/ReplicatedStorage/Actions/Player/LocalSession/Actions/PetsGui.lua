local actions = {}

function actions.setGridState(state, action)
    state.gridState = action.value
    return state
end

function actions.setArePetsLoaded(state, action)
    state.arePetsLoaded = action.value
    return state
end

return actions