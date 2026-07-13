local actions = {}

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

function actions.setLowGravity(state, action)
    state.lowGravity = action.data
    return state
end

function actions.setPushEveryone(state, action)
    return state
end

return actions