local module = {}

module.bars = {
    ["health"] = {
        prettyName = {
            "HP",
        },
        defaultMax = 100,
        color = Color3.fromRGB(197, 0, 0),
    },
}

module.setType = {
    immediate = "1",
    damage = "2",
    recovery = "3",
}

return module