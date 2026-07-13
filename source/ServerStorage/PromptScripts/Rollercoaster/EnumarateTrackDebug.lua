local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Coaster = workspace.Studio.Tmp.CoasterTrack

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
    for i = 59, 59 do
        print("Idx: ", i)
        local p0 = Coaster[tostring(i-1)].Position
        local raycastResult = workspace:Raycast(p0, Vector3.new(0, 0, -1024), raycastParams)

        local debugRayPart = Instance.new("Part")
        debugRayPart.Anchored = true
        debugRayPart.CanCollide = false
        debugRayPart.Color = Color3.fromRGB(255, 0, 0)
        debugRayPart.Transparency = 0.5
        debugRayPart.Position = p0
        debugRayPart.CFrame = Coaster[tostring(i-1)].CFrame
        debugRayPart.Size = Vector3.new(1, 1, 1024)
        debugRayPart.Parent = workspace.Studio.Tmp
        Debris:AddItem(debugRayPart, 30)
        debugRayPart.Name = ("Ray%s"):format(i)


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
