local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local TableUtils = Mod:find({"Table", "Utils"})

local Data = script:FindFirstAncestor("Data")
local S = require(Data.Strings.Strings)

local module = {}

module.idData = {
    ["1"] = {
        name = "BasicTools"
    },
    ["2"] = {
        name = "Collectables"
    },
}

module.nameData = {}
for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
end

return module