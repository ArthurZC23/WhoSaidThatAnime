local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local TableUtils = Mod:find({"Table", "Utils"})
local RootF = script.Parent.Parent
local Rarity = require(RootF.Rarity)
local PetsEvolData = require(RootF.Evolution)

local PetModels = ReplicatedStorage.Assets.Pets

CollectionService:AddTag(script, "DataUtils")

local module = {}

function module.create(normalPets)
    local megaPets = {}
    local elemPets = {}

    for cId, cData in pairs(normalPets) do
        local newCId, newCData = module.createMegaPet(cId, cData)
        megaPets[newCId] = newCData
    end

    for cId, cData in pairs(megaPets) do
        local newCId, newCData = module.createElementalPet(cId, cData)
        elemPets[newCId] = newCData
    end

    TableUtils.complementUnrestrained(megaPets, elemPets)
    return megaPets
end

local function _calculateBoosts(baseCData, petData)
    local difficulty = baseCData.rarity.difficulty
    local increase
    if baseCData.isRobuxPet then
        increase = 10
    elseif difficulty == Rarity.difficulty.Easy then
        increase = 1
    elseif difficulty == Rarity.difficulty.Medium then
        increase = 3
    elseif difficulty == Rarity.difficulty.Hard then
        increase = 5
    end

    local currentTier = baseCData.rarity.value
    local tierValue = currentTier:match("%d+")
    local newTierKey = ("Tier%s"):format(tierValue + increase)
    local newTierValue = ("Tier %s"):format(tierValue + increase)
    petData.rarity.value = newTierValue

    local boostValue = Rarity.tierBoostsLimits[newTierKey].upper
    for boostType, boostData in pairs(petData.boosts) do
        petData.boosts[boostType] = {val=boostValue, op=boostData.op}
    end
end

function module.createMegaPet(baseCId, baseCData)
    local cId = ("%s_%s"):format(baseCId, PetsEvolData.code.MEGA)
    local petData = TableUtils.deepCopy(baseCData)
    --petData.prettyName.Text = ("MEGA %s"):format(petData.prettyName.Text)
    -- don't change thumbnail. Add circle item on view.
    _calculateBoosts(baseCData, petData)
    -- for boostType, boostData in pairs(petData.boosts) do
    --     petData.boosts[boostType] = {val=2 * boostData.val, op=boostData.op}
    -- end
    petData.evolType = PetsEvolData.evolutions.MEGA
    -- if baseCId == "52" then
    --     print("Debug: ", petData)
    -- end
    petData.basePet = baseCId
    petData.previousPet = baseCId
    return cId, petData
end

function module.createElementalPet(previousCId, previousCData)
    local baseCId = previousCId:match("(.+)_")
    local cId = ("%s_%s"):format(baseCId, PetsEvolData.code.Elemental)
    local petData = TableUtils.deepCopy(previousCData)
    _calculateBoosts(previousCData, petData)
    petData.evolType = PetsEvolData.evolutions.Elemental
    petData.basePet = baseCId
    petData.previousPet = previousCId
    return cId, petData
end

return module