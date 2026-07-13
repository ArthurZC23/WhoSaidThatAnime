local actions = {}

function actions.add(state, action)
    local uid = state.nextCollId
    action.uid = uid
    state.nextCollId = tostring(tonumber(uid) + 1)
    state.st[action.uid] = {
        aId = action.aId,
        posId = action.posId,
        mu = action.mu,
        lvl = actions.lvl,
    }
    return state
end

function actions.remove(state, action)
    action.aId = state.st[action.uid].aId
    action.posId = state.st[action.uid].posId
    action.mu = state.st[action.uid].mu
    action.lvl = state.st[action.uid].lvl
    state.st[action.uid] = nil
    return state
end

function actions.setLevel(state, action)
    state.st[action.uid].lvl = action.lvl
    return state
end

function actions.setMutators(state, action)
    state.st[action.uid].mu = action.mu
    return state
end


return actions