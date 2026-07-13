InsertService = game:GetService("InsertService")

local assets = {
    1158416, 2463690937, 2409285794,

}
for _, asset in ipairs(assets) do
    InsertService:LoadAsset(asset).Parent = game:GetService("ReplicatedStorage").Tmp
end