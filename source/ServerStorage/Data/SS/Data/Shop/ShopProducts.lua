local Data = script:FindFirstAncestor("Data")
local DeveloperProducts = require(Data.DataStore.DeveloperProducts)

local module = {}

module.products = {}

module.products.Money_1 = {
    -- ["Money_1Pack_1"] = {
    --     thumbnail = "rbxassetid://125057578197513",
    --     LayoutOrder = 1,
    --     proto = "Small",
    -- },
    -- ["Money_1Pack_2"] = {
    --     thumbnail = "rbxassetid://125057578197513",
    --     LayoutOrder = 2,
    --     proto = "Small",
    -- },
    -- ["Money_1Pack_3"] = {
    --     thumbnail = "rbxassetid://125057578197513",
    --     LayoutOrder = 3,
    --     proto = "Small",
    -- },
    -- ["Money_1Pack_4"] = {
    --     thumbnail = "rbxassetid://125057578197513",
    --     LayoutOrder = 4,
    --     proto = "Big",
    -- },
    -- ["Money_1Pack_5"] = {
    --     thumbnail = "rbxassetid://125057578197513",
    --     LayoutOrder = 5,
    --     proto = "Big",
    -- },
    -- ["Money_1Pack_6"] = {
    --     thumbnail = "rbxassetid://125057578197513",
    --     LayoutOrder = 5,
    --     proto = "Big",
    -- },
}

for name, data in pairs(module.products.Money_1) do
    local devProductData = DeveloperProducts.nameData[name]
    data.productId = devProductData.productId
    data.baseValue = devProductData.baseValue
end

return module