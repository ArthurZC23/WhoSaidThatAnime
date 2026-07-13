local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local PetsData = Data.Pets.Pets
local Math = Mod:find({"Math", "Math"})
local TableUtils = Mod:find({"Table", "Utils"})
local PetLevel = require(ReplicatedStorage.Shared.GameGenre.Pets.PetLevel)

local module = {}

function module.getTotalBoost(petData)
    local cId = petData.cId
    local petCData = PetsData.idData[cId]
    local boosts = TableUtils.deepCopy(petCData.boosts)
    -- local petLevel = PetLevel.computeLevel(petData.xp, petCData.rarity.difficulty, petCData.evolType)
    -- for _, boostData in pairs(boosts) do
    --     boostData.val = Math.roundOff(PetLevel.computeLevelMultiplier(petLevel) * boostData.val, 3)
    -- end
    return boosts
end



return module