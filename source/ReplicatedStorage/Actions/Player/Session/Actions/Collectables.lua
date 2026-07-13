local actions = {}

function actions.groupByTierPosId(state, action)
    state.groups.tierPosId = action.group
    return state
end

function actions.startSteal(state, action)
    state.stealing = {
        aId = action.aId,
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
        aId = action.aId,
        mu = action.mu,
    }
    return state
end

function actions.stopStolen(state, action)
    state.stolen[action.posId] = nil
    return state
end

function actions.addMoving(state, action)
    state.mv[action.posId] = {
        aId = action.aId,
        mu = action.mu,
    }
    return state
end

function actions.removeMoving(state, action)
    state.mv[action.posId] = nil
    return state
end

return actions