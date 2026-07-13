local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Mosby = Mod:find({"Mosby", "Mosby"})

local MAX_SIZE_REFERENCE = 2

local module = {}

function module.normalize(petModel, newScale)
    newScale = newScale or MAX_SIZE_REFERENCE
    local _, size = petModel.Model:GetBoundingBox()
    local maxSize = math.max(size.X, size.Y) -- Z is not important
    local scale = newScale / maxSize
    petModel:ScaleTo(scale)
    -- Mosby.scaleModel(petModel, scale)
end

return module