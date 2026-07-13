local actions = {}

function actions.setMoneyRate(state, action)
    state.moneyRate = action.moneyRate
    return state
end

function actions.setBase(state, action)
    state.base = action.id
    return state
end

function actions.setLock(state, action)
    state.lock.timer = action.t1
    return state
end

return actions