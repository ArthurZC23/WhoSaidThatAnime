 local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local PetXpData = Data.Pets.Xp

local module = {}

do
    local rarityFactor = {
        Easy = 1,
        Medium = 2,
        Hard = 4,
    }
    local evolFactor = {
        Normal = 1,
        MEGA = 2,
        Elemental = 4,
    }

    local a = 10
    local T_1 = 10
    local T_max = 30 * 60 -- in seconds
    local Lmax = PetXpData.MAX_LEVEL

    function module.computeLevel(xp, rarity, evol)
        return 1
        -- local timeFactor = rarityFactor[rarity] * evolFactor[evol]
        -- local tmax = timeFactor * T_max
        -- local t1 = timeFactor * T_1
        -- local alpha = ((tmax/Lmax) - t1) / (Lmax - 1)
        -- local beta = t1 - alpha
        -- local delta =  math.sqrt((beta ^ 2) + 4 * alpha * (xp/a))
        -- local _level = (-beta + delta)/(2 * alpha)
        -- --print("_LEVEL: ", _level, math.ceil(_level))
        -- if math.abs(_level - math.ceil(_level)) < 1e-3 then _level = math.ceil(_level) end
        -- return math.min(
        --     math.floor(_level),
        --     PetXpData.MAX_LEVEL
        -- )
    end

    function module.computeXpFromLevel(lvl, rarity, evol)
        local timeFactor = rarityFactor[rarity] * evolFactor[evol]
        local tmax = timeFactor * T_max
        local t1 = timeFactor * T_1
        local alpha = ((tmax/Lmax) - t1) / (Lmax - 1)
        local beta = t1 - alpha

        return math.ceil(a * (alpha * lvl ^ 2 + beta * lvl))
    end

    --print(module.computeXpFromLevel(70, "Easy", "MEGA"))
end

function module.computeLevelMultiplier(level)
    local alpha = level/PetXpData.MAX_LEVEL
    --print("LVL MULTIPLIER: ", 1 + alpha * (PetXpData.MAX_LEVEL_MULTIPLIER - 1))
    return 1 + alpha * (PetXpData.MAX_LEVEL_MULTIPLIER - 1)
end

return module