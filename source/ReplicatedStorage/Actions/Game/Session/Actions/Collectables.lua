local actions = {}

function actions.setLuck(state, action)
    state.luck = action.luck
    state.t1 = action.t1
    return state
end

function actions.resetLuck(state, action)
    state.luck = "1"
    state.t1 = nil
    return state
end

return actions