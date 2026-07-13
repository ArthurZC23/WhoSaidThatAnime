local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, { "Sherlocks", "Shared", "Mod" }))
local Maid = Mod:find({ "Maid" })
local Data = Mod:find({ "Data", "Data" })
local S = Data.Strings.Strings
local Sampler = Mod:find({ "Math", "Sampler" })
local GaiaServer = Mod:find({ "Gaia", "Server" })
local TableUtils = Mod:find({ "Table", "Utils" })
local PlayerNetwork = Mod:find({ "Network", "PlayerNetwork" })
local BigTable = Mod:find({ "BigTable", "BigTable" })

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, { "Remotes", "Events", "NotificationStream" })
local TryDeveloperPurchaseBE = ServerStorage.Bindables.Events:WaitForChild("TryDeveloperPurchase")

local BuyMutatorItemS = {}
BuyMutatorItemS.__index = BuyMutatorItemS
BuyMutatorItemS.className = "BuyMutatorItem"

function BuyMutatorItemS.new(playerShop)
	local self = {
		_maid = Maid.new(),
		playerShop = playerShop,
		player = playerShop.player,
		samplers = {
			rarity = Sampler.new(),
		},
	}
	setmetatable(self, BuyMutatorItemS)

	if not self:getFields() then
		return
	end
	self:setPlayerNetwork()
	self:createRemotes()
	self:handleRequest()

	return self
end

function BuyMutatorItemS:handleRequest()
	self.network:Connect(self.RequestBuyFromStockRE.OnServerEvent, function(player, stockId, assetId)
		local allStocksState = self.playerState:get(S.Stores, "Stocks")
		local stockState = allStocksState.st[stockId]
		local stocks = stockState.stocks

		if stocks[assetId] == nil or stocks[assetId].qty <= 0 then
			NotificationStreamRE:FireClient(self.player, {
				Text = "Not available!",
			})
			return
		end

		local backpackState = self.playerState:get(S.Stores, "Backpack")
		-- if not BackpackUtils.backpackHasSpace(backpackState) then
		--     NotificationStreamRE:FireClient(self.playerState.player, {
		--         Text = ("No backpack space left!"),
		--     })
		--     return
		-- end

		local stockData = Data.Shop.Stocks.idData[stockId]
		local shopData = Data.Shop.Stocks.idData[stockId].assets
		local assetData = stockData.assetDataScope.idData[assetId]
		local moneyType = "Money_1"
		local currentMoney = self.playerState:get(S.Stores, moneyType).current
		local stockName = Data.Shop.Stocks.idData[stockId].name
		local price = shopData[assetId].price
		if currentMoney < price then
			NotificationStreamRE:FireClient(self.player, {
				Text = "Not enough money!",
			})
			return
		end

		do
			local action = {
				name = "Decrement",
				value = price,
				ux = true,
			}
			self.playerState:set(S.Stores, moneyType, action)
		end
		do
			local action = {
				name = "setStockQty",
				stockId = stockId,
				assetId = assetId,
				qty = stocks[assetId].qty - 1,
			}
			self.playerState:set(S.Stores, "Stocks", action)
		end
		do
			local action = {
				name = "add",
				data = {
					_t = Data.Tools.ToolsTypes.nameData.MutatorItem.id,
					aId = assetId,
				},
			}
			self.playerState:set(S.Stores, "Backpack", action)
		end
	end)
	self.network:Connect(self.RequestBuyRobuxFromStockRE.OnServerEvent, function(player, stockId, mutatorItemId)
		local shopData = Data.Shop.Stocks.idData[stockId].assets[mutatorItemId]
		local targets = {
			self.playerState,
		}
		self._maid:Add(BigTable.set(("DevProductTargets_%s"):format(self.player.UserId), "mutatorItem_1", targets))
		TryDeveloperPurchaseBE:Fire(player, shopData.productId)
	end)
end

function BuyMutatorItemS:setPlayerNetwork()
	self.network = self._maid:Add(PlayerNetwork.new(self.player))
	self.network:addDebounce({
		args = { self.player, 0.1 },
	})
end

function BuyMutatorItemS:createRemotes()
	self._maid:Add(GaiaServer.createBinderRemotes(self, self.playerShop.player, {
		events = { "RequestBuyFromStock", "RequestBuyRobuxFromStock" },
		functions = {},
	}))
end

local WaitFor = Mod:find({ "WaitFor", "WaitFor" })
local BinderUtils = Mod:find({ "Binder", "Utils" })
function BuyMutatorItemS:getFields()
	local ok = WaitFor.GetAsync({
		getter = function()
			local bindersData = {
				{ "PlayerState", self.player },
			}
			if not BinderUtils.addBindersToTable(self, bindersData) then
				return
			end

			return true
		end,
		keepTrying = function()
			return self.playerShop.player.Parent
		end,
		cooldown = nil,
	})
	return ok
end

function BuyMutatorItemS:Destroy()
	self._maid:Destroy()
end

return BuyMutatorItemS
