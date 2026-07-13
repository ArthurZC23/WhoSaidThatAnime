local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MegaPack = ReplicatedStorage.MegaPack
local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Cronos = Mod:find({"Cronos", "Cronos"})
local FastSpawn = Mod:find({"FastSpawn"})
local Maid = Mod:find({"Maid"})
local Promise = Mod:find({"Promise", "Promise"})
local TableUtils = Mod:find({"Table", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Data = Mod:find({"Data", "Data"})
local PetsData = Data.Pets.Pets
local PetsXpData = Data.Pets.Xp
local PetLevel = require(ReplicatedStorage.Shared.GameGenre.Pets.PetLevel)

local PetsLevels = {}
PetsLevels.__index = PetsLevels
PetsLevels.className = "PetsLevels"
PetsLevels.TAG_NAME = PetsLevels.className

function PetsLevels.new(player)
    local self = {
        _maid = Maid.new(),
        player = player,
    }
    setmetatable(self, PetsLevels)

    self:handlePetLevels(player)

    return self
end

function PetsLevels:updateLevel(playerState, petId, petData)
    local petSessionState = playerState:get("Session", "Pets")
    local sessionLevel = petSessionState.st[petId].lvl

    local cId = petData.cId
    local petCData = PetsData.idData[cId]

    --print(PetLevel.computeLevel(400, petCData.rarity.difficulty, petCData.evolType))
    local trueLevel = PetLevel.computeLevel(petData.xp, petCData.rarity.difficulty, petCData.evolType)

    --print("LEVELS: ", trueLevel, sessionLevel)
    if trueLevel ~= sessionLevel then
        local action = {
            name="setLevel",
            petId=petId,
            lvl=trueLevel
        }
        playerState:set("Session", "Pets", action)
        --print("PETS SESSION AFTER LEVEL UP", playerState:get("Session", "Pets"))
    end
end

function PetsLevels:handlePetLevels(player)
    local binder = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerState"})
    local playerState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binder, inst=player})
    if not playerState then return end

    playerState:getEvent("Session", "Pets", "addPet"):Connect(function(state, action)
        self:updateLevel(playerState, action.petId, action.petData)
    end)

    playerState:getEvent("Stores", "Pets", "addXp"):Connect(function(state, action)
        self:updateLevel(playerState, action.petId, state.st[action.petId])
    end)

    playerState:getEvent("Stores", "Pets", "setXp"):Connect(function(state, action)
        self:updateLevel(playerState, action.petId, state.st[action.petId])
    end)


    -- The pet is added afterwards
    for petId, petData in pairs(playerState:get("Stores", "Pets").st) do
        self:updateLevel(playerState, petId, petData)
    end
end

local function _isPetAtMaxLevel(petData)
    local currentXp = petData.xp
    local cId = petData.cId
    local rarity = PetsData.idData[cId].rarity.difficulty
    local evol = PetsData.idData[cId].evolType
    local lvl = PetLevel.computeLevel(currentXp, rarity, evol)
    return lvl >= PetsXpData.MAX_LEVEL
end

function PetsLevels:giveXp(player, source)
    local binder = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerState"})
    local playerState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binder, inst=player})
    if not playerState then return end

    local petsState = playerState:get("Stores", "Pets")
    local eqPets = petsState.eq

    local xp = PetsXpData.sources[source]

    local boostsState = playerState:get("Stores", "Boosts")
    if boostsState.x2XpBoost then xp = 2 * xp end

    local numPets = TableUtils.len(eqPets)
    local xpPerPet = math.floor(xp / numPets)

    for petId in pairs(eqPets) do
        local petData = petsState.st[petId]
        if _isPetAtMaxLevel(petData) then continue end

        -- There is no need to cap xp. The lvl function is capped at 100 and
        -- different pets have different max xp.

        local action = {
            name="addXp",
            petId= petId,
            xp=xpPerPet,
        }
        playerState:set("Stores", "Pets", action)
    end
end

function PetsLevels:Destroy()
    self._maid:Destroy()
end

return PetsLevels