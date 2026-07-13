local module = {}

module.idData = {
    ["1"] = {
        name = "StartTutorial",
        steps = {
            ["1"] = {
                playerTags = {},
                charTags = {
                    "CharTutorialStartGoToShop",
                },
            },
            ["2"] = {
                playerTags = {},
                charTags = {
                    "CharTutorialStartBuyUpgrades",
                },
            },
            ["3"] = {
                playerTags = {},
                charTags = {
                    "CharTutorialGoToArena",
                },
            },
        },
    },
}

module.nameData = {}

for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
end

return module