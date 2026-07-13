local Data = script:FindFirstAncestor("Data")
local DeveloperProducts = require(Data.DataStore.DeveloperProducts)

local module = {}
module.idData = {
    ["16"] = {
        baseColor = Color3.fromRGB(255, 255, 0),
        productNameColor = Color3.fromRGB(255, 255, 0),
        -- thumbnail = "",
        viewName = "[OP] Flash Speed!",
    },
    ["17"] = {
        baseColor = Color3.fromRGB(19, 231, 255),
        productNameColor = Color3.fromRGB(19, 231, 255),
        -- thumbnail = "",
        viewName = "[OP] Flash Speed 100!",
    },
    ["18"] = {
        baseColor = Color3.fromRGB(255, 0, 0),
        productNameColor = Color3.fromRGB(255, 0, 0),
        -- thumbnail = "",
        viewName = "[OP] Flash Speed 999!",
    },
    ["30"] = {
        baseColor = Color3.fromRGB(255, 0, 0),
        productNameColor = Color3.fromRGB(255, 0, 0),
        thumbnail = "rbxassetid://111122238982246",
        viewName = "Nuke!",
    },
    ["31"] = {
        baseColor = Color3.fromRGB(255, 0, 0),
        productNameColor = Color3.fromRGB(255, 0, 0),
        thumbnail = "rbxassetid://97094905030800",
        viewName = "Spawn Monster Level 999!",
    },
    ["10"] = {
        baseColor = Color3.fromRGB(0, 175, 0),
        productNameColor = Color3.fromRGB(0, 175, 0),
        -- thumbnail = "rbxassetid://97094905030800",
        viewName = "Ride Worm.\n(Equip to ride the worm!)",
    },
}
module.nameData = {}

for name, data in pairs(DeveloperProducts.nameData) do
    if data.moneyType and module.nameData[name] == nil then
        module.nameData[name] = {
            id = data.id,
            name = name,
            baseValue = data.baseValue,
            moneyType = data.moneyType,
            sourceType = data.sourceType,
            price = data.price,
            _type = "Money",
        }
        if data.ignoreMultiplier then
            module.nameData[name].ignoreMultiplier = data.ignoreMultiplier
        else
            module.nameData[name].hasMultiplier = false
        end
        module.idData[data.id] = module.nameData[name]
    end
    module.nameData[name] = data
end

return module