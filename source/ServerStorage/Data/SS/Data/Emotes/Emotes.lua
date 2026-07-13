local Data = script:FindFirstAncestor("Data")
local Animations = require(Data.Animations.Animations)

local module = {}

module.idData = {

}

module.nameData = {}

for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
end

return module