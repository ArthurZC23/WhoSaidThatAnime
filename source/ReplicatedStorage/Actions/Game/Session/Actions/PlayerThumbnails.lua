local actions = {}

function actions.setThumbnails(state, action)
    state.thumbs = action.thumbs
    return state
end

return actions