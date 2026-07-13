local actions = {}

-- Backpack doesn't have id. Content is dynamic, you need to see value to determine what it's. The id is not enough.
function actions.add(state, action)
    local uid = state.nextId
    action.uid = uid
    state.st[uid] = action.data
    state.nextId = tostring(tonumber(state.nextId) + 1)
    return state
end

function actions.setBackpack(state, action)
    state.st[action.uid] = action.data
    return state
end

function actions.remove(state, action)
    action.toolState = state.st[action.uid]
    state.st[action.uid] = nil
    return state
end

return actions