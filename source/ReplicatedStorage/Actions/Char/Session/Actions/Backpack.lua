local actions = {}

function actions.eq(state, action)
    state.eq = action.uid
    return state
end

function actions.uneq(state, action)
    state.eq = nil
    return state
end

-- function actions.setBackpackSlots(state, action)
--     state.slots = action.slots
--     return state
-- end

return actions