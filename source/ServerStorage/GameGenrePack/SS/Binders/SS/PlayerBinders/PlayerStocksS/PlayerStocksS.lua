local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Cronos = Mod:find({"Cronos", "Cronos"})
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local TableUtils = Mod:find({"Table", "Utils"})
local BigBen = Mod:find({"Cronos", "BigBen"})

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local function setAttributes()

end
setAttributes()

local PlayerStocksS = {}
PlayerStocksS.__index = PlayerStocksS
PlayerStocksS.className = "PlayerStocks"
PlayerStocksS.TAG_NAME = PlayerStocksS.className

function PlayerStocksS.new(player)
    local self = {
        player = player,
        _maid = Maid.new(),
        stocks = {},
        randoms = {},
    }
    setmetatable(self, PlayerStocksS)

    if not self:getFields() then return end
    self:setPlayerNetwork()
    self:createRemotes()
    self:initStocks()
    self:handleAutoRestock()

    return self
end

function PlayerStocksS:handleAutoRestock()
    local function update(_, action)
        self:refreshStock(action.stockId, {auto = true, newPurchase = true})
    end

    local function init(state)
        for stockId in pairs(state.auto) do
            if state.st[stockId].auto then continue end
            self:refreshStock(stockId, {auto = true})
        end
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Stocks", "setAutoRestock"):Connect(update))
    local state = self.playerState:get(S.Stores, "Stocks")
    init(state)
end

function PlayerStocksS:setSeeds(id, data, kwargs)
    local delta = Cronos:getTime() - Data.Shop.Stocks.t00
    self.timeLoops = delta // data.duration

    local assetSeed
    local qtySeed
    if kwargs.auto then
        local t0
        local allStockState = self.playerState:get(S.Stores, "Stocks")
        if allStockState.st[id] and allStockState.st[id].auto then
            local t1 = allStockState.st[id].t1
            t0 = t1 - data.duration
        else
            t0 = Cronos:getTime()
        end
        assetSeed = t0
        qtySeed = math.ceil(0.5 * t0)
    else
        assetSeed = self.timeLoops * 1e5
        qtySeed = self.timeLoops * 0.12345e5
    end

    self.randoms[id] = {
        assets = Random.new(assetSeed),
        qty = Random.new(qtySeed),
    }
end

function PlayerStocksS:addStockTimers(id, data, kwargs)
    local maid = Maid.new()

    local t0 = Cronos:getTime()
    local timeLeft
    if kwargs.auto and kwargs.newPurchase then
        timeLeft = data.duration
    elseif kwargs.auto then
        local allStockState = self.playerState:get(S.Stores, "Stocks")
        if allStockState.auto[id] and allStockState.st[id] and allStockState.st[id].auto then
            local stockState = allStockState.st[id]
            timeLeft = stockState.t1 - t0
        else
            timeLeft = data.duration
        end
    else
        local delta = t0 - Data.Shop.Stocks.t00
        local rest = delta % data.duration
        timeLeft = math.max(data.duration - rest, 0)
    end
    local t1 = t0 + timeLeft
    self.stocks[id].t1 = t1
    -- print("[PlayerStocksS:addStockTimers] time left: ", timeLeft)
    maid:Add2(BigBen.every(1, "Heartbeat", "time_", false):Connect(function(_, timeStep)
        timeLeft = math.max(timeLeft - timeStep, 0)
        if timeLeft > 0 then return end
        self:refreshStock(id, {auto = false})
    end), ("TimerStock_%s"):format(id))

    return maid
end

function PlayerStocksS:sampleAssets(stockId, data)
    local assets = {}
    for assetId, assetData in pairs(Data.Shop.Stocks.idData[stockId].assets) do
        if assetData.alwaysInStock then
            assets[assetId] = {}
        elseif assetData.odds then
            local chance = self.randoms[stockId].assets:NextNumber()

            if chance <= assetData.odds then
                assets[assetId] = {}
            end
        end
    end
    return assets
end

function PlayerStocksS:sampleAssetsQtys(stockId, data)
    for assetId, stockData in pairs(self.stocks[stockId].assets) do
        local assetData = Data.Shop.Stocks.idData[stockId].assets[assetId]
        local qtyData = assetData.qty
        if qtyData._type == "uniform" then
            local random = self.randoms[stockId].qty
            stockData.qty = random:NextInteger(qtyData.min, qtyData.max)
        elseif qtyData._type == "oneValue" then
            stockData.qty = qtyData.value
        end
    end
end

function PlayerStocksS:addStockProducts(id, data)
    local maid = Maid.new()

    maid:Add2(function()
        self.stocks[id].assets = {}
    end)
    -- Always sample product 1, 2, 3, 5
    self.stocks[id].assets = self:sampleAssets(id, data)
    self:sampleAssetsQtys(id, data)

    return maid
end

function PlayerStocksS:playerHasStock(id)
    local allStockState = self.playerState:get(S.Stores, "Stocks")
    local stockState = allStockState.st[id]
    if not stockState then return false end
    if allStockState.auto[id] and (not stockState.auto) then return false end
    if stockState.loops ~= self.timeLoops then return false end
    return true
end

function PlayerStocksS:refreshStock(id, kwargs)
    kwargs = kwargs or {}
    local allStockState = self.playerState:get(S.Stores, "Stocks")
    if allStockState.auto[id] and (not kwargs.auto) then
        do
            local action = {
                name = "resetAutoRestock",
                stockId = id,
            }
            self.playerState:set(S.Stores, "Stocks", action)
        end
    end
    local data = Data.Shop.Stocks.idData[id]
    local maid = self._maid:Add2(Maid.new(), ("Stock_%s"):format(id))
    self:setSeeds(id, data, kwargs)
    maid:Add2(self:addStockTimers(id, data, kwargs))
    if self:playerHasStock(id) then
    else
        maid:Add2(self:addStockProducts(id, data))
        self:updatePlayerStocks(id, data, kwargs)
    end
end

function PlayerStocksS:updatePlayerStocks(id, data, kwargs)
    local loops
    local auto
    if kwargs.auto then
        auto = true
    else
        loops = self.timeLoops
    end
    do
        local action = {
            name = "setStock",
            stockId = id,
            stocks = self.stocks[id].assets,
            loops = loops,
            t1 = self.stocks[id].t1,
            auto = auto,
        }
        self.playerState:set(S.Stores, "Stocks", action)
    end
end

function PlayerStocksS:initStocks()
    local allStockState = self.playerState:get(S.Stores, "Stocks")
    for id, data in pairs(Data.Shop.Stocks.idData) do
        -- duration and stuff being offered
        self.stocks[id] = {
            assets = {},
        }
        self:refreshStock(id, {auto = allStockState.auto[id]})
    end
end

function PlayerStocksS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {},
        functions = {},
    }))
end

function PlayerStocksS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PlayerStocksS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=nil
    })
end

function PlayerStocksS:Destroy()
    self._maid:Destroy()
end

return PlayerStocksS