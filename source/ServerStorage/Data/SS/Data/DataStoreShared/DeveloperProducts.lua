local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Promise = Mod:find({"Promise", "Promise"})

local Data = script:FindFirstAncestor("Data")
local S = require(Data.Strings.Strings)
local DeveloperProducts = require(Data.DataStore.DeveloperProducts)

local module = {}

module.idData = DeveloperProducts.idData
for id, data in pairs(module.idData) do
    module.idData[id] = {
        productId = data.productId,
        name = data.name,
    }
end
module.nameData = {}
module.productIdData = {}

for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
    module.productIdData[data.productId] = data
end

return module