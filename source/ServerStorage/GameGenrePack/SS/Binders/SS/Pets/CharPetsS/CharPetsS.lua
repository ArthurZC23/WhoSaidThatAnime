warn("Complete code search client for Code eqLimitPopUp")

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local Promise = Mod:find({"Promise", "Promise"})

local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local CharPetsS = {}
CharPetsS.__index = CharPetsS
CharPetsS.className = "CharPets"
CharPetsS.TAG_NAME = CharPetsS.className

function CharPetsS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharPetsS)

    if not self:getFields() then return end

    self:setPlayerNetwork()
    self:createRemotes()
    self:handlePetEquip()
    self:handleEquipAll()

    return self
end

function CharPetsS:handleEquipAll()
    self.network:Connect(self.PetEquipAllRE.OnServerEvent, function(player)
        local pets = {}
        local petsState = self.playerState:get("Stores", "Pets")
        for petId, _ in pairs(petsState.eq) do
            pets[petId] = petsState.st[petId]
        end
        self.PetEquipAllRE:FireClient(player, pets)
        return pets
    end)
end

function CharPetsS:updateGameEqPets(petsState)
    local eqPets = petsState.eq
    local pets = {}
    for petId in pairs(eqPets) do
        pets[petId] = petsState.st[petId]
    end
    do
        local action = {
            name = "setPlayerEqPets",
            playerId = tostring(self.player.UserId),
            pets = pets,
        }
        gameState:set(S.Session, "Pets", action)
    end
end

function CharPetsS:handlePetEquip()
    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "unequipPet"):Connect(function(state, action)
        self:updateGameEqPets(state)
    end))

    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "unequipAllPets"):Connect(function(state, action)
        self:updateGameEqPets(state)
    end))

    self._maid:Add2(self.playerState:getEvent("Stores", "Pets", "equipPet"):Connect(function(state, action)
        self:updateGameEqPets(state)
    end))

    local petsState = self.playerState:get("Stores", "Pets")
    self:updateGameEqPets(petsState)
end

function CharPetsS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.char, {
        events = {"PetEquipAll"},
        functions = {},
    }))

end

function CharPetsS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
    self.network:addDebounce({
        args={self.player, 0.5},
    })
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharPetsS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.player = Players:FindFirstChild(self.char.Name)
            if not self.player then return end

            local bindersData = {
                {"PlayerState", self.player},
                {"CharState", self.char},
                {"CharParts", self.char},
                {"CharAttachments", self.char},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=nil
    })
end

function CharPetsS:Destroy()
    self._maid:Destroy()
end

return CharPetsS