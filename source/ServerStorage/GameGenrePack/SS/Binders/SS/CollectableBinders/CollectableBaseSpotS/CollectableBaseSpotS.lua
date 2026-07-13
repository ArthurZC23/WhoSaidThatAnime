local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local CollectableBaseSpotS = {}
CollectableBaseSpotS.__index = CollectableBaseSpotS
CollectableBaseSpotS.className = "CollectableBaseSpot"
CollectableBaseSpotS.TAG_NAME = CollectableBaseSpotS.className

function CollectableBaseSpotS.new(RootModel)
	local self = {
		RootModel = RootModel,
		_maid = Maid.new(),
	}
	setmetatable(self, CollectableBaseSpotS)

	if not self:getFields() then return end

	return self
end

function CollectableBaseSpotS:getFields()
	return WaitFor.GetAsync({
		getter = function()
			return true
		end,
		keepTrying = function()
			return self.RootModel.Parent
		end,
		cooldown = nil,
	})
end

function CollectableBaseSpotS:Destroy()
	self._maid:Destroy()
end

return CollectableBaseSpotS
