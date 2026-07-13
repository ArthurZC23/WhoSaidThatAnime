local RunService = game:GetService("RunService")

local Data = script:FindFirstAncestor("Data")
local S = require(Data.Strings.Strings)

local module = {}

module.MAX_LEVEL = 100
module.MAX_LEVEL_MULTIPLIER = 2

module.sources = {
    [S.Money_2] = 10,
    -- [S.PointsTool] = 10
}

-- if RunService:IsStudio() then
--     module.sources[S.PointsTool] = 100
-- end

return module