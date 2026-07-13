local Data = script:FindFirstAncestor("Data")
local ServerTypesData = require(Data.Game.ServerTypes)

local module = {}

module.SpawnInMap = "Arena"

local envs = {
    [ServerTypesData.sTypes.StudioNotPublished] = true,
    [ServerTypesData.sTypes.StudioPublishedPrivate] = true,
    [ServerTypesData.sTypes.StudioPublishedTest] = true,
    [ServerTypesData.sTypes.StudioPublishedProduction] = true,
}
if envs[ServerTypesData.ServerType] then
    -- module.SpawnInMap = "TestArea"
end

return module