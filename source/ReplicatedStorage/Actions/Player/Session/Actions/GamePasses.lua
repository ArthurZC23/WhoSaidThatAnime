local actions = {}

function actions.setPurchasablePasses(state, action)
    state.canBuy = action.value
    return state
end

return actions