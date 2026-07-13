local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Mts = Mod:find({"Table", "Mts"})

local stringArrays = {
    scoreTime = {
        "allTime",
    },
    commonArray = {
        "SpinWheel",
        "onlyCountWhileInGame",
        "countEvenIfOutOfTheGame",
        "StarterPack",
        "MoneyToucheable",
        "MapReward",
        "Gameplay",
        "Friends",
        "GamePasses",
        "PremiumMembership",
        "PurchaseHistory",
        "SocialRewardsCode",
        "UnitMultiplier",
        "Rebirth",
        "CoreLoop",
    },
    stateArray = {
        "Stores",
        "Session",
        "LocalSession",
    },
    moneyArray = {
        "MoneySourceAsset",
        "Robux",

        "PetsMoney_2",
        "PointsRate",
        "Points",
        "PointsPacks",
        "Money_1",
        "Money_1Packs",
        "Money_2",
        "Money_2_Packs",
        "Money_3",
        "Money_3_Packs",
        "MoneyH",
        "MoneyH_Packs",
        "MoneyHWorldBoost",
        "TimeReward",

        "AutoSell",

        "Sink",
        "Source",
        "BaseExchange",

        "Chest",

        "TimePeriod",

        "Cases",

        "Donation",

        "Idle",
    },
    boosts = {
        -- "SpeedBoost",
    },
    gpsArray = {
        "VipGp",
        "x2Money_1Gp",
        "x2HealthGp",
        "RainbowCarpetGp",
        "BasicSlapGp",
        "SpeedCoilGp",

        "Hatch3Eggs",
        "FastHatchPetEgg",
        "AutoHatchPegEgg",
    },
    scores = {
        "TimePlayed",
    },
    rarity = {
        "Common",
        "Uncommon",
        "Rare",
        "Epic",
        "Legendary",
        "Cosmic",
        "Secret",
    },
    teams = {
        "EngineTeam",
        "HumanTeam",
    },
    thisGame = {
        "Mutators",
        "NormalMutation",
        "BronzeMutation",
        "SilverMutation",
        "GoldMutation",
        "DiamondMutation",
        "DevilMutation",
        "AngelMutation",
        "LavaMutation",
        "RainbowMutation",
        "InfernoMutation",

        "Gear",

        "Steals",
    },
}

local module = {}

for _, strings in pairs(stringArrays) do
    for _, s in ipairs(strings) do
        module[s] = s
    end
end

module = Mts.makeEnum("Strings", module)

return module