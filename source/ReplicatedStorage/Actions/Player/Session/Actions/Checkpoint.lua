local actions = {}

function actions.setCheckpoint(state, action)
    state.pos = action.pos
    state.protected = true
    return state
end

function actions.resetCheckpoint(state, action)
    state.pos = nil
    return state
end

function actions.removeProtection(state, action)
    state.protected = nil
    return state
end


return actions