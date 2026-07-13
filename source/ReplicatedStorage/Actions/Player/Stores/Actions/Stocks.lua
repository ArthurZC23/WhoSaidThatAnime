local actions = {}

function actions.setStock(state, action)
    local id = action.stockId
    state.st[id] = state.st[id] or {}
    state.st[id].loops = action.loops
    state.st[id].stocks = action.stocks
    state.st[id].t1 = action.t1
    state.st[id].auto = action.auto
    return state
end

function actions.setStockQty(state, action)
    local id = action.stockId
    state.st[id].stocks[action.assetId].qty = action.qty
    return state
end

function actions.setAutoRestock(state, action)
    state.auto[action.stockId] = true
    return state
end

function actions.resetAutoRestock(state, action)
    state.auto[action.stockId] = nil
    return state
end

return actions