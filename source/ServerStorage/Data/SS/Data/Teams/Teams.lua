local Data = script:FindFirstAncestor("Data")
local S = require(Data.Strings.Strings)

local module = {}

module.teamArray = {
    S.EngineTeam,
    S.HumanTeam,
}

return module