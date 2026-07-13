local RunService = game:GetService("RunService")

if RunService:IsClient() then error("Action data decoder must run on Server.") end

local module = {}

function module.ragdollFlinge(action)
    local force = action.force
    action.force = {force.X, force.Y, force.Z}
    return action
end

return module