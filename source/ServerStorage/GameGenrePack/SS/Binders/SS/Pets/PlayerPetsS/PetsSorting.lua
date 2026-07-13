local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local TableUtils = Mod:find({"Table", "Utils"})

-- local PetLevel = require(ReplicatedStorage.Shared.GameGenre.Pets.PetLevel)
-- local PetBoost = require(ReplicatedStorage:WaitForChild("Pets"):WaitForChild("Shared"):WaitForChild("PetBoost"))

local PetsSorting = {}
PetsSorting.__index = PetsSorting
PetsSorting.className = "PetsSorting"
PetsSorting.TAG_NAME = PetsSorting.className

function PetsSorting.new(player)
    local self = {
        _maid = Maid.new(),
        player = player,
    }
    setmetatable(self, PetsSorting)

    if not self:getFields() then return end
    self:handlePetSorting(player)

    return self
end

warn("Fix boost")
function PetsSorting:updateSortingScores(player, petId, petData)
    --local tier = Data.Pets.Pets.idData[petId].rarity.value:match("%d+")

    -----------------------
    -- local boosts = PetBoost.getTotalBoost(petData)
    local boosts = 1

    local scores = {
        --tier = -tier,
        -- Money_1 = -100 * boosts.Money_1.val,
        Money_1 = -100,
    }
    local action = {
        name="setSortingScores",
        petId = petId,
        scores=scores,
    }
    self.playerState:set("Session", "Pets", action)
end

function PetsSorting:handlePetSorting(player)
    self.playerState:getEvent("Stores", "Pets", "addPet"):Connect(function(state, action)
        local petId = action.petId
        local petData = action.petData
        self:updateSortingScores(player, petId, petData)
    end)

    self.playerState:getEvent("Session", "Pets", "setLevel"):Connect(function(state, action)
        local petId = action.petId
        local petsState = self.playerState:get("Stores", "Pets")
        local petData = petsState.st[petId]

        self:updateSortingScores(player, petId, petData)
    end)

    for petId, petData in pairs(self.playerState:get("Stores", "Pets").st) do
        self:updateSortingScores(player, petId, petData)
    end
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PetsSorting:getFields()
    return WaitFor.GetAsync({
        getter=function()

            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=nil
    })
end

function PetsSorting:Destroy()
    self._maid:Destroy()
end

return PetsSorting