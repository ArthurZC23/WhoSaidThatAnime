local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local Multipliers = Data.Hamilton.Multipliers
local S = Data.Strings.Strings

local PetBoost = require(ReplicatedStorage.Shared.GameGenre.Pets.PetBoost)

local function applyAction(playerState, multipliers)
    -- print("Multipliers")
    -- print("Points: ", multipliers.Points)
    -- print("Money1: ", multipliers.Money1)
    for _, moneyType in ipairs({"Money_2"}) do
        -- print(("%s: %s"):format(moneyType, multipliers[moneyType]))
        -- do
        --     local newAction = {
        --         name = "updateMultiplier",
        --         value = multipliers[moneyType],
        --         multiplier = Multipliers.names[S[("Pets%s"):format(moneyType)]]
        --     }
        --     playerState:set("Session", "Multipliers", newAction)
        -- end
        playerState.player:SetAttribute("petAddBoost", multipliers[moneyType])
    end
end

local module = {}

function module.update(playerState)
    local maid = Maid.new()

    -- local function _updateMultipliers(state)
    --     local multipliers = {
    --         -- Money_2 = 1,
    --         Money_2 = 0,
    --     }
    --     for petId in pairs(state.eq) do
    --         local petData = state.st[petId]
    --         local boosts = PetBoost.getTotalBoost(petData)
    --         local money2Multiplier = boosts["Money_2"]["val"]
    --         -- multipliers.Money_2 = multipliers.Money_2 + (money2Multiplier - 1)
    --         multipliers.Money_2 = multipliers.Money_2 + (money2Multiplier)
    --     end
    --     applyAction(playerState, multipliers)
    -- end

    -- maid:Add2(playerState:getEvent("Stores", "Pets", "unequipAllPets"):Connect(function(state, action)
    --     _updateMultipliers(state)
    -- end))
    -- maid:Add2(playerState:getEvent("Stores", "Pets", "unequipPet"):Connect(function(state, action)
    --     _updateMultipliers(state)
    -- end))
    -- maid:Add2(playerState:getEvent("Stores", "Pets", "equipPet"):Connect(function(state, action)
    --     _updateMultipliers(state)
    -- end))
    -- -- Call this for every addXp or setXp would be bad.
    -- maid:Add2(playerState:getEvent("Session", "Pets", "setLevel"):Connect(function(state, action)
    --     local storeState = playerState:get("Stores", "Pets")
    --     _updateMultipliers(storeState)
    -- end))
    -- _updateMultipliers(playerState:get("Stores", "Pets"))

    return maid
end

return module