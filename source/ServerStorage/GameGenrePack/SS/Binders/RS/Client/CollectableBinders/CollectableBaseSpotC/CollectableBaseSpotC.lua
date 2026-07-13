local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local GaiaShared = Mod:find({"Gaia", "Shared"})

local localPlayer = Players.LocalPlayer

local CollectableBaseSpotC = {}
CollectableBaseSpotC.__index = CollectableBaseSpotC
CollectableBaseSpotC.className = "CollectableBaseSpot"
CollectableBaseSpotC.TAG_NAME = CollectableBaseSpotC.className

function CollectableBaseSpotC.new(RootModel)
	local self = {
		RootModel = RootModel,
		_maid = Maid.new(),
	}
	setmetatable(self, CollectableBaseSpotC)

	if not self:getFields() then return end
	self:setProximityPrompts()

	return self
end

function CollectableBaseSpotC:getEqCollAid()
	return localPlayer:GetAttribute("eqCollAid")
end

function CollectableBaseSpotC:setProximityPrompts()
	self.proxPrompts = {}

	self.proxPrompts["addColl"] = self._maid:Add2(GaiaShared.create("ProximityPrompt", {
		Parent = self.SRefProxP,
        ClickablePrompt = true,
        Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
        GamepadKeyCode = Enum.KeyCode.ButtonX,
        KeyboardKeyCode = Enum.KeyCode.E,
        MaxActivationDistance = 20,
        ActionText = "Place",
        HoldDuration = 0.25,
        RequiresLineOfSight = false,
		Enabled = false,
		Name =  "AddCollectable",
	}))

	self._maid:Add2(self.proxPrompts["addColl"].Triggered:Connect(function()
		local AddCollectableToBaseRE = ComposedKey.getEvent(localPlayer, "AddCollectableToBase")
		if not AddCollectableToBaseRE then return end
		local aId = self:getEqCollAid()
		if not aId then return end
		AddCollectableToBaseRE:FireServer(self.posId, aId)
	end))

	self.proxPrompts["removeColl"] = self._maid:Add2(GaiaShared.create("ProximityPrompt", {
		Parent = self.SRefProxP,
        ClickablePrompt = true,
        Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
        GamepadKeyCode = Enum.KeyCode.ButtonX,
        KeyboardKeyCode = Enum.KeyCode.E,
        MaxActivationDistance = 20,
        ActionText = "Remove",
        HoldDuration = 0.25,
        RequiresLineOfSight = false,
		Enabled = false,
		Name =  "RemoveCollectable",
	}))

	self._maid:Add2(self.proxPrompts["removeColl"].Triggered:Connect(function()
		local RemoveCollectableToBaseRE = ComposedKey.getEvent(localPlayer, "RemoveCollectableToBaseRE")
		if not RemoveCollectableToBaseRE then return end
		RemoveCollectableToBaseRE:FireServer(self.posId)
	end))
end

function CollectableBaseSpotC:enableAddCollProximityPrompt()
	self.proxPrompts["addColl"].Enabled = true
end

function CollectableBaseSpotC:disableAddCollProximityPrompt()
	self.proxPrompts["addColl"].Enabled = false
end

function CollectableBaseSpotC:enableRemoveCollProximityPrompt()
	self.proxPrompts["removeColl"].Enabled = true
end

function CollectableBaseSpotC:disableRemoveCollProximityPrompt()
	self.proxPrompts["removeColl"].Enabled = false
end

function CollectableBaseSpotC:getFields()
	return WaitFor.GetAsync({
		getter = function()
			self.posId = self.RootModel:GetAttribute("posId")
			if not self.posId then return end

			self.SRefProxP = ComposedKey.getFirstDescendant(self.RootModel, {"Skeleton", "SRefProxP"})
			if not self.SRefProxP then return end

			return true
		end,
		keepTrying = function()
			return self.RootModel.Parent
		end,
		cooldown = nil,
	})
end

function CollectableBaseSpotC:Destroy()
	self._maid:Destroy()
end

return CollectableBaseSpotC
