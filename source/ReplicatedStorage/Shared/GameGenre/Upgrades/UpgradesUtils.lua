local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})

local module = {}

function module.getUpgradeIdx(upgradeName, currentPlayerUpgrade)
    if upgradeName == "Speed" then
        return currentPlayerUpgrade - Data.Upgrades.Upgrades.upgrades.Speed.baseValue + 1
    end
end

function module.getPrice(upgradeName, currentPlayerUpgrade)
    local idx = module.getUpgradeIdx(upgradeName, currentPlayerUpgrade)
    if upgradeName == "Speed" then
        return math.ceil(199.31796 * 1.16543^idx)
    end
end

return module