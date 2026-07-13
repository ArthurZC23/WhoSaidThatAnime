local Data = script:FindFirstAncestor("Data")
local S = require(Data.Strings.Strings)

local module = {}

module.rarityOrder = {S.Common, S.Uncommon, S.Rare, S.Epic, S.Legendary, S.Cosmic, S.Secret}

module.rarity = {
    [S.Common] = {
        tier = 1,
    },
    [S.Uncommon] = {
        tier = 2,
    },
    [S.Rare] = {
        tier = 3,
    },
    [S.Epic] = {
        tier = 4,
    },
    [S.Legendary] = {
        tier = 5,
    },
    [S.Cosmic] = {
        tier = 6,
    },
    [S.Secret] = {
        tier = 7,
    },
}

module.ui = {
    [S.Common] = {
        Text = "Common",
        color1 = Color3.fromRGB(52, 178, 3),
        color2 = Color3.fromRGB(0, 57, 26),
    },
    [S.Uncommon] = {
        Text = "Uncommon",
        color1 = Color3.fromRGB(231, 131, 0),
        color2 = Color3.fromRGB(188, 107, 0),
    },
    [S.Rare] = {
        Text = "Rare",
        color1 = Color3.fromRGB(3, 122, 226),
        color2 = Color3.fromRGB(0, 48, 88),
    },
    [S.Epic] = {
        Text = "Epic",
        color1 = Color3.fromRGB(175, 68, 229),
        color2 = Color3.fromRGB(43, 0, 65),
    },
    [S.Legendary] = {
        Text = "Legendary",
        color1 = Color3.fromRGB(255, 255, 0),
        color2 = Color3.fromRGB(95, 86, 7),
    },
    [S.Cosmic] = {
        Text = "Cosmic",
        color1 = Color3.fromRGB(204, 0, 3),
        color2 = Color3.fromRGB(75, 0, 1),
    },
    [S.Secret] = {
        Text = "Secret",
        color1 = Color3.fromRGB(0, 0, 0),
        color2 = Color3.fromRGB(72, 72, 72),
    },
}

return module