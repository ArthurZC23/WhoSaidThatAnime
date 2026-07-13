local RunService = game:GetService("RunService")

if RunService:IsClient() then error("Action data decoder must run on Server.") end

local module = {}

function module.setCheckpoint(action)
    local pos = action.pos
    action.pos = {pos.X, pos.Y, pos.Z}
    return action
end

return module