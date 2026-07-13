local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Sampler = Mod:find({"Math", "Sampler"})
local PetEggsAggr = require(ReplicatedStorage.Aggregations.PetEggs)

local GaiaServer = Mod:find({"Gaia", "Server"})
local Data = Mod:find({"Data", "Data"})

local RewardHandler = require(script.Parent.RewardHandler)

local PetEgg = {}
PetEgg.__index = PetEgg
PetEgg.TAG_NAME = "PetEgg"
PetEgg.className = PetEgg.TAG_NAME

PetEgg.EvolutionOdds = {
    Normal = 99e-2,
    MEGA = 1e-2,
}

PetEgg.EvolutionOddsWithBoost = {
    Normal = 98e-2,
    MEGA = 2e-2,
}

function PetEgg.new(petEgg)
    if not (petEgg:IsDescendantOf(workspace) or petEgg:GetAttribute("ForceBind")) then return end

	local self = {}
	setmetatable(self, PetEgg)
    self.petEgg = petEgg
    self._maid = Maid.new()

    self.model = petEgg.Model
    self.eggModel = self.model.Egg
    self.eggHrp = self.eggModel.HumanoidRootPart
    self.eggId = self.petEgg:GetAttribute("eggId")
    self.eggData = Data.Pets.PetsEggs[self.eggId]
    self.sampler = Sampler.new()
    self.evolutionSampler = Sampler.new()

    self.rewardHandler = RewardHandler.new(self)
    self:createRemotes()
    self:handleHatchEggRequest()

    PetEggsAggr.id[self.eggId] = self

	return self
end

function PetEgg:createRemotes()
    GaiaServer.createRemotes(self.petEgg, {
        events = {
            "HatchEggRequest",
            "HatchEggMovie",
        }
    })
    self.HatchEggRequestRE = self.petEgg.Remotes.Events.HatchEggRequest
    self.HatchEggMovieRE = self.petEgg.Remotes.Events.HatchEggMovie
end

function PetEgg:handleHatchEggRequest()
    self.HatchEggRequestRE.OnServerEvent:Connect(function(player, requestType, kwargs)
        self.rewardHandler:handle(player, requestType, kwargs)
    end)
end

function PetEgg:openX(playerState, quantity, kwargs)
    self.rewardHandler:_openX(playerState, quantity, kwargs)
end

function PetEgg:Destroy()
    self._maid:Destroy()
end

return PetEgg