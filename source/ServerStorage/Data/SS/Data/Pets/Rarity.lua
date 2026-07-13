local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Mts = Mod:find({"Table", "Mts"})

local module = {}

module.difficulty = {
    ["Easy"]="Easy",
    ["Medium"]="Medium",
    ["Hard"]="Hard",
}
module.difficulty = Mts.makeEnum("Difficulties", module.difficulty)

module.rarity = {}
for i=1,1e2 do
    module.rarity[("Tier%s"):format(i)] = ("Tier %s"):format(i)
end

module.tierBoostsLimits = {
    ["Tier1"] = {
        lower = 1.05,
        upper = 1.24,
    },
    ["Tier2"] = {
        lower = 1.25,
        upper = 1.45,
    },
    ["Tier3"] = {
        lower = 1.50,
        upper = 1.95,
    },
    ["Tier4"] = {
        lower = 2.00,
        upper = 2.25,
    },
    ["Tier5"] = {
        lower = 2.26,
        upper = 2.55,
    },
    ["Tier6"] = {
        lower = 2.60,
        upper = 3.00,
    },
    ["Tier7"] = {
        lower = 3.1,
        upper = 4.0,
    },
    ["Tier8"] = {
        lower = 4.1,
        upper = 5,
    }
}

for i=8,1e2 do
    module.tierBoostsLimits[("Tier%s"):format(i)] = {
        lower = i - 4 + .1,
        upper = i - 4 + 1,
    }
end

module.rarity = Mts.makeEnum("PetRarities", module.rarity)

return module