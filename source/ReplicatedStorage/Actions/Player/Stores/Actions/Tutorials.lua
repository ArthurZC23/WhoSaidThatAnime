local actions = {}

function actions.finishTutorial(state, action)
    state.f[tostring(action.tutorialId)] = {}
    return state
end

return actions