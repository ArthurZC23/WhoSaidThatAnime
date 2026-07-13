local RunService = game:GetService("RunService")

local Data = script:FindFirstAncestor("Data")

local MoneyData = require(Data.Money.Money)
local DeveloperProducts = require(Data.DataStore.DeveloperProducts)
local S = require(Data.Strings.Strings)

local inflationFactor = 1

--local lastModel = "1"
-- I should create the formatter first (e.g. .2f, then add to the fulls string)

local module = {}

--[[Price is dynamic (take into account promotions)
Should be called only on server initialization.
Calling in real time can lead to price change during purchases. BAD IDEA.--]]
local function computePrice(basePrice)
    return inflationFactor * basePrice
end

module = {}

module["1"] = {
    prettyName = {
        Text="Basic Egg"
    },
    ModelColors = {
        PrimaryColor = Color3.fromRGB(121, 194, 216),
        SecondaryColor = Color3.fromRGB(204, 204, 204)
    },
    Price = {
        CurrencyType = "Money_2",
        Price = computePrice(1),
        thumbnail = MoneyData[S.Money_2].thumbnail,
    },
    Pets = {
        cIds = {
            "1",
            "2",
            "3",
            "4",
            "5",
            "6",
        },
        odds = {
            ["1"] = .35 - 0.1e-2,
            ["2"] = .25,
            ["3"] = .20,
            ["4"] = .15,
            ["5"] = .05,
            ["6"] = 0.1e-2,
        },
        oddsStr = {
            ["1"] = ("%s%%"):format(100 * (.35 - 0.1e-2)),
            ["2"] = "25%",
            ["3"] = "20%",
            ["4"] = "15%",
            ["5"] = "5%",
            ["6"] = ("%.2f%%"):format(100 * 0.1e-2),
        },
        oddsLucky = {
            ["1"] = .35 - 0.2e-2,
            ["6"] = 0.2e-2,
        },
        oddsStrLucky = {
            ["1"] = ("%s%%"):format(100 * (.35 - 0.2e-2)),
            ["6"] = ("%.2f%%"):format(100 * 0.2e-2),
        },
        layoutOrder = {
            ["1"] = 1,
            ["2"] = 2,
            ["3"] = 3,
            ["4"] = 4,
            ["5"] = 5,
            ["6"] = 6,
        },
    }
}

module["2"] = {
    prettyName = {
        Text="RobuxEgg2"
    },
    ModelColors = {
        PrimaryColor = Color3.fromRGB(121, 194, 216),
        SecondaryColor = Color3.fromRGB(204, 204, 204)
    },
    DevProductId = "3490949573",
    Price = {
        CurrencyType = "Robux",
        Price = 99,
        thumbnail = MoneyData[S.Robux].thumbnail,
    },
    Pets = {
        cIds = {
            "6",
        },
        odds = {
            ["6"] = 1.00,
        },
        oddsStr = {
            ["6"] = "100%",
        },
        layoutOrder = {
            ["6"] = 1,
        },
    }
}

-- module["2"] = {
--     prettyName = {
--         Text="MAD Egg"
--     },
--     ModelColors = {
--         PrimaryColor = Color3.fromRGB(213, 115, 61),
--         SecondaryColor = Color3.fromRGB(204, 204, 204)
--     },
--     Price = {
--         CurrencyType = "Money_2",
--         Price = computePrice(100),
--         thumbnail = MoneyData[S.Money_2].thumbnail,
--     },
--     Pets = {
--         cIds = {
--             "8",
--             "9",
--             "10",
--             "11",
--             "12",
--             "13",
--         },
--         odds = {
--             ["8"] = .30 - 5e-4,
--             ["9"] = .25,
--             ["10"] = .25,
--             ["11"] = .15,
--             ["12"] = .05,
--             ["13"] = 5e-4,
--         },
--         oddsStr = {
--             ["8"] = "30%",
--             ["9"] = "25%",
--             ["10"] = "25%",
--             ["11"] = "15%",
--             ["12"] = "5%",
--             ["13"] = "0.05%",
--         },
--         oddsLucky = {
--             ["8"] = .30 - 10e-4,
--             ["13"] = 10e-4,
--         },
--         oddsStrLucky = {
--             ["13"] = "0.10%",
--         },
--         layoutOrder = {
--             ["8"] = 1,
--             ["9"] = 2,
--             ["10"] = 3,
--             ["11"] = 4,
--             ["12"] = 5,
--             ["13"] = 6,
--         },
--     }
-- }

module["3"] = {
    prettyName = {
        Text="RobuxEgg1"
    },
    ModelColors = {
        PrimaryColor = Color3.fromRGB(255, 128, 0),
        SecondaryColor = Color3.fromRGB(255, 0, 0),
    },
    DevProductId = "3489417257",
    Price = {
        CurrencyType = "Robux",
        Price = 563,
        thumbnail = MoneyData[S.Robux].thumbnail,
    },
    Pets = {
        cIds = {
            "14",
        },
        odds = {
            ["14"] = 1.00,
        },
        oddsStr = {
            ["14"] = "100%",
        },
        layoutOrder = {
            ["14"] = 1,
        },
    }
}

module["4"] = {
    prettyName = {
        Text="Bully Egg"
    },
    ModelColors = {
        PrimaryColor = Color3.fromRGB(0, 32, 96),
        SecondaryColor = Color3.fromRGB(27, 42, 53)
    },
    Price = {
        CurrencyType = "Money_2",
        Price = computePrice(5),
        thumbnail = MoneyData[S.Money_2].thumbnail,
    },
    Pets = {
        cIds = {
            "15",
            "16",
            "17",
            -- "18",
            "19",
            "20",
            -- "21",
            "22",
            --"23",
        },
        odds = {
            ["15"] = .35 - 0.1e-2, -- - 4e-5,
            ["16"] = .25,
            ["17"] = .20,
            -- ["18"] = .15,
            ["19"] = .15,
            ["20"] = .05,
            -- ["21"] = 1e-2,
            ["22"] = 0.1e-2,
            --["23"] = 4e-5,
        },
        oddsStr = {
            ["15"] = ("%s%%"):format(100 * (.35 - 0.1e-2)),
            ["16"] = "25%",
            ["17"] = "20%",
            -- ["18"] = "15%",
            ["19"] = "15%",
            ["20"] = "5%",
            -- ["21"] = "0.1%",
            ["22"] = ("%s%%"):format(100 * (0.1e-2)),
            --["23"] = "0.004%",
        },
        oddsLucky = {
            ["15"] = .35 - 0.2e-2, -- - 8e-5,
            ["22"] = 0.2e-2,
            --["23"] = 8e-5,
        },
        oddsStrLucky = {
            ["15"] = ("%s%%"):format(100 * (.35 - 0.2e-2)), -- - 8e-5,
            ["22"] = ("%s%%"):format(100 * (0.2e-2)),
            --["23"] = "0.008%",
        },
        layoutOrder = {
            ["15"] = 1,
            ["16"] = 2,
            ["17"] = 3,
            -- ["18"] = 4,
            ["19"] = 5,
            ["20"] = 6,
            -- ["21"] = 7,
            ["22"] = 8,
            --["23"] = 9,
        },
    }
}

module["5"] = {
    prettyName = {
        Text="RobuxEgg3"
    },
    ModelColors = {
        PrimaryColor = Color3.fromRGB(0, 32, 96),
        SecondaryColor = Color3.fromRGB(27, 42, 53)
    },
    DevProductId = "3490949844",
    Price = {
        CurrencyType = "Robux",
        Price = 187,
        thumbnail = MoneyData[S.Robux].thumbnail,
    },
    Pets = {
        cIds = {
            "22",
        },
        odds = {
            ["22"] = 1.00,
        },
        oddsStr = {
            ["22"] = "100%",
        },
        layoutOrder = {
            ["22"] = 1,
        },
    }
}

module["8"] = {
    prettyName = {
        Text="Snow Egg"
    },
    ModelColors = {
        PrimaryColor = Color3.fromRGB(99, 95, 98),
        SecondaryColor = Color3.fromRGB(175, 221, 255)
    },
    Price = {
        notForSale = true,
        CurrencyType = "Event",
        Price = "Spawn during Giveaway Event!",
    },
    Pets = {
        cIds = {
            "54",
            -- "55",
            "56",
            "57",
            "58",
            -- "59",
            "60",
            --"61",
        },
        odds = {
            ["54"] = .35 - .1e-2, -- - 1e-5,
            -- ["55"] = .25,
            ["56"] = .25,
            ["57"] = .20,
            ["58"] = .15,
            -- ["59"] = 9e-3,
            ["60"] = .05,
            ["61"] = .1e-2,
        },
        oddsStr = {
            ["54"] = ("%.1f%%"):format(100 * (.35 - .1e-2)),
            -- ["55"] = "25%",
            ["56"] = "25%",
            ["57"] = "20%",
            ["58"] = "15%",
            -- ["59"] = "0.9%",
            ["60"] = "5%",
            ["61"] = ("%.1f%%"):format(100 * (.1e-2)),
        },
        oddsLucky = {

        },
        oddsStrLucky = {

        },
        layoutOrder = {
            ["54"] = 1,
            -- ["55"] = 2,
            ["56"] = 3,
            ["57"] = 4,
            ["58"] = 5,
            -- ["59"] = 6,
            ["60"] = 7,
            ["61"] = 8,
        },
    }
}

module["9"] = {
    prettyName = {
        Text="RobuxEgg4"
    },
    ModelColors = {
        PrimaryColor = Color3.fromRGB(99, 95, 98),
        SecondaryColor = Color3.fromRGB(175, 221, 255)
    },
    DevProductId = "3490950268",
    Price = {
        CurrencyType = "Robux",
        Price = 385,
        thumbnail = MoneyData[S.Robux].thumbnail,
    },
    Pets = {
        cIds = {
            "61",
        },
        odds = {
            ["61"] = 1.00,
        },
        oddsStr = {
            ["61"] = "100%",
        },
        layoutOrder = {
            ["61"] = 1,
        },
    }
}

-- for id, data in pairs(module) do
--     if not data.toolId then continue end
--     local pointsPerClick = PointsToolsData[data.toolId].points
--     module[id].Price.Price = computePrice(20 * pointsPerClick)
-- end

if RunService:IsStudio() then
    -- module["27"]["Pets"]["odds"]["161"] = 1/2
    -- module["27"]["Pets"]["odds"]["162"] = 1/2
end

return module