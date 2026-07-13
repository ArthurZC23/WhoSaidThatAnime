local RunService = game:GetService("RunService")

if RunService:IsServer() then error("Action data decoder must run on client.") end

local module = {}

function module.setCheckpoint(action)
    local pos = action.pos
    action.pos = Vector3.new(pos.X, pos.Y, pos.Z)
    return action
end

return module