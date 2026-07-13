local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Mts = Mod:find({"Table", "Mts"})

local module = {}

module.evolutions = {
    ["Normal"] = "Normal",
    ["MEGA"] = "MEGA",
    ["Elemental"] = "Elemental",
}
module.evolutions = Mts.makeEnum("Evolutions", module.evolutions)

module.requirements = {
    ["MEGA"] = 10,
    ["Elemental"] = 10,
}
module.requirements = Mts.makeEnum("EvolutionsRequirements", module.requirements)

module.sequence = {
    ["Normal"]="MEGA",
    ["MEGA"]="Elemental",
}

module.code = {
    ["Normal"]="1",
    ["MEGA"]="2",
    ["Elemental"]="3",
}

module.elements = {
    ["1"] = {
        prettyName = {
            Text = "Fire",
        },
        color = {
            main = Color3.fromRGB(255, 0, 0),
        },
    },
    ["2"] = {
        prettyName = {
            Text = "Ice",
        },
        color = {
            main = Color3.fromRGB(198,239,255),
        },
    },
    ["3"] = {
        prettyName = {
            Text = "Lightning",
        },
        color = {
            main = Color3.fromRGB(49, 55, 253),
        },
    },
    ["4"] = {
        prettyName = {
            Text = "Earth",
        },
        color = {
            main = Color3.fromRGB(80, 40, 25),
        },
    },
}

module.elementsProb = {
    ["1"] = 0.25,
    ["2"] = 0.25,
    ["3"] = 0.25,
    ["4"] = 0.25,
}

return module