local actions = {}

function actions.startSurf(state, action)
    state.surf = {
        id = action.id,
        mu = action.mu,
        dur = action.dur,
        lvl = action.lvl,
    }
    return state
end

function actions.stopSurf(state, action)
    state.surf = nil
    return state
end

function actions.startGrab(state, action)
    table.insert(state.grabs, {
        id = action.id,
        mu = action.mu,
        dur = action.dur,
        lvl = action.lvl,
    })
    return state
end

function actions.stopGrab(state, action)
    action.collStateData = state.grabs[action.idx]
    state.grabs[action.idx] = nil
    return state
end

function actions.startSteal(state, action)
    state.stealing = {
        id = action.id,
        mu = action.mu,
    }

    return state
end

function actions.stopSteal(state, action)
    state.stealing = nil
    return state
end

function actions.startStolen(state, action)
    state.stolen[action.posId] = {
        id = action.id,
        mu = action.mu,
    }
    return state
end

function actions.stopStolen(state, action)
    state.stolen[action.posId] = nil
    return state
end

return actions