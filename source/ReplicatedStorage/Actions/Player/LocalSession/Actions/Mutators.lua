local actions = {}

function actions.startChooseCollectableToMutate(state, action)
	state.runCollectableToMutate = true
	return state
end

function actions.selectCollectableToMutate(state, action)
	state.selectedCollectableToMutate = action.uid
	return state
end

function actions.finishChooseCollectableToMutate(state, action)
	state.runCollectableToMutate = nil
	state.selectedCollectableToMutate = nil
	return state
end

return actions
