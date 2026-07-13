local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Coaster = workspace.Wps.ChiBat

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Whitelist
raycastParams.FilterDescendantsInstances = {Coaster}
raycastParams.CollisionGroup = "Default"
raycastParams.IgnoreWater = true

for _, child in ipairs(Coaster:GetChildren()) do
    if child:IsA("Model") then
        for i, part in ipairs(child:GetChildren()) do
            part.Parent = Coaster
        end
        child:Destroy()
    else
        child.Locked = false
        child.Size = Vector3.new(10, 10, 0.1)
    end
end

task.wait()
local ok, err = pcall(function()
    local children = Coaster:GetChildren()
    for i = 2, #children do
        print("Idx: ", i)
        local cf0 = Coaster[tostring(i-1)].CFrame
        local p0 = cf0.Position
        local raycastResult = workspace:Raycast(p0, 1024 * cf0.LookVector, raycastParams)

        if raycastResult then
            print("x1")
            local inst = raycastResult.Instance
            inst.Name = tostring(i)
            local gui = inst:FindFirstChild("RollercoasterNumber")
            if gui then
                gui:Destroy()
            end
            gui = ReplicatedStorage.Assets.Guis.RollercoasterNumber:Clone()
            gui.TextLabel.Text = tostring(i)
            gui.Parent = inst
        else
            print("x2")
        end
    end
end)

if not ok then
    warn(err)
end


task.wait()
for _, child in ipairs(Coaster:GetChildren()) do
    if child:IsA("Model") then
        for i, part in ipairs(child:GetChildren()) do
            part.Parent = Coaster
        end
        child:Destroy()
    else
        child.Locked = false
        child.Size = Vector3.new(6, 1, 2)
    end
end

