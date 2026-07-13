local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")

local Houses = ServerStorage.Assets.Houses

for _, desc in ipairs(Houses:GetDescendants()) do
    if desc.Name == "RefData" and desc:IsA("Folder") then
        local parent = desc.Parent
        CollectionService:RemoveTag(parent, "EzRef")
        desc:Destroy()
    end
end