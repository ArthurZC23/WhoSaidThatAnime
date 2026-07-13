local actions = {}

function actions.setTarget(state, action)
    state.target = action.data
    return state
end

function actions.purchaseTroll(state, action)
    return state
end

function actions.setBlind(state, action)
    state.blind = action.data
    return state
end

function actions.setFreeze(state, action)
    state.freeze = action.data
    return state
end

function actions.setJumpScare(state, action)
    return state
end

function actions.setFling(state, action)
    state.fling = action.data
    return state
end


return actions