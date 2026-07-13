local actions = {}

function actions.setSpeed(state, action)
    state.ups.Speed = action.value
    return state
end

function actions.setHealth(state, action)
    state.ups.Health = action.value
    return state
end

function actions.setMapRewardMoney_1(state, action)
    state.ups.MapRewardMoney_1 = action.value
    return state
end


return actions