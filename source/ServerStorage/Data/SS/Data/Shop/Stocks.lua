local RunService = game:GetService("RunService")

local Data = script:FindFirstAncestor("Data")
local EngineData = require(Data.Engine.Engine)
local DeveloperProducts = require(Data.DataStore.DeveloperProducts)

local module = {}

module.t00 = 1753905954

module.idData = {
    -- ["1"] = {
    --     name = "ShopMutatorItems_1",
    --     duration = 5 * 60,
    --     assetDataScope = MutatorItemsData,
    --     assets = {
    --         ["1"] = {
    --             price = 10.0e3,
    --             alwaysInStock = true,
    --             -- odds = 0.7,
    --             qty = {
    --                 _type = "uniform",
    --                 min = 1,
    --                 max = 4,
    --             },
    -- --             qty = {
    -- --                 _type = "oneValue",
    -- --                 value = 1,
    -- --             },
    --             ui = {
    --                 LayoutOrder = 1,
    --             },
    --         },
    --         ["2"] = {
    --             price = 25.0e3,
    --             alwaysInStock = true,
    --             -- odds = 0.9,
    --             qty = {
    --                 _type = "uniform",
    --                 min = 1,
    --                 max = 3,
    --             },
    -- --             qty = {
    -- --                 _type = "oneValue",
    -- --                 value = 1,
    -- --             },
    --             ui = {
    --                 LayoutOrder = 2,
    --             },
    --         },
    --         ["3"] = {
    --             price = 50.0e3,
    --             odds = 0.75,
    --             alwaysInStock = true,
    --             qty = {
    --                 _type = "uniform",
    --                 min = 1,
    --                 max = 3,
    --             },
    --             ui = {
    --                 LayoutOrder = 3,
    --             },
    --         },
    --         ["4"] = {
    --             price = 100e3,
    --             odds = 0.5,
    --             qty = {
    --                 _type = "oneValue",
    --                 value = 1,
    --             },
    --             ui = {
    --                 LayoutOrder = 4
    --             },
    --         },
    --         ["5"] = {
    --             price = 500e3,
    --             odds = 0.25,
    --             qty = {
    --                 _type = "oneValue",
    --                 value = 1,
    --             },
    --             ui = {
    --                 LayoutOrder = 5
    --             },
    --         },
    --         ["6"] = {
    --             price = 1e6,
    --             odds = 0.1,
    --             qty = {
    --                 _type = "oneValue",
    --                 value = 1,
    --             },
    --             ui = {
    --                 LayoutOrder = 6
    --             },
    --         },
    --     },
    -- },
}

module.nameData = {}

for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
end

-- for assetId, shopData in pairs(module.nameData["ShopMutatorItems_1"].assets) do
--     local devData = DeveloperProducts.nameData[("MutatorItem_%s"):format(assetId)]
--     shopData.priceRobux = devData.priceRobux
--     shopData.productId = devData.productId
--     if EngineData.gameConfig.crateAlwaysInStock then
--         shopData.alwaysInStock = true
--         shopData.odds = nil
--     end
-- end

-- if EngineData.gameConfig.stocksDuration then
--     for id, data in pairs(module.idData ) do
--         data.duration = EngineData.gameConfig.stocksDuration
--     end
-- end

return module