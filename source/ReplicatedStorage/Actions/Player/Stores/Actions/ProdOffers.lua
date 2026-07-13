local actions = {}

-- madeBy = action.madeBy, -- ai/human
-- offerId = action.offerId, -- keep tracks of man made offers (ai ids should be random but not overlap with man made)
-- countT = action.countType, -- inGameTime/realTime (counts even when offilne)
-- productId = action.productId,
function actions.startOffer(state, action)
    state.run[action.id] = {
        t1 = action.t1, -- expiration timestamp
    }
    return state
end

function actions.showOffers(state, action)
    for id, _offerState in pairs(state.run) do
        _offerState.shown = true
    end
    return state
end

function actions.finishOffer(state, action)
    state.run[action.id] = nil
    state.f[action.id] = {
        -- p -- purchased
        -- e -- expired
        re = action.reason,
    }
    return state
end

function actions.resetOffers(state, action)
    state.run = {}
    state.f = {}
    return state
end

return actions