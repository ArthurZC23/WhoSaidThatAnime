local Data = script:FindFirstAncestor("Data")
local Money = require(Data.Money.Money)
local S = require(Data.Strings.Strings)

local module = {}

module.idData = {
    -- ["1"] = {
    --     name = S.Gear,
    --     prettyName = "Gear",
    --     LayoutOrder = 1,
    --     guiName = "GearController",
    -- },
    -- ["2"] = {
    --     name = "GamePasses",
    --     prettyName = "GamePasses",
    --     LayoutOrder = 2,
    --     guiName = "GamePassesController",
    -- },
    ["3"] = {
        name = S.Money_1,
        prettyName = Money[S.Money_1].prettyName,
        LayoutOrder = 3,
        guiName = "Money_1Controller",
    },
}

module.nameData = {}
for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
end

return module