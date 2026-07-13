-- Refactor aggregation and count into two components.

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
local PlayerUtils = Mod:find({"PlayerUtils", "PlayerUtils"})
local PetsEggsData = Data.Pets.PetsEggs
local Functional = Mod:find({"Functional"})
local PetsSafetyCheck = Mod:find({"Pets", "PetsSafetyCheck"})
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local RootF = script.Parent
local PetsEvolutions = require(RootF:WaitForChild("PetsEvolutions"))
local PetsLevels = require(RootF:WaitForChild("PetsLevels"))
local PetsSorting = require(RootF:WaitForChild("PetsSorting"))
local PetsCorrection = require(RootF:WaitForChild("PetsCorrection"))

local PlayerPetsS = {}
PlayerPetsS.__index = PlayerPetsS
PlayerPetsS.className = "PlayerPets"
PlayerPetsS.TAG_NAME = PlayerPetsS.className

local binder = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerState"})

function PlayerPetsS.new(player)
    local self = {
        _maid = Maid.new(),
        player = player,
    }
    setmetatable(self, PlayerPetsS)

    if not self:getFields() then return end

    self._petsCorrection = self._maid:Add(PetsCorrection.new(player))

    self:setPlayerNetwork()
    self:createRemotes()
    self:handleLock()
    self:handleSortingCriteria()
    self:handleMassPetDelete()
    self:handleDeletePet()
    self:handleUnequipAllPets()
    self:handleEquipPet()
    self:handleUnequipPet()
    self:handleStopAutoHatch()

    self:getNumPetsInStash()
    self:getNumPetsInEq()
    self:handleNewlyDiscoveredPets()
    self:handleRobuxPetsDiscovery()

    -- The replicaton throttle was not here. It was on player store! Probably due to add pets 150 times!
    self:aggregatePets()

    -- self._maid:Add(PetsEvolutions.new(player))
    self:handleSesssionPets(player)
    -- self._petLevels = self._maid:Add(PetsLevels.new(player))
    self._petsSorting = self._maid:Add(PetsSorting.new(player))

    return self
end

function PlayerPetsS:handleLock()
    self.network:Connect(self.SetLockRE.OnServerEvent, function(player, petId, value)
        if typeof(petId) ~= "string" then return end
        if typeof(value) ~= "boolean" and (value ~= nil) then return end

        local petsState = self.playerState:get("Stores", "Pets")
        if not petsState.st[petId] then return end

        local action = {
            name="setLock",
            petId = petId,
            value = value,
        }

        self.playerState:set("Stores", "Pets", action)
    end)
end

function PlayerPetsS:handleSortingCriteria()
    self.network:Connect(self.SetSortingCriteriaRE.OnServerEvent, function(player, criteria)
        if typeof(criteria) ~= "string" then return end

        local sortingScores = self.playerState:get("Session", "Pets").sorting.scores
        if not sortingScores[criteria] then return end

        local action = {
            name="setSortingCriteria",
            criteria=criteria
        }
        self.playerState:set("Session", "Pets", action)
    end)
end

function PlayerPetsS:handleMassPetDelete()
    self.network:Connect(self.MassPetDeleteRE.OnServerEvent, function(player, petIds)
        if typeof(petIds) ~= "table" then return end
        local petsState = self.playerState:get("Stores", "Pets")
        local _petIds = {}
        for i, petId in ipairs(petIds) do
            if typeof(petId) ~= "string" then return end
            if not petsState.st[petId] then return end

            if petsState.st[petId].lock then
                local message = ("Locked Pet cannot be deleted!")
                NotificationStreamRE:FireClient(player, {
                    Text = message,
                })
                continue
            end
            table.insert(_petIds, petId)

            if petsState.eq[petId] then
                self.playerState:set("Stores", "Pets", {
                    name = "unequipPet",
                    petId = petId,
                })
            end
        end

        local action = {
            name="massPetDelete",
            petIds=petIds
         }
         self.playerState:set("Stores", "Pets", action)
    end)
end

function PlayerPetsS:handleDeletePet()
    self.network:Connect(self.DeletePetRE.OnServerEvent, function(player, petId)
        if typeof(petId) ~= "string" then return end
        local petsState = self.playerState:get("Stores", "Pets")
        if not petsState.st[petId] then return end

        if petsState.st[petId].lock then
            local message = ("Locked Pet cannot be deleted!")
            NotificationStreamRE:FireClient(player, {
                Text = message,
            })
            return
        end

        if petsState.eq[petId] then
            self.playerState:set("Stores", "Pets", {
                name = "unequipPet",
                petId = petId,
            })
        end

        local action = {
            name = "deletePet",
            petId = petId,
        }
        self.playerState:set("Stores", "Pets", action)
    end)
end

function PlayerPetsS:handleUnequipAllPets()
    self.network:Connect(self.UnequipAllPetsRE.OnServerEvent, function(player)
        local petsState = self.playerState:get("Stores", "Pets")
        if not next(petsState.eq) then return end

        local action = {
            name="unequipAllPets",
         }
         self.playerState:set("Stores", "Pets", action)
    end)
