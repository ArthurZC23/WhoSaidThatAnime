local RunService = game:GetService("RunService")

if RunService:IsServer() then error("Action data decoder must run on client.") end

local module = {}

function module.ragdollFlinge(action)
    action.force = Vector3.new(unpack(action.force))
    return action
end

return module