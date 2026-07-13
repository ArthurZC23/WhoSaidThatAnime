local actions = {}

function actions.setMusic(state, action)
    state.config.Music = action.value
    action.key = "Music"
    return state
end

function actions.setFastMode(state, action)
    state.config.FastMode = action.value
    return state
end

function actions.setHideOtherPets(state, action)
    state.config.HideOtherPets = action.value
    action.key = "HideOtherPets"
    return state
end

function actions.setHideAllPets(state, action)
    state.config.HideAllPets = action.value
    action.key = "HideAllPets"
    return state
end

return actions