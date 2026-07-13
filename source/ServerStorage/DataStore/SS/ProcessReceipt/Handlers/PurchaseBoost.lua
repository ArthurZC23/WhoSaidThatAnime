local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local module = {}

function module.handler(_, _, playerState, productData)
    do
        local action = {
            name=productData.actionName,
            value = productData.value,
            isPercentage = productData.isPercentage,
        }
        playerState:set(S.Session, "Boosts", action)
    end
end

return module