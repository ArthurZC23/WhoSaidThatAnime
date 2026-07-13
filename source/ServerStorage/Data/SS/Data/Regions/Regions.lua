local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Mts = Mod:find({"Table", "Mts"})

for _, region in ipairs(CollectionService:GetTagged("Region")) do
    region.CanCollide = false
    region.Transparency = 1
    if region:GetAttribute("regionEditModeOffset") ~= nil then
        region.Position = region.Position - region:GetAttribute("regionEditModeOffset")
    end
end

local module = {
    raycast = {
        frameRate = 30,
    },
    pooling = {
        cooldown = 0.5,
    },
}

module.raycast.period = 1 / module.raycast.frameRate

module.regions = {
    ["RegionNil"]="RegionNil",
    ["RegionLobby"]="RegionLobby",
    ["RegionCommon"]="RegionCommon",
    ["RegionUncommon"]="RegionUncommon",
    ["RegionRare"]="RegionRare",
    ["RegionEpic"]="RegionEpic",
    ["RegionLegendary"]="RegionLegendary",
    ["RegionCosmic"]="RegionCosmic",
    ["RegionSecret"]="RegionSecret",
}
module.regions = Mts.makeEnum("Regions", module.regions)

module.regionsData = {
    ["RegionNil"] = {},
    ["RegionLobby"]={},
    ["RegionCommon"]={},
    ["RegionUncommon"]={},
    ["RegionRare"]={},
    ["RegionEpic"]={},
    ["RegionLegendary"]={},
    ["RegionCosmic"]={},
    ["RegionSecret"]={},
}

-- add and remove at the same time
module.regionsEvents = {
    ["RegionNil"] = {},
    ["RegionLobby"]={},
    ["RegionCommon"]={},
    ["RegionUncommon"]={},
    ["RegionRare"]={},
    ["RegionEpic"]={},
    ["RegionLegendary"]={},
    ["RegionCosmic"]={},
    ["RegionSecret"]={},
}

module.addRegionsEvents = {
    ["RegionNil"] = {
        ["SetRegionView"] = {
            Text = "",
        },
    },
    ["RegionLobby"]={
        ["SetRegionView"] = {
            Text = "",
        },
        ["InLobby"] = {

        },
    },
    ["RegionCommon"]={
        ["SetRegionView"] = {
            Text = "Common Area",
        },
    },
    ["RegionUncommon"]={
        ["SetRegionView"] = {
            Text = "Uncommon Area",
        },
    },
    ["RegionRare"]={
        ["SetRegionView"] = {
            Text = "Rare Area",
        },
    },
    ["RegionEpic"]={
        ["SetRegionView"] = {
            Text = "Epic Area",
        },
    },
    ["RegionLegendary"]={
        ["SetRegionView"] = {
            Text = "Legendary Area",
        },
    },
    ["RegionCosmic"]={
        ["SetRegionView"] = {
            Text = "Cosmic Area",
        },
    },
    ["RegionSecret"]={
        ["SetRegionView"] = {
            Text = "Secret Area",
        },
    },
}

module.removeRegionsEvents = {
    ["RegionNil"] = {},
    ["RegionLobby"]={},
    ["RegionCommon"]={},
    ["RegionUncommon"]={},
    ["RegionRare"]={},
    ["RegionEpic"]={},
    ["RegionLegendary"]={},
    ["RegionCosmic"]={},
    ["RegionSecret"]={},
}

-- module.regionToCode = {
--     [module.regions["RegionNil"]] = "1",
-- }

-- module.codeToRegion = {}
-- for regionName, code  in pairs(module.regionToCode) do
--     module.codeToRegion[code] = regionName
-- end

return module