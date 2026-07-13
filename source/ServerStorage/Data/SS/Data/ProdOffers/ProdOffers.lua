local RunService = game:GetService("RunService")
local Data = script:FindFirstAncestor("Data")
local S = require(Data.Strings.Strings)

local module = {}

-- Problem with this data schema compared to EasterSeasonPass. It's a dummy giver. It gives without any proper validation.
-- Also is much more verbose than just specifying the relevant arguments and specifying a handler.

module.idData = {
    ["1"] = {
        name=S.StarterPack,
        viewName = "Starter Pack",
        duration = 5 * 60,
        durationType = S.onlyCountWhileInGame,
        view = {
            OldPrice = "199",
            rewards = {

            },
        },
        rewards = {
            ["1"] = {
                handler = "handlerGiveMoney",
                moneyType = "Money_1",
                value = 2500,
            },
            ["2"] = {
                handler = "handlerGiveTool",
                toolName = "FlashSpeed",
                toolType = "BasicTools",
                actionData = {duration = 45},

            },
            ["3"] = {
                handler = "handlerGiveTroll",
                trolls = {
                    {id = "2", qty = 1},
                    {id = "3", qty = 1},
                    {id = "4", qty = 5},
                    {id = "5", qty = 1},
                },
            },
        },
    },
}

if RunService:IsStudio() then
    -- for id, data in pairs(module.idData) do
    --     data.duration = 7
    -- end
end

module.nameData = {}
for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
end

return module