local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local module = {}

function module.handler(_, _, playerState, productData)
        local playerUpgrades = playerState:get(S.Stores, "Upgrades")
        local upgradeName = productData.upgrade
        local current = playerUpgrades.ups[upgradeName]
        local newValue = current + productData.value
    do
        local action = {
            name=productData.action,
            value=newValue,
            ux = true,
        }
        playerState:set(S.Stores, "Upgrades", action)
    end
end

return module