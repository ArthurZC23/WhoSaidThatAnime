local Data = script:FindFirstAncestor("Data")
local S = require(Data.Strings.Strings)

local module = {
    [S.Robux] = {
        prettyName = "Robux",
        thumbnail = "rbxassetid://8851226606",
        color = Color3.fromRGB(255, 255, 255),
        LayoutOrder = 1e3,
    },
    [S.Money_1] = {
        prettyName = "Money",
        thumbnail = "rbxassetid://15305853857",
        color = Color3.fromRGB(37, 218, 1),
        LayoutOrder = 1,
    },
    [S.Money_2] = {
        prettyName = "Wins",
        thumbnail = "rbxassetid://114901205252178",
        color = Color3.fromRGB(255, 238, 0),
        LayoutOrder = 1,
    },
    [S.Money_3] = {
        prettyName = "Gems",
        prettyNameSingular = "Gem",
        thumbnail = "rbxassetid://101401405480282",
        color = Color3.fromRGB(0, 238, 255),
        LayoutOrder = 1,
    },
}



return module