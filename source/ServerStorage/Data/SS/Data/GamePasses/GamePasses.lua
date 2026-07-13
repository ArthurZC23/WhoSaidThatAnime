local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")

local Data = script:FindFirstAncestor("Data")
local S = require(Data.Strings.Strings)
local StudioData = require(Data.Engine.Engine)
local MoneyData = require(Data.Money.Money)

local module = {}

module.data = {
    {
        name=S.VipGp,
        prettyName = "VIP",
        gpBlockColor = Color3.fromRGB(0, 200, 0),
        blockTextColor = Color3.fromRGB(0, 200, 0),
        id="1675726965",
        mockId = ""
    },
}
local function createMappings()
    module.nameToData = {}
    module.idToData = {}
    if RunService:IsStudio() and game.PlaceId == 0 and StudioData.gps.useMockGps then
        warn("Using mockId for Gps.")
    end
    for _, data in pairs(module.data) do
        if RunService:IsStudio() and game.PlaceId == 0 and StudioData.gps.useMockGps then
            data.id = data.mockId
        end
        data.mockId = nil
        module.nameToData[data.name] = data
        module.idToData[data.id] = data
    end
end
createMappings()

return module