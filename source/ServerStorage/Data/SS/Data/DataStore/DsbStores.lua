local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Mts = Mod:find({"Table", "Mts"})
local Cronos = Mod:find({"Cronos", "Cronos"})

local Data = script:FindFirstAncestor("Data")
local ScoresData = require(Data.Scores.Scores)
local SpinWheelData = require(Data.SpinWheel.SpinWheel)
local Upgrades = require(Data.Upgrades.Upgrades)
local SettingsData = require(Data.Settings.Settings)


local module = {
    schemaVersion = 1
}

module.names = {
    Bases = "Bases",
    Boosts = "Boosts",
    -- Acc = "Acc", -- Accessories
    Backpack = "Backpack",
    Collectables = "Collectables",
    Chests = "Chests",
    CIndex = "CIndex", --CollectablesIndex
    ProdOffers = "ProdOffers", -- Products Offers for Robux
    Money_1 = "Money_1",
    Rebirth = "Rebirth",
    Items = "Items",
    SpinWheels = "SpinWheels",
    Tutorials = "Tutorials",
    Upgrades = "Upgrades",
    -----------
    Ban = "Ban",
    Badges = "Badges",
    Datetime = "Datetime", -- Protected
    DevPurchases = "DevPurchases",
    Sub = "Sub",
    GamePasses = "GamePasses",
    ICoins = "ICoins", -- Internal coins for dev purchases.
    RobuxStats = "RobuxStats",
    Scores = "Scores",
    SocialRewards = "SocialRewards",
    Schema = "Schema",
    Server = "Server", -- Protected
    SinglePurchases = "SinglePurchases",
    TestMoney = "TestMoney",
    Time = "Time",
    Settings = "Settings",
}
module.names = Mts.makeEnum("DsbNames", module.names)

module.default = {
    CIndex = {
        Pets = {

        },
    },
    Bases = {
        pool = {
            
        },
        poolOff = {
            
        },
        numPos = 10,
        baseUpgrade = "1",
    },
    Items = {
        st = {},
    },
    -- Items = {
    --     st = {
    --         -- [toolAId] = {qty =}
    --     },
    -- },
    Backpack = {
        nextId = "1",
        st = {
            -- ["0"] = {
            --     _t = ToolsTypes.nameData.BasicTool.id,
            --     tId = "1",
            --     lo = 0,
            -- },
        },
    },
    Boosts = {
        st = {},
    },
    Collectables = {
        nextCollId = "0",
        st = {
            -- [posId] = {assetId, mutators}
        },
    },
    Chests = {},
    -- Acc = {
    --     eq = nil,
    --     st = {},
    -- },
    ProdOffers = {
        run = {}, -- running offers
        f = {}, -- finished (can't buy finished offers)
    },
    Money_1 = {
        current = 1e3,
    },
    Rebirth = {
        cur = 0,
    },
    SpinWheels = {
        st = {},
    },
    Tutorials = {
        f = {},
    },
    Upgrades = {
        ups = {
            Speed = Upgrades.upgrades.Speed.baseValue,
        },
    },
    -----------------------
    Ban = {

    },
    Badges = {},
    Datetime = {ls=DateTime.fromUnixTimestamp(Cronos:getTime()):ToIsoDate()}, --lastSave
    DevPurchases = {
        newestIdx = 1,
        cache = {}
    },
    Sub = {
        st = {},
    },
    GamePasses = {
        st = {},
    },
    ICoins = {

    },
    RobuxStats = {
        total = 0,
        totalGp = 0,
        totalDevP = 0,
    },
    Scores = {},
    Schema = {
        ver = module.schemaVersion,
        cts = {},
    },
    Server = {
        ver="0.0.0", -- Version
        lockId = game.JobId,
        lockTimeout = nil,
        -- Automatic set
        placeVersion = {
            current =  nil,
            previous = nil,
        },
    },
    SinglePurchases = {},
    SocialRewards = {
        codes = {},
    },
    TestMoney = {
        current=0
    },
    Time = {
        -- Keep track of duration limited events, gamePasses and etc.
    },
    Settings = {
        config = {
            Music = true,
            HideOtherPets = false,
            HideAllPets = false,
        },
    },
}

module.default = Mts.makeEnum("DsbDefaultValues", module.default)

for scoreType in pairs(ScoresData.scoreTypes) do
    for timeType in pairs(ScoresData.timeTypes) do
        module.default.Scores[scoreType] = {}
        module.default.Scores[scoreType][timeType] = 0
    end
end

for id in pairs(SpinWheelData.idData) do
    module.default.SpinWheels.st[id] = {
        spins = 0,
        tSpinsBeforeT1 = 0, -- total Spins Before t1
        t1 = nil,
    }
end

return module