end

function PlayerPetsS:handleEquipPet()
    self.network:Connect(self.EquipPetRE.OnServerEvent, function(player, petId)
        if typeof(petId) ~= "string" then return end
        local petsState = self.playerState:get("Stores", "Pets")
        if not petsState.st[petId] then return end
        if petsState.eq[petId] then return end
        if not PetsSafetyCheck.canPlayerEquip(self.playerState, 1) then return end
        local action = {
            name = "equipPet",
            petId = petId,
        }
        self.playerState:set("Stores", "Pets", action)
    end)
end

function PlayerPetsS:handleUnequipPet()
    self.network:Connect(self.UnequipPetRE.OnServerEvent, function(player, petId)
        if type(petId) ~= "string" then return end
        local petsState = self.playerState:get("Stores", "Pets")
        if not petsState.eq[petId] then return end

        local action = {
            name = "unequipPet",
            petId = petId,
        }
        self.playerState:set("Stores", "Pets", action)
    end)
end

function PlayerPetsS:handleStopAutoHatch()
    self.network:Connect(self.StopAutoHatchRE.OnServerEvent, function(player)
        local state = self.playerState:get("Session", "Pets")
        if state.stopAutoHatch then return end
        local action = {
            name="stopAutoHatch",
        }
        self.playerState:set("Session", "Pets", action)
    end)
end

function PlayerPetsS:handleSesssionPets()
    local function updateSession(action)
        local newAction = TableUtils.deepCopy(action)
        self.playerState:set("Session", "Pets", newAction)
    end

    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "addPet"):Connect(function(state, action)
        updateSession(action)
    end))

    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "deletePet"):Connect(function(state, action)
        updateSession(action)
    end))

    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "massPetDelete"):Connect(function(state, action)
        updateSession(action)
    end))

    for petId in pairs(self.playerState:get("Stores", "Pets").st) do
        -- Race condition: you can add this pet and replicate before the actual pet
        -- Because sync can yield. The solution is add actions to a queue to guarantee order
        -- of replication
        local action = {
            name = "addPet",
            petData = {},
            petId = petId,
        }
        updateSession(action)
    end
end

function PlayerPetsS:giveXp(source)
    self._petLevels:giveXp(self.player, source)
end

function PlayerPetsS:aggregatePets()
    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "setLock"):Connect(function(state, action)
        local petId = action.petId
        local petData = state.st[petId]
        local cId = petData.cId

        if petData.lock then
            do
                local newAction = {
                    name="removeFromPetAggregation",
                    cIds={cId},
                    petsIds={petId},
                    lockType="unlocked",
                }
                self.playerState:set("Session", "Pets", newAction)
            end
            do
                local newAction = {
                    name="addToPetAggregation",
                    cIds={cId},
                    petsIds={petId},
                    lockType="locked",
                }
                self.playerState:set("Session", "Pets", newAction)
            end
        else
            do
                local newAction = {
                    name="removeFromPetAggregation",
                    cIds={cId},
                    petsIds={petId},
                    lockType="locked",
                }
                self.playerState:set("Session", "Pets", newAction)
            end
            do
                local newAction = {
                    name="addToPetAggregation",
                    cIds={cId},
                    petsIds={petId},
                    lockType="unlocked",
                }
                self.playerState:set("Session", "Pets", newAction)
            end
        end
    end))

    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "deletePet"):Connect(function(state, action)
        local petId = action.petId
        local petData = action.petData
        local cId = petData.cId

        local lockType
        if petData.lock then
            lockType = "locked"
        else
            lockType = "unlocked"
        end

        local newAction = {
            name="removeFromPetAggregation",
            cIds={cId},
            petsIds={petId},
            lockType=lockType,
        }
        self.playerState:set("Session", "Pets", newAction)
    end))

    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "massPetDelete"):Connect(function(state, action)
        local lockType = "unlocked"
        local cIds = Functional.map(action.petIds, function(petId)
            local petData = action.petsData[petId]
            return petData.cId
        end)
        local newAction = {
            name="removeFromPetAggregation",
            cIds=cIds,
            petsIds=action.petIds,
            lockType=lockType,
        }
        self.playerState:set("Session", "Pets", newAction)
    end))

    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "addPet"):Connect(function(state, action)
        local petId = action.petId
        local petData = action.petData
        local cId = petData.cId

        local lockType
        if petData.lock then
            lockType = "locked"
        else
            lockType = "unlocked"
        end

        local newAction = {
            name="addToPetAggregation",
            cIds={cId},
            petsIds={petId},
            lockType=lockType,
        }
        self.playerState:set("Session", "Pets", newAction)
    end))

    local petsState = self.playerState:get("Stores", "Pets")

    -- local _aggr = {}
    -- for petId, petData in pairs(petsState.st) do
    --     if not _aggr[petData.cId] then _aggr[petData.cId] = {size = 0, petsIds = {}} end
    --     table.insert(_aggr[petData.cId].petsIds, petId)
    --     _aggr[petData.cId].size = _aggr[petData.cId].size + 1
    -- end

    local cIdsLocked = {}
    local petsIdsLocked = {}

    local cIdsUnlocked = {}
    local petsIdsUnlocked = {}

    for petId, petData in pairs(petsState.st) do
        if petData.lock then
            table.insert(cIdsLocked, petData.cId)
            table.insert(petsIdsLocked, petId)
        else
            table.insert(cIdsUnlocked, petData.cId)
            table.insert(petsIdsUnlocked, petId)
        end
    end

    do
        local action = {
            name="addToPetAggregation",
            cIds=cIdsLocked,
            petsIds=petsIdsLocked,
            lockType="locked",
        }

        self.playerState:set("Session", "Pets", action)
    end

    do
        local action = {
            name="addToPetAggregation",
            cIds=cIdsUnlocked,
            petsIds=petsIdsUnlocked,
            lockType="unlocked",
        }

        self.playerState:set("Session", "Pets", action)
    end
end

function PlayerPetsS:getNumPetsInStash()
    local function update(state)
        local action = {
            name="SetCurrentSt",
            value = TableUtils.len(state.st)
         }
         self.playerState:set("Session", "Pets", action)
    end

    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "addPet"):Connect(function(state, action, _)
        update(state)
    end))
    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "deletePet"):Connect(function(state, action)
        update(state)
    end))
    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "massPetDelete"):Connect(function(state, action)
        update(state)
    end))
    local state = self.playerState:get("Stores", "Pets")
    update(state)
end

function PlayerPetsS:getNumPetsInEq()
    local function update(state)
        local action = {
            name="SetCurrentEq",
            value = TableUtils.len(state.eq)
         }
         self.playerState:set("Session", "Pets", action)
    end

    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "equipPet"):Connect(function(state, action, _)
        update(state)
    end))
    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "unequipPet"):Connect(function(state, action, _)
        update(state)
    end))
    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "unequipAllPets"):Connect(function(state, action, _)
        update(state)
    end))
    local state = self.playerState:get("Stores", "Pets")
    update(state)
    --print("Number of eq pets: ", playerState:get("Session", "Pets").currents.eq)
end

-- This doesn't work for some reason? Was numPetsInEq wrong or the problem was in safety check?
-- REASON: Unequip triggered more than once making the numPetsInEq become lesser than it's real value (a negative value)

-- function PlayerPetsS:getNumPetsInEq()
--     local playerState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binder, inst=self.player})
--     if not playerState then return end

--     playerState:getEvent("Stores", "Pets", "equipPet"):Connect(function(state, action)
--         self.numPetsInEq = self.numPetsInEq + 1
--     end)
--     playerState:getEvent("Stores", "Pets", "unequipPet"):Connect(function(state, action)
--         self.numPetsInEq = self.numPetsInEq - 1
--     end)
--     local petsStoresState = playerState:get("Stores", "Pets")
--     self.numPetsInEq = TableUtils.len(petsStoresState.eq)
-- end

local Promise = Mod:find({"Promise", "Promise"})
function PlayerPetsS:handleNewlyDiscoveredPets()
    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "addPet"):Connect(function(state, action)
        local cIndexState = self.playerState:get("Stores", "CIndex")
        if cIndexState.Pets[action.petData.cId] then return end
        local newAction = {
            name = "addToPetCIndex",
            cId = action.petData.cId
        }
        self.playerState:set("Stores", "CIndex", newAction)
    end))

    self._maid:Add2(Promise.try(function()
        local cIndexState = self.playerState:get("Stores", "CIndex")
        local idx = 0
        for _, petData in pairs(self.playerState:get("Stores", "Pets").st) do
            idx += 1
            if idx % 200 == 0 then task.wait(0.5) end
            if cIndexState.Pets[petData.cId] then continue end
            local newAction = {
                name = "addToPetCIndex",
                cId = petData.cId
            }
            self.playerState:set("Stores", "CIndex", newAction)
        end
    end))
end

function PlayerPetsS:handleRobuxPetsDiscovery()
    for _, eggData in pairs(PetsEggsData) do
        if eggData.Price.CurrencyType ~= "Robux" then continue end

        for _, cId in ipairs(eggData.Pets.cIds) do
            local cIndexState = self.playerState:get("Stores", "CIndex")
            if cIndexState.Pets[cId] then return end
            local newAction = {
                name = "addToPetCIndex",
                cId = cId
            }
            self.playerState:set("Stores", "CIndex", newAction)
        end
    end
end

function PlayerPetsS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {
            "SetLock", "SetSortingCriteria", "MassPetDelete",
            "DeletePet", "UnequipAllPets", "EquipPet",
            "UnequipPet", "StopAutoHatch"

        },
        functions = {},
    }))
end

function PlayerPetsS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
    self.network:addDebounce({
        args={self.player, 0.5},
    })
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PlayerPetsS:getFields()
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

function PlayerPetsS:Destroy()
    self._maid:Destroy()
end

return PlayerPetsS