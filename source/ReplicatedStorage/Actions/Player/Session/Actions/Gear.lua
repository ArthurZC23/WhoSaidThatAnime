local actions = {}

function actions.add(state, action)
    state.st[action.assetId] = state.st[action.assetId] or 0
    state.st[action.assetId] = state.st[action.assetId] + 1
    return state
end

function actions.remove(state, action)
    state.st[action.assetId] = state.st[action.assetId] or 1
    action.gearIdx = state.st[action.assetId]
    state.st[action.assetId] = math.max(state.st[action.assetId] - 1, 0)
    return state
end

return actions