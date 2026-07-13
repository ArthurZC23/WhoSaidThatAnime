local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local TableUtils = Mod:find({"Table", "Utils"})
local Data = Mod:find({"Data", "Data"})
local PetsEvolution = Data.Pets.Evolution

local EvolutionOddsWithoutBoost = {
    Normal = 99e-2,
    MEGA = 1e-2,
}

local EvolutionOddsWithBoost = {
    Normal = 98e-2,
    MEGA = 2e-2,
}

local module = {}

function module.chanceToEvolve(cId, playerState, evolutionSampler)
    local evolutionOdds
    if RunService:IsStudio() then
        -- evolutionOdds = {
        --     Normal = 1e-2,
        --     MEGA = 99e-2,
        -- }
    end
    local boostsState = playerState:get("Stores", "Boosts")
    if boostsState.x2PetEvolutionBoost then
        evolutionOdds = EvolutionOddsWithBoost
    else
        evolutionOdds = EvolutionOddsWithoutBoost
    end

    local evolType, oddsArray = TableUtils.breakKeyValInSyncedArrays(evolutionOdds)
    -- evolSampler work
    -- do
    --     if RunService:IsStudio() then
    --         local testTable = {}
    --         for i=1,1e6 do
    --             local sampleIdx = self.entity.evolutionSampler:sampleDiscrete(oddsArray)
    --             testTable[i] = sampleIdx
    --         end
    --         local results = {}
    --         for i, idx in ipairs(testTable) do
    --             results[evolType[idx]] = (results[evolType[idx]] or 0) + 1
    --         end
    --         for key, value in pairs(results) do
    --             print(key, ("%f %%"):format(100 * (value/#testTable)))
    --         end
    --     end
    -- end
    local sampleIdx = evolutionSampler:sampleDiscrete(oddsArray)
    local evolution = evolType[sampleIdx]
    local newCId
    if evolution == PetsEvolution.evolutions.Normal then
        newCId = cId
    elseif evolution == PetsEvolution.evolutions.MEGA then
        newCId = ("%s_%s"):format(cId, PetsEvolution.code.MEGA)
    end
    return newCId
end


return module