local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not RunService:IsStudio() then return end

local housesPlots = workspace.Map.HousePlots
local tranparency = 1
for _, house in ipairs(housesPlots:GetChildren()) do
    local gui = house:FindFirstChild("ForSaleGui", true)
    local pp = gui.Parent
    pp.Name = "PP"

    local signModel = pp.Parent.Parent
    signModel.PrimaryPart = pp
    local Attachment = pp:FindFirstChild("Attachment")
    if not Attachment then
        Instance.new("Attachment", pp)
    end

    local root = signModel.Parent.Parent
    local skeleton = root:FindFirstChild("Skeleton")
    if skeleton then skeleton:Destroy() end
    skeleton = Instance.new("Model", root)
    skeleton.Name = "Skeleton"

    do
        local cameraView = ReplicatedStorage.Assets.Parts.GhostPart:Clone()
        cameraView.Size = Vector3.new(1, 1, 1)
        cameraView.Name = "CameraView"
        cameraView.Transparency = tranparency
        local cf0 = pp.CFrame
        local p0 = cf0.Position + 28 * cf0.LookVector + 4 * cf0.UpVector
        cameraView.CFrame = CFrame.lookAt(p0, cf0.Position)
        cameraView.Parent = skeleton
    end
    do
        local Teleport = ReplicatedStorage.Assets.Parts.GhostPart:Clone()
        Teleport.Size = Vector3.new(1, 1, 1)
        Teleport.Name = "Teleport"
        Teleport.Transparency = tranparency
        local cf0 = pp.CFrame
        local p0 = cf0.Position + 14 * cf0.LookVector + 0 * cf0.UpVector
        Teleport.CFrame = CFrame.lookAt(p0, cf0.Position)
        Teleport.Parent = skeleton
    end
    house:SetAttribute("id", house.Name)
    CollectionService:AddTag(house, "HousePlot")
end

-- local refData = workspace.Studio.Tmp.RefData:Clone()
-- refData.Parent = signModel
-- CollectionService:AddTag(signModel, "EzRef")

    -- do
    --     local HouseSpawnRef = ReplicatedStorage.Assets.Parts.GhostPart:Clone()
    --     HouseSpawnRef.Size = Vector3.new(1, 1, 1)
    --     HouseSpawnRef.Name = "Teleport"
    --     HouseSpawnRef.Transparency = tranparency
    --     HouseSpawnRef.Parent = skeleton
    -- end