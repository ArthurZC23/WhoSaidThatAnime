local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local TableUtils = Mod:find({"Table", "Utils"})

local Data = script:FindFirstAncestor("Data")
local GpData = require(Data.GamePasses.GamePasses)
local S = require(Data.Strings.Strings)

local module = {}

local protoProps = {
    LightEmission = 1,
    LightInfluence = 0,
    FaceCamera = true,
    Lifetime = 1,
}

module.idData = {
    -- ["1"] = {
    --     name = "White",
    --     prettyName = "White",
    --     trailProps = {
    --         Color = ColorSequence.new({
    --             ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    --             ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
    --         })
    --     },
    --     reward = {
    --         _type = "Money",
    --         moneyType = "Money_1",
    --         price = 1,
    --     },
    --     ui = {
    --         color = Color3.fromRGB(255, 255, 255),
    --     },
    -- },
}

for id, data in pairs(module.idData) do
    TableUtils.setProto(data.trailProps, protoProps)
    if not data.ui.LayoutOrder then
        data.ui.LayoutOrder = tonumber(id)
    end
end

return module