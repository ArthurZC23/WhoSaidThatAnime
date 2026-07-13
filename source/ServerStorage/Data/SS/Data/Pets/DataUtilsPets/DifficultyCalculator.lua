local CollectionService = game:GetService("CollectionService")

local RootF = script.Parent.Parent
local PetsEggs = require(RootF.PetsEggs)
local Rarity = require(RootF.Rarity)

CollectionService:AddTag(script, "DataUtils")

local module = {}


function module.calculate(normalPets)
    for _, eggData in pairs(PetsEggs) do
        if eggData.Price.CurrencyType == "Robux" then
            for _, cId in ipairs(eggData.Pets.cIds) do
                normalPets[cId].rarity.difficulty = Rarity.difficulty.Hard
            end
        elseif eggData.prettyName.Text == "Boss Egg" then
            for _, cId in ipairs(eggData.Pets.cIds) do
                normalPets[cId].rarity.difficulty = Rarity.difficulty.Hard
            end
        else
            for _, cId in ipairs(eggData.Pets.cIds) do
                local odds = eggData.Pets.odds[cId]
                if odds >= 1e-1 then
                    normalPets[cId].rarity.difficulty = Rarity.difficulty.Easy
                elseif odds >= 1e-2 then
                    normalPets[cId].rarity.difficulty = Rarity.difficulty.Medium
                else
                    normalPets[cId].rarity.difficulty = Rarity.difficulty.Hard
                end
                -- check if rarity is correct
                --print(normalPets[cId].viewName.Text, normalPets[cId].rarity.difficulty)
            end
        end

    end
    -- for cId, cData in pairs(normalPets) do
    --     if cData.rarity.difficulty then continue end

    -- end

end

return module