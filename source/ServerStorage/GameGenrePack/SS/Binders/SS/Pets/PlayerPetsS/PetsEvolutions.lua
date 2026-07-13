local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local StringsUtils = Mod:find({"Strings", "Utils"})
local Promise = Mod:find({"Promise", "Promise"})
local Sampler = Mod:find({"Math", "Sampler"})
local GaiaServer = Mod:find({"Gaia", "Server"})

local sampler = Sampler.new()

local PetsEvolutions = {}
PetsEvolutions.__index = PetsEvolutions
PetsEvolutions.className = "PetsEvolutions"
PetsEvolutions.TAG_NAME = PetsEvolutions.className

function PetsEvolutions.new(player)
    local self = {
        _maid = Maid.new(),
        player = player,
    }
    setmetatable(self, PetsEvolutions)

    self:createRemotes()
    self:handleEvolutionRequest()

    return self
end

function PetsEvolutions:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {"RequestEvolution"},
        functions = {},
    }))
end

function PetsEvolutions:handleEvolutionRequest()
    self.RequestEvolutionRE.OnServerEvent:Connect(function(player, cId)
        local binder = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerState"})
        local playerState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binder, inst=player})
        if not playerState then return end

        local dbsState = playerState:get("Session", "Debounces")
        if dbsState["PetEvolution"] then return end

        do
            local action = {
                name="addDb",
                dbName="PetEvolution",
            }
            playerState:set("Session", "Debounces", action)
        end

        Promise.try(function ()
            local petCData = Data.Pets.Pets.idData[cId]
            local evolType = petCData.evolType
            local nextEvol =  Data.Pets.Evolution.sequence[evolType]
            if not nextEvol then return end

            if not self:_isRequestValid(playerState, cId, nextEvol) then return end
            self:evolvePet(playerState, cId, nextEvol)
        end)
            :finally(function ()
                do
                    local action = {
                        name="removeDb",
                        dbName="PetEvolution",
                    }
                    playerState:set("Session", "Debounces", action)
                end
            end)
            :await()
    end)
end

function PetsEvolutions:_isRequestValid(playerState, cId, nextEvol)
    local petsSessionState = playerState:get("Session", "Pets")
    local aggr = petsSessionState.aggregation
    local numPets = aggr[cId].unlocked.size

    local numPetsRequired =  Data.Pets.Evolution.requirements[nextEvol]
    if numPets >= numPetsRequired then
        return true
    else
        return false
    end
end

function PetsEvolutions:evolvePet(playerState, cId, nextEvol)

    local petsSessionState = playerState:get("Session", "Pets")
    local aggr = petsSessionState.aggregation
    local petsIds = aggr[cId].unlocked.petsIds
    local petsIdsToBeRemoved = {}
    for i=1,  Data.Pets.Evolution.requirements[nextEvol] do
        petsIdsToBeRemoved[i] = petsIds[i]
    end
    if #petsIdsToBeRemoved ~=  Data.Pets.Evolution.requirements[nextEvol] then return end

    local petsStore = playerState:get("Stores", "Pets")
    for _, petId in ipairs(petsIdsToBeRemoved) do
        if petsStore.eq[petId] then
            local action = {
                name = "unequipPet",
                petId = petId,
            }
            playerState:set("Stores", "Pets", action)
        end
    end

    do
        local action = {
            name="massPetDelete",
            petIds=petsIdsToBeRemoved
        }
        playerState:set("Stores", "Pets", action)
    end

    local baseCId = StringsUtils.split(cId, "_")[1]
    local evolCode =  Data.Pets.Evolution.code[nextEvol]
    local newCId = ("%s_%s"):format(baseCId, evolCode)
    local petData = {
        cId = newCId,
        xp = 0,
    }

    if nextEvol ==  Data.Pets.Evolution.evolutions.Elemental then
        local elemIdArray, oddsArray = TableUtils.breakKeyValInSyncedArrays( Data.Pets.Evolution.elementsProb)
        local sampleIdx = sampler:sampleDiscrete(oddsArray)
        local cId2 = elemIdArray[sampleIdx]
        petData.cId2 = cId2
    end

    do
        local action = {
            name="addPet",
            petData=petData,
        }
        playerState:set("Stores", "Pets", action)
    end
end

function PetsEvolutions:Destroy()
    self._maid:Destroy()
end

return PetsEvolutions