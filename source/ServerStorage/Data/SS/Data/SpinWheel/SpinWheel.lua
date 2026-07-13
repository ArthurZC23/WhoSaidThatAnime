local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Data = script:FindFirstAncestor("Data")
local TimeUnits = require(Data.Date.TimeUnits)
local S = require(Data.Strings.Strings)
local BoostsData = require(Data.Boosts.Boosts)
local MoneyData = require(Data.Money.Money)

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})

local module = {}

--[[
    Multiple prizes in the handler.
    Thumbnail and viewName should give an overview of all of them at once.
    This is a flexible schema that allow wheels with different number of prizes. Only need
    the segment image to build the wheel gui.
]]--

module.idData = {
    ["1"] = {
        freeSpins = 1,
        name = "SpinWheel_1",
        cooldown = 1 * TimeUnits.hour,
        rewards = {
            ["1"] = {
                thumbnail = "rbxassetid://83875506476449",
                viewName = ("%s %s"):format(NumberFormatter.numberToEng(1e3), MoneyData[S.Money_1].prettyName),
                wheelColor = Color3.fromRGB(30, 162, 15),
                handlers = {
                    {
                        handler = "giveMoney",
                        moneyType = S.Money_1,
                        baseValue = 1e3,
                        sourceType = S.SpinWheel,
                    },
                },
            },
            ["2"] = {
                thumbnail = "rbxassetid://83875506476449",
                viewName = ("%s %s"):format(NumberFormatter.numberToEng(2e3), MoneyData[S.Money_1].prettyName),
                wheelColor = Color3.fromRGB(30, 162, 15),
                handlers = {
                    {
                        handler = "giveMoney",
                        moneyType = S.Money_1,
                        baseValue = 2e3,
                        sourceType = S.SpinWheel,
                    },
                },
            },
            ["3"] = {
                thumbnail = "rbxassetid://76357989310004",
                wheelColor = Color3.fromRGB(255, 227, 89),
                viewName = ("2 Spins"):format(),
                handlers = {
                    {
                        handler = "giveSpins",
                        assetId = "1",
                        value = 2,
                    },
                },
            },
            ["4"] = {
                thumbnail = "rbxassetid://83875506476449",
                viewName = ("%s %s"):format(NumberFormatter.numberToEng(5e3), MoneyData[S.Money_1].prettyName),
                wheelColor = Color3.fromRGB(30, 162, 15),
                handlers = {
                    {
                        handler = "giveMoney",
                        moneyType = S.Money_1,
                        baseValue = 5e3,
                        sourceType = S.SpinWheel,
                    },
                },
            },
            ["5"] = {
                thumbnail = "rbxassetid://127763535597908",
                viewName = ("2 Troll Fling"):format(),
                wheelColor = Color3.fromRGB(255, 0, 0),
                handlers = {
                    {
                        handler = "giveTroll",
                        trolls = {
                            ["TrollFling"] = 2,
                        },
                    },
                },
            },
            ["6"] = {
                thumbnail = "rbxassetid://76357989310004",
                viewName = ("4 Spins"):format(),
                wheelColor = Color3.fromRGB(255, 227, 89),
                handlers = {
                    {
                        handler = "giveSpins",
                        assetId = "1",
                        value = 4,
                    },
                },
            },
            ["7"] = {
                thumbnail = "rbxassetid://108895111607035",
                viewName = ("Flash 100!"):format(),
                wheelColor = Color3.fromRGB(18, 230, 255),
                handlers = {
                    {
                        handler = "giveTool",
                        toolName = "FlashSpeed100",
                        toolType = "BasicTools",
                        actionData = {duration = 45},
                    },
                },
            },
            ["8"] = {
                thumbnail = "rbxassetid://6685336961",
                viewName = ("Cerberus!"):format(),
                wheelColor = Color3.fromRGB(255, 255, 255),
                rainbow = true,
                assetId = "33",
                assetType = "Pet",
                handlers = {
                    {
                        handler = "givePet",
                        assetId = "33",
                        viewName = "Cerberus",
                    }
                },
            },
        },
        odds = {
            ["1"] = (28 - 0.1) * 1e-2,
            ["2"] = 23e-2,
            ["3"] = 20e-2,
            ["4"] = 15e-2,
            ["5"] = 8e-2,
            ["6"] = 5e-2,
            ["7"] = 1e-2,
            ["8"] = 0.1e-2,
        },
        oddsView = {
            ["1"] = "28%",
            ["2"] = "23%",
            ["3"] = "20%",
            ["4"] = "15%",
            ["5"] = "8%",
            ["6"] = "5%",
            ["7"] = "1%",
            ["8"] = "0.1%",
        },
        gui = {
            tabs = {
                ["SpinWheel_1"] = {
                    name = "SpinWheel_1",
                    guiName = "SpinWheel_1Controller",
                },
                ["SpinWheel_1Details"] = {
                    name = "SpinWheel_1Details",
                    guiName = "SpinWheel_1DetailsController",
                },
                ["SpinWheel_1Odds"] = {
                    name = "SpinWheel_1Odds",
                    guiName = "SpinWheel_1OddsController",
                },
            },
        },
    }
}

module.nameData = {}

for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
end

if RunService:IsStudio() then
    module.idData["1"].cooldown = 9
    module.idData["1"].odds = {
        ["1"] = 0,
        ["2"] = 0,
        ["3"] = 0,
        ["4"] = 0,
        ["5"] = 0,
        ["6"] = 0,
        ["7"] = 0,
        ["8"] = 1,
    }
end

return module