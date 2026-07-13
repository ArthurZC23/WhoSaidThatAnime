local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local TableUtils = Mod:find({"Table", "Utils"})
local SharedSherlock = require(ReplicatedStorage.Sherlocks.Shared.SharedSherlock)
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

return function (context, player, quantity)
    WaitFor.BObj(player, "PlayerState")
    :andThen(function(playerState)
        local currentUpgrade = playerState:get(S.Stores, "Bases").baseUpgrade
        local newUpgrade = tostring(tonumber(currentUpgrade) + quantity)
        local upgradeData = Data.Bases.Bases.baseUpgrades[newUpgrade]
        if not upgradeData then return end
        local action = {
            name = "setBaseUpgrade",
            id = newUpgrade,
        }
        playerState:set(S.Stores, "Bases", action)
    end)

	return true
end