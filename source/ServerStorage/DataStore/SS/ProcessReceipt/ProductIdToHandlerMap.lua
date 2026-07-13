local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Handlers = script.Parent.Handlers

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local DeveloperProducts = Data.DataStore.DeveloperProducts

local map = {}
for productId, pData in pairs(DeveloperProducts.productIdData) do
    map[productId] = require(Handlers[pData.handler]).handler
end


return map