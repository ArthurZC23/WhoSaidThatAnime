local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)

local Data = script:FindFirstAncestor("Data")
local S = require(Data.Strings.Strings)

local module = {}

module.idData = {
    -- ["-1"] = {
    --     productId = "3486062263",
    --     name = "BigMoney",
    --     handler = "PurchaseBigMoney",
    --     _type = "BigMoney",
    --     moneyType = "BigMoney",
    -- },
    -- ["1"] = {
    --     productId = "3480366914",
    --     name = "Money_1Pack_1",
    --     handler = "PurchaseMoney_1",
    --     baseValue = 2.5e3,
    --     _type = "Money_1Pack",
    --     moneyType = "Money_1",
    -- },
    -- ["2"] = {
    --     productId = "3480366990",
    --     name = "Money_1Pack_2",
    --     handler = "PurchaseMoney_1",
    --     baseValue = 5e3,
    --     _type = "Money_1Pack",
    --     moneyType = "Money_1",
    -- },
    -- ["3"] = {
    --     productId = "3480367152",
    --     name = "Money_1Pack_3",
    --     handler = "PurchaseMoney_1",
    --     baseValue = 10e3,
    --     _type = "Money_1Pack",
    --     moneyType = "Money_1",
    -- },
    -- ["4"] = {
    --     productId = "3480367593",
    --     name = "Money_1Pack_4",
    --     handler = "PurchaseMoney_1",
    --     baseValue = 20e3,
    --     _type = "Money_1Pack",
    --     moneyType = "Money_1",
    -- },
    -- ["5"] = {
    --     productId = "3480367692",
    --     name = "Money_1Pack_5",
    --     handler = "PurchaseMoney_1",
    --     baseValue = 50e3,
    --     _type = "Money_1Pack",
    --     moneyType = "Money_1",
    -- },
    -- ["6"] = {
    --     productId = "3480367847",
    --     name = "Money_1Pack_6",
    --     handler = "PurchaseMoney_1",
    --     baseValue = 100e3,
    --     _type = "Money_1Pack",
    --     moneyType = "Money_1",
    -- },

    ["10"] = {
        productId = "3518157651",
        name = "SpeedUpgrade_1",
        handler = "PurchaseUpgrade",
        upgrade = "Speed",
        action = "setSpeed",
        idx = 1,
        value = 10,
        _type = "SpeedUpgrade",
    },
    ["11"] = {
        productId = "3518157744",
        name = "SpeedUpgrade_2",
        handler = "PurchaseUpgrade",
        upgrade = "Speed",
        action = "setSpeed",
        idx = 2,
        value = 10,
        _type = "SpeedUpgrade",
    },
    ["12"] = {
        productId = "3518157862",
        name = "SpeedUpgrade_3",
        handler = "PurchaseUpgrade",
        upgrade = "Speed",
        action = "setSpeed",
        idx = 3,
        value = 10,
        _type = "SpeedUpgrade",
    },
    ["13"] = {
        productId = "3518157996",
        name = "SpeedUpgrade_4",
        handler = "PurchaseUpgrade",
        upgrade = "Speed",
        action = "setSpeed",
        idx = 4,
        value = 10,
        _type = "SpeedUpgrade",
    },
    ["14"] = {
        productId = "3518158136",
        name = "SpeedUpgrade_5",
        handler = "PurchaseUpgrade",
        upgrade = "Speed",
        action = "setSpeed",
        idx = 5,
        value = 10,
        _type = "SpeedUpgrade",
    },
    ["15"] = {
        productId = "3518158269",
        name = "SpeedUpgrade_6",
        handler = "PurchaseUpgrade",
        upgrade = "Speed",
        action = "setSpeed",
        idx = 6,
        value = 10,
        _type = "SpeedUpgrade",
    },
    ["16"] = {
        productId = "3518158368",
        name = "SpeedUpgrade_7",
        handler = "PurchaseUpgrade",
        upgrade = "Speed",
        action = "setSpeed",
        idx = 7,
        value = 10,
        _type = "SpeedUpgrade",
    },
}

local spinWData = {
    -- ["SpinWheel_1FirstOfDay"] = {
    --     -- first of the day
    --     spinWId = "1",
    --     value = 1,
    --     devId = "200",
    --     productId = "",
    -- },
    -- ["SpinWheel_1Pack1"] = {
    --     spinWId = "1",
    --     value = 1,
    --     devId = "201",
    --     productId = "3494305729",
    -- },
    -- ["SpinWheel_1Pack2"] = {
    --     spinWId = "1",
    --     value = 5,
    --     devId = "202",
    --     productId = "3494306257",
    -- },
    -- ["SpinWheel_1Pack3"] = {
    --     spinWId = "1",
    --     value = 10,
    --     devId = "203",
    --     productId = "3494306661",
    -- },
}

for name, data in pairs(spinWData) do
    data.name = name
    data.handler = "PurchaseWheelSpins"
    module.idData[data.devId] = data
    data.devId = nil
    data._type = "SpinWheel"
end

module.nameData = {}
module.productIdData = {}

for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
    module.productIdData[data.productId] = data
end

return module