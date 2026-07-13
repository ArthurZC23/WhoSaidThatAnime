local module = {}

module.upgrades = {
    ["Speed"] = {
        baseValue = 18,
        robuxUpgradeIncrease = 10,
        robuxPriceData = {
            {
                speed = 30,
                devProductName = "SpeedUpgrade_1",
            },
            {
                speed = 50,
                devProductName = "SpeedUpgrade_2",
            },
            {
                speed = 70,
                devProductName = "SpeedUpgrade_3",
            },
            {
                speed = 90,
                devProductName = "SpeedUpgrade_4",
            },
            {
                speed = 110,
                devProductName = "SpeedUpgrade_5",
            },
            {
                speed = 130,
                devProductName = "SpeedUpgrade_6",
            },
            {
                speed = math.huge,
                devProductName = "SpeedUpgrade_7",
            },
        },
    },
}

return module