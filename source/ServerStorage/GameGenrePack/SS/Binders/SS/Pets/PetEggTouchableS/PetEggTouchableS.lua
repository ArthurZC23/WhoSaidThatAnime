local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Sampler = Mod:find({"Math", "Sampler"})

local GaiaServer = Mod:find({"Gaia", "Server"})
local Data = Mod:find({"Data", "Data"})

local RewardHandler = require(script.Parent.RewardHandler)

local PetEggTouchableS = {}
PetEggTouchableS.__index = PetEggTouchableS
PetEggTouchableS.TAG_NAME = "PetEggTouchable"
PetEggTouchableS.className = PetEggTouchableS.TAG_NAME

function PetEggTouchableS.new(petEgg)
    if not (petEgg:IsDescendantOf(workspace) or petEgg:GetAttribute("ForceBind")) then return end

	local self = {}
	setmetatable(self, PetEggTouchableS)
    self.petEgg = petEgg
    self.Egg = self.petEgg.Model.Egg
    self._maid = Maid.new()

    self.eggId = self.petEgg:GetAttribute("eggId")
    self.eggData = Data.Pets.PetsEggs[self.eggId]
    self.sampler = Sampler.new()

    self.rewardHandler = RewardHandler.new(self)
    self:createRemotes()
    self:handleHatchEggFree()

	return self
end

function PetEggTouchableS:createRemotes()
    GaiaServer.createRemotes(self.petEgg, {
        events = {
            "HatchEggFree",
            "HatchEggMovie",
        }
    })
    self.HatchEggFreeRE = self.petEgg.Remotes.Events.HatchEggFree
    self.HatchEggMovieRE = self.petEgg.Remotes.Events.HatchEggMovie
end

local Debounce = Mod:find({"Debounce", "Debounce"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
function PetEggTouchableS:handleHatchEggFree()
    self._maid:Add2(self.HatchEggFreeRE.OnServerEvent:Connect(Debounce.remotesExecutionCooldown(
        function(player, requestType, kwargs)
            local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = player})
            if not playerState then return end
            local dbsState = playerState:get("Session", "Debounces")
            if dbsState["PetEggHatch"] then return end
            self.rewardHandler:handle(playerState, requestType, kwargs)
        end,
        0.5
    )))
end

function PetEggTouchableS:Destroy()
    self._maid:Destroy()
end

return PetEggTouchableS