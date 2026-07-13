local actions = {}

function actions.addMoneyToPool(state, action)
    state.pool[action.posId] = state.pool[action.posId] or 0
    state.pool[action.posId] = state.pool[action.posId] + action.value
    return state
end

function actions.resetMoneyPool(state, action)
    state.pool[action.posId] = 0
    return state
end

function actions.addMoneyToOfflinePool(state, action)
    state.poolOff[action.posId] = state.poolOff[action.posId] or 0
    state.poolOff[action.posId] = state.poolOff[action.posId] + action.value
    return state
end

function actions.resetMoneyOfflinePool(state, action)
    state.poolOff[action.posId] = 0
    return state
end

function actions.setBaseUpgrade(state, action)
    state.baseUpgrade = action.id
    return state
end

function actions.setNumPositions(state, action)
    state.numPos = action.value
    return state
end

return actions