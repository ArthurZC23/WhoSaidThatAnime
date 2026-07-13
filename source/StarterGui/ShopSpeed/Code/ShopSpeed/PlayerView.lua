local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local ViewUtils = Mod:find({"Gui", "ViewUtils"})
local EzRefUtils = Mod:find({"EzRef", "Utils"})
local UpgradesUtils = Mod:find({"Upgrades", "Shared", "Utils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")
local GuiFrame = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="GuiFrame"})

local SpeedGuis = {}
for _, id in ipairs({"1", "5", "10"}) do
    SpeedGuis[id] = {}
    SpeedGuis[id].Root = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName=("Speed%sRootFrame"):format(id)})
    SpeedGuis[id].CurrentSpeed = SharedSherlock:find({"EzRef", "Get"}, {inst=SpeedGuis[id].Root, refName=("CurrentSpeed")})
    SpeedGuis[id].NewSpeed = SharedSherlock:find({"EzRef", "Get"}, {inst=SpeedGuis[id].Root, refName=("NewSpeed")})
    SpeedGuis[id].PriceBtn = SharedSherlock:find({"EzRef", "Get"}, {inst=SpeedGuis[id].Root, refName=("PriceBtn")})
    SpeedGuis[id].Price = SharedSherlock:find({"EzRef", "Get"}, {inst=SpeedGuis[id].Root, refName=("Price")})
    SpeedGuis[id].PriceBtnRobux = SharedSherlock:find({"EzRef", "Get"}, {inst=SpeedGuis[id].Root, refName=("PriceBtnRobux")})
    SpeedGuis[id].PriceRobux = SharedSherlock:find({"EzRef", "Get"}, {inst=SpeedGuis[id].Root, refName=("PriceRobux")})
    SpeedGuis[id].RobuxUpgradeIncrease = SharedSherlock:find({"EzRef", "Get"}, {inst=SpeedGuis[id].Root, refName=("RobuxUpgradeIncrease")})
end

local localPlayer = Players.LocalPlayer
local ClientSherlock = Mod:find({"Sherlocks", "Client"})
local pageManager = ClientSherlock:find({"PageManager", "FrontPage"})

local binderPlayerGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerGameState"})
local playerGameState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binderPlayerGameState, inst=localPlayer})


local View = {}
View.__index = View
View.className = "ShopSpeedView"
View.TAG_NAME = View.className

local function setAttributes()

end
setAttributes()

function View.new(controller)
    local self = {
        _maid = Maid.new(),
        controller = controller,
    }
    setmetatable(self, View)
    if not self:getFields() then return end
    self:createSignals()

    return self
end

function View:createSignals()
    return self._maid:Add(GaiaShared.createBinderSignals(self, localPlayer, {
        events = {},
    }))
end

function View:handleGui(kwargs)
    local maid = Maid.new()

    local playerState = self.controller.playerState

    for _, id in ipairs({"1", "5", "10"}) do
        SpeedGuis[id].RobuxUpgradeIncrease.Text = Data.Upgrades.Upgrades.upgrades.Speed.robuxUpgradeIncrease
        maid:Add2(SpeedGuis[id].PriceBtnRobux.Activated:Connect(function()
            -- local BuySpeedRobuxRE = ComposedKey.getEvent(localPlayer, "BuySpeedRobux")
            -- if not BuySpeedRobuxRE then return end
            -- BuySpeedRobuxRE:FireServer(id)
            local devProductName = SpeedGuis[id].PriceBtnRobux:GetAttribute("devProductName")
            if not devProductName then return end
            local productId = Data.DataStoreShared.DeveloperProducts.nameData[devProductName].productId
            local TryDeveloperPurchaseRE = ComposedKey.getEvent(ReplicatedStorage, "TryDeveloperPurchase")
            if not TryDeveloperPurchaseRE then return end
            TryDeveloperPurchaseRE:FireServer(productId)
        end))
        maid:Add2(SpeedGuis[id].PriceBtn.Activated:Connect(function()
            local BuyUpgradeRE = ComposedKey.getEvent(localPlayer, "BuyUpgrade")
            if not BuyUpgradeRE then return end
            BuyUpgradeRE:FireServer(id)
        end))
    end

    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateSpeed")
        local speed = state.ups.Speed
        for _, id in ipairs({"1", "5", "10"}) do
            local idx = tonumber(id)
            SpeedGuis[id].CurrentSpeed.Text = speed
            SpeedGuis[id].NewSpeed.Text = speed + idx
            local price = 0
            for _speed = speed, speed + idx - 1 do
                price += UpgradesUtils.getPrice("Speed", _speed)
            end
            SpeedGuis[id].Price.Text = ("$%s"):format(NumberFormatter.numberToEng(price))
        end
        for i, pData in ipairs(Data.Upgrades.Upgrades.upgrades.Speed.robuxPriceData) do
            if speed < pData.speed then
                for _, id in ipairs({"1", "5", "10"}) do
                    SpeedGuis[id].PriceBtnRobux:SetAttribute("devProductName", pData.devProductName)
                    local devProductState = playerGameState:get(S.Session, "DevProducts")
                    local productId = Data.DataStoreShared.DeveloperProducts.nameData[pData.devProductName].productId
                    local stateData = devProductState[productId]
                    if stateData then
                        SpeedGuis[id].PriceRobux.Text = stateData.priceInRobux
                    end
                end
                break
            end
        end
    end

    self._maid:Add2(playerState:getEvent(S.Stores, "Upgrades", "setSpeed"):Connect(update))
    local state = playerState:get(S.Stores, "Upgrades")
    update(state)

    return maid
end

function View:updateWithRobloxData()
    local maid = Maid.new()

    local function update(state)
        for _, id in ipairs({"1", "5", "10"}) do
            local devProductState = playerGameState:get(S.Session, "DevProducts")
            local devProductName = SpeedGuis[id].PriceBtnRobux:GetAttribute("devProductName")
            local productId = Data.DataStoreShared.DeveloperProducts.nameData[devProductName].productId
            local stateData = devProductState[productId]
            SpeedGuis[id].PriceRobux.Text = stateData.priceInRobux
        end
    end
    maid:Add(playerGameState:getEvent(S.Session, "DevProducts", "addDevProduct"):Connect(update))
    update(playerGameState:get(S.Session, "DevProducts"))

    return maid
end

pageManager:addGui(GuiFrame)
function View:open(kwargs)
    local maid = self._maid:Add2(Maid.new(), "Open")

    maid:Add(self:handleGui())
    maid:Add(self:updateWithRobloxData())

    maid:Add2(ViewUtils.open(self, GuiFrame, pageManager))
end

function View:close()
    ViewUtils.close(self)
end

function View:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            return true
        end,
        keepTrying=function()
            return gui.Parent
        end,
        cooldown=1
    })
    return ok
end

function View:Destroy()
    self._maid:Destroy()
end

return View