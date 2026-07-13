local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Data = script:FindFirstAncestor("Data")
local S = require(Data.Strings.Strings)

local RootF = script:FindFirstAncestor("Pets")
local Evolution = require(RootF.Evolution)

local module = {}

module.idData = {
    ["23"] = {
        name = "Tafarium",
        viewName = {
            Text="Tafarium"
        },
        modelFolder = "3",
        thumbnail = {
            Image ="rbxassetid://6669613008",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=0.7},
        },
        rarity = S.Common,
        AnimationType = "Spinner",
        sort = {
            offset = 23,
        },
        limited = true,
    },
    ["22"] = {
        name = "Taurus",
        viewName = {
            Text="Taurus"
        },
        modelFolder = "3",
        radiusFactor = 1.75,
        thumbnail = {
            Image ="rbxassetid://6670454791",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=9},
        },
        rarity = S.Common,
        AnimationType = "Terrestrial",
        sort = {
            offset = 22,
        },
    },
    ["21"] = {
        name = "Tiger",
        viewName = {
            Text="Tiger"
        },
        modelFolder = "3",
        thumbnail = {
            Image ="rbxassetid://6669613450",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=0.7},
        },
        rarity = S.Common,
        
        AnimationType = "Terrestrial",
        sort = {
            offset = 21,
        },
    },
    ["20"] = {
        name = "Cowy",
        viewName = {
            Text="Cowy"
        },
        modelFolder = "3",
        thumbnail = {
            Image ="rbxassetid://6669611319",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=1.2},
        },
        rarity = S.Common,
        
        AnimationType = "Terrestrial",
        sort = {
            offset = 20,
        },
    },
    ["19"] = {
        name = "Bully",
        viewName = {
            Text="Bully"
        },
        modelFolder = "3",
        thumbnail = {
            Image ="rbxassetid://6670455087",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=1.1},
        },
        rarity = S.Common,
        
        AnimationType = "Terrestrial",
        sort = {
            offset = 19,
        },
    },
    ["18"] = {
        name = "Swany",
        viewName = {
            Text="Swany"
        },
        modelFolder = "3",
        thumbnail = {
            Image ="rbxassetid://6669612206",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=0.7},
        },
        rarity = S.Common,
        
        AnimationType = "Flying",
        sort = {
            offset = 18,
        },
    },
    ["17"] = {
        name = "Sheepy",
        viewName = {
            Text="Sheepy"
        },
        modelFolder = "3",
        thumbnail = {
            Image ="rbxassetid://6669612005",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=1},
        },
        rarity = S.Common,
        
        AnimationType = "Terrestrial",
        sort = {
            offset = 17,
        },
    },
    ["16"] = {
        name = "Porcupiny",
        viewName = {
            Text="Porcupiny"
        },
        modelFolder = "3",
        thumbnail = {
            Image ="rbxassetid://6669611782",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=0.95},
        },
        rarity = S.Common,
        
        AnimationType = "Terrestrial",
        sort = {
            offset = 16,
        },
    },
    ["15"] = {
        name = "Goaty",
        viewName = {
            Text="Goaty"
        },
        modelFolder = "3",
        thumbnail = {
            Image ="rbxassetid://6669611550",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=0.85},
        },
        rarity = S.Common,
        
        AnimationType = "Terrestrial",
        sort = {
            offset = 15,
        },
    },

    ["61"] = {
        name = "Manny",
        viewName = {
            Text="Manny"
        },
        modelFolder = "7",
        thumbnail = {
            Image ="rbxassetid://6768021398",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=10},
        },
        rarity = S.Common,
        yOffset = 0,
        radiusFactor = 1.75,
        AnimationType = "Terrestrial",
        sort = {
            offset = 61,
        },
        -- limited = true,
    },

    ["60"] = {
        name = "Yeti",
        viewName = {
            Text="Yeti"
        },
        modelFolder = "7",
        thumbnail = {
            Image ="rbxassetid://6776554536",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=3},
        },
        rarity = S.Common,
        yOffset = 0,
        AnimationType = "Terrestrial",
        sort = {
            offset = 60,
        },
    },

    ["59"] = {
        name = "Mr. Snow",
        viewName = {
            Text="Mr. Snow"
        },
        modelFolder = "7",
        thumbnail = {
            Image ="rbxassetid://6768024533",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=2},
        },
        rarity = S.Common,
        yOffset = 0,
        AnimationType = "Terrestrial",
        sort = {
            offset = 59,
        },
    },

    ["58"] = {
        name = "Poppy",
        viewName = {
            Text="Poppy"
        },
        modelFolder = "7",
        thumbnail = {
            Image ="rbxassetid://6768024018",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=2.1},
        },
        rarity = S.Common,
        yOffset = 0,
        AnimationType = "Terrestrial",
        sort = {
            offset = 58,
        },
    },

    ["57"] = {
        name = "Sealy",
        viewName = {
            Text="Sealy"
        },
        modelFolder = "7",
        thumbnail = {
            Image ="rbxassetid://6768024295",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=1.7},
        },
        rarity = S.Common,
        yOffset = 0,
        AnimationType = "Swim",
        sort = {
            offset = 57,
        },
    },

    ["56"] = {
        name = "Walry",
        viewName = {
            Text="Walry"
        },
        modelFolder = "7",
        thumbnail = {
            Image ="rbxassetid://6768026822",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=1.6},
        },
        rarity = S.Common,
        yOffset = 0,
        AnimationType = "Swim",
        sort = {
            offset = 56,
        },
    },

    ["55"] = {
        name = "Winter Deery",
        viewName = {
            Text="Winter Deery"
        },
        modelFolder = "7",
        thumbnail = {
            Image ="rbxassetid://6768027173",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=2.2},
        },
        rarity = S.Common,
        yOffset = 0,
        AnimationType = "Terrestrial",
        sort = {
            offset = 55,
        },
    },

    ["54"] = {
        name = "Penguino",
        viewName = {
            Text="Penguino"
        },
        modelFolder = "7",
        thumbnail = {
            Image ="rbxassetid://6768021957",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=1.5},
        },
        rarity = S.Common,
        yOffset = 0,
        AnimationType = "Flying",
        sort = {
            offset = 54,
        },
    },

    ["53"] = {
        name = "4K",
        viewName = {
            Text="4K"
        },
        modelFolder = "7",
        thumbnail = {
            Image ="rbxassetid://6764661562",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=10},
        },
        rarity = S.Common,
        yOffset = 0,
        AnimationType = "Terrestrial",
        sort = {
            offset = 53,
        },
    },

    ["6"] = {
        name = "KittyKnight",
        viewName = {
            Text="Kitty Knight"
        },
        modelFolder = "1",
        radiusFactor = 1.75,
        thumbnail = {
            Image ="rbxassetid://6639951622",
        },
        boosts = {
            -- Money_1 = {op="+", stack="+", val=2},
            Money_2 = {op="+", stack="+", val=8},
        },
        rarity = S.Common,

        yOffset = -1,
        vpf = {},
        AnimationType = "Terrestrial",
        sort = {
            offset = 6,
        },
    },

    ["5"] = {
        name = "Foxy",
        viewName = {
            Text="Foxy"
        },
        modelFolder = "1",
        thumbnail = {
            Image ="rbxassetid://6639952491",
        },
        boosts = {
            -- Money_1 = {op="+", stack="+", val=1.3},
            Money_2 = {op="+", stack="+", val=1},
        },
        rarity = S.Common,
        vpf = {},
        AnimationType = "Terrestrial",
        sort = {
            offset = 5,
        },
    },

    ["4"] = {
        name = "Piggy",
        viewName = {
            Text="Piggy"
        },
        modelFolder = "1",
        thumbnail = {
            Image ="rbxassetid://6639951105",
        },
        boosts = {
            -- Money_1 = {op="+", stack="+", val=1.2},
            Money_2 = {op="+", stack="+", val=0.8},
        },
        rarity = S.Common,
        
        vpf = {},
        AnimationType = "Terrestrial",
        sort = {
            offset = 4,
        },
    },

    ["3"] = {
        name = "Bunny",
        viewName = {
            Text="Bunny"
        },
        modelFolder = "1",
        thumbnail = {
            Image ="rbxassetid://6639953368",
        },
        boosts = {
            -- Money_1 = {op="+", stack="+", val=1.14},
            Money_2 = {op="+", stack="+", val=0.7},
        },
        rarity = S.Common,
        vpf = {},
        AnimationType = "Terrestrial",
        sort = {
            offset = 3,
        },
    },

    ["2"] = {
        name = "Kitty",
        viewName = {
            Text="Kitty"
        },
        modelFolder = "1",
        thumbnail = {
            Image ="rbxassetid://6639952082",
        },
        boosts = {
            -- Money_1 = {op="+", stack="+", val=1.10},
            Money_2 = {op="+", stack="+", val=0.6},
        },
        rarity = S.Common,
        
        vpf = {},
        AnimationType = "Terrestrial",
        sort = {
            offset = 2,
        },
    },

    ["1"] = {
        name = "Doggy",
        viewName = {
            Text="Doggy"
        },
        modelFolder = "1",
        thumbnail = {
            Image ="rbxassetid://6640010313",
        },
        boosts = {
            -- Money_1 = {op="+", stack="+", val=1},
            Money_2 = {op="+", stack="+", val=0.5},
        },
        rarity = S.Common,
        vpf = {},
        AnimationType = "Terrestrial",
        sort = {
            offset = 1,
        },
    },
    ["14"] = {
        name = "SunnyWrath",
        viewName = {
            Text="Sunny Wrath"
        },
        radiusFactor = 1.75,
        isRobuxPet = true,
        modelFolder = "2",
        thumbnail = {
            Image ="rbxassetid://6652696702",
        },
        boosts = {
            -- Money_1 = {op="+", stack="+", val=1},
            Money_2 = {op="+", stack="+", val=12},
        },
        rarity = S.Common,
        vpf = {},
        AnimationType = "Flying",
        sort = {
            offset = 14,
        },
    },
    ["33"] = {
        name = "Cerberus",
        viewName = {
            Text="Cerberus"
        },
        radiusFactor = 1.75,
        isRobuxPet = true,
        modelFolder = "4",
        thumbnail = {
            Image ="rbxassetid://6685336961",
        },
        boosts = {
            Money_2 = {op="+", stack="+", val=13},
        },
        rarity = S.Common,
        vpf = {},
        AnimationType = "Terrestrial",
        sort = {
            offset = 33,
        },
    }
}

module.nameData = {}
for id, data in pairs(module.idData) do
    data.id = id
    if not data.evolType then
        data.evolType = Evolution.evolutions.Normal
    end
    data.Model = ReplicatedStorage.Assets.Pets[data.modelFolder][data.evolType][data.name]

    module.nameData[data.name] = data
end

return module