local GearToToolF = workspace.Studio.GearToTool

local toolProto = GearToToolF.Proto
local GearsF = GearToToolF.Gears

for i, gear in ipairs(GearsF:GetChildren()) do
    local meshId
    local textureId
    local basePart = gear:FindFirstChildWhichIsA("BasePart", true)
    local accessory = gear:FindFirstChildWhichIsA("Accessory")
    if basePart.ClassName == "MeshPart" then
        meshId = basePart.MeshId
        textureId = basePart.TextureID
        if textureId == "" then
            local SurfaceAppearance = basePart:FindFirstChildWhichIsA("SurfaceAppearance")
            if SurfaceAppearance then
                textureId = SurfaceAppearance.ColorMap
            end
        end
    elseif basePart.ClassName == "Part" then
        local specialMesh = basePart:FindFirstChildWhichIsA("SpecialMesh")
        meshId = specialMesh.MeshId
        textureId = specialMesh.TextureId
    end
    local tool = toolProto:Clone()
    tool.PrimaryPart = tool.Skeleton.Handle
    tool.Name = accessory.Name

    local model = Instance.new("Model")
    model.Parent = tool

    local meshPart = Instance.new("MeshPart")
    meshPart.Size = basePart.Size
    meshPart.Parent = model
    meshPart.CFrame = tool.Skeleton.Handle.CFrame
    model.PrimaryPart = meshPart

    meshPart.TextureID = textureId
    tool.Parent = GearToToolF

end

-- tool.Model:Destroy()
-- gear:Destroy()



