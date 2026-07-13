local module = {}

module.maxCollectables = 30
module.baseName = "Base"

module.baseUpgrades = {
    ["1"] = {
        cumulativeRewards = {
            numPos = 10,
            baseViews = {"Floor_1"},
        },
    },
    ["2"] = {
        cumulativeRewards = {
            numPos = 1,
            baseViews = {"Floor_2"},
        },
    },
    ["12"] = {
        cumulativeRewards = {
            numPos = 1,
            baseViews = {"Floor_3"},
        },
    },
}

for i = 3, 11 do
    module.baseUpgrades[tostring(i)] = {
        cumulativeRewards = {
            numPos = 1,
        },
    }
end
for i = 13, 21 do
    module.baseUpgrades[tostring(i)] = {
        cumulativeRewards = {
            numPos = 1,
        },
    }
end

return module