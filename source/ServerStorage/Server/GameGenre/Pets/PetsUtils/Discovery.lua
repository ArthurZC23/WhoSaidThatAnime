local module = {}

function module.isPetNewDiscovery(playerState, cId)
    local cIndexState = playerState:get("Stores", "CIndex")
    if not cIndexState.Pets[cId] then
        return true
    end
end

return module