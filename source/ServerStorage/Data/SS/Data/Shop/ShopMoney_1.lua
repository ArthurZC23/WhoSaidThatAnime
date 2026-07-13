local Data = script:FindFirstAncestor("Data")
local DeveloperProducts = require(Data.DataStore.DeveloperProducts)
local UpgradesData = require(Data.Upgrades.Upgrades)

local module = {}

module.upgrades = {
    -- ["1"] = {
    --     name = "Speed",
    --     viewName = "Speed Increase",
    --     thumbnail = "rbxassetid://103967382468324",
    --     upgrade = "Speed",
    --     devId = "11",
    -- },
}

for id, uiData in pairs(module.upgrades) do
    local devData = DeveloperProducts.idData[uiData.devId]
    uiData.productId = devData.productId
    uiData.upgradeValue = devData.idxStep * UpgradesData.upgrades[uiData.name].increase
    uiData.LayoutOrder = tonumber(id)
end

return module