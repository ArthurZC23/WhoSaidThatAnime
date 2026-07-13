local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Packs = {"MegaPack", "GameGenrePack", "GamePack"}

for _, Pack in ipairs(Packs) do
    local RootF = ServerStorage[Pack]
    local RS = RootF.RS
    RS.Name = Pack
    RS.Parent = ReplicatedStorage

    local ClientLoader = RootF.DaMatrix.ClientLoader
    ClientLoader.Name = "Loader"
    ClientLoader.Parent = RS.Client
end



local module = {}

return module