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

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")
local GuiFrame = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="GuiFrame"})
local UpgradesPage = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="UpgradesPage"})
local UpgradeProto = SharedSherlock:find({"EzRef", "Get"}, {inst=UpgradesPage, refName="UpgradeProto"})
EzRefUtils.runEzRef(UpgradeProto)
local UpdateContainer = UpgradeProto.Parent
UpgradeProto.Parent = nil

local Money_1Page = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="Money_1Page"})
local DevProductProto = SharedSherlock:find({"EzRef", "Get"}, {inst=Money_1Page, refName="DevProductProto"})
local DevProductContainer = DevProductProto.Parent
DevProductProto.Parent = nil

local localPlayer = Players.LocalPlayer
local ClientSherlock = Mod:find({"Sherlocks", "Client"})
local pageManager = ClientSherlock:find({"PageManager", "FrontPage"})

local View = {}
View.__index = View
View.className = "ShopMoney_1View"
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

local GaiaShared = Mod:find({"Gaia", "Shared"})
function View:createSignals()
    return self._maid:Add(GaiaShared.createBinderSignals(self, localPlayer, {
        events = {"OpenShopMoney_1", "CloseShopMoney_1"},
    }))
end

function View:createGui(kwargs)
    local maid = Maid.new()

    self.productIdGui = {}
    for id, uiData in pairs(Data.Shop.ShopMoney_1.upgrades) do
        local _gui = maid:Add2(UpgradeProto:Clone())
        local Thumbnail = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="Thumbnail"})
        local UpgradeName = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="UpgradeName"})
        Thumbnail.Image = uiData.thumbnail
        UpgradeName.Text = uiData.viewName
        self.productIdGui[uiData.productId] = _gui
        local UpgradeIncrease = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="UpgradeIncrease"})
        UpgradeIncrease.Text = ("+%s"):format(uiData.upgradeValue)

        do
            local BuyWithMoney_1 = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="BuyWithMoney_1"})
            local Btn = SharedSherlock:find({"EzRef", "GetSync"}, {inst=BuyWithMoney_1, refName="Button"})
            maid:Add2(Btn.Activated:Connect(function()
                local BuyUpgradeRE = ComposedKey.getEvent(localPlayer, "BuyUpgrade")
                if not BuyUpgradeRE then return end
                BuyUpgradeRE:FireServer(uiData.name)
            end))
        end

        do
            local BuyWithRobux = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="BuyWithRobux"})
            local Btn = SharedSherlock:find({"EzRef", "GetSync"}, {inst=BuyWithRobux, refName="Button"})
            maid:Add2(Btn.Activated:Connect(function()
                local TryDeveloperPurchaseRE = ComposedKey.getEvent(ReplicatedStorage, "TryDeveloperPurchase")
                if not TryDeveloperPurchaseRE then return end
                TryDeveloperPurchaseRE:FireServer(uiData.productId)
            end))
        end

        _gui:SetAttribute("upgrade", uiData.upgrade)
        _gui.Name = id
        _gui.Visible = true
        _gui.Parent = UpdateContainer
    end

    return maid
end

function View:handleUpdateUpgrade(kwargs)
    local maid = Maid.new()

    local playerState = self.controller.playerState
    local function update(state)
        if self._maid.isDestroyed then return end
        for _, _gui in pairs(UpdateContainer:GetChildren()) do
            if not _gui:IsA("GuiObject") then continue end
            local upgradeName = _gui:GetAttribute("upgrade")
            local currentPlayerUpgrade = state.ups[upgradeName]
            local UpgradeValue = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="UpgradeValue"})
            UpgradeValue.Text = currentPlayerUpgrade

            local BuyWithMoney_1 = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="BuyWithMoney_1"})
            local Price = SharedSherlock:find({"EzRef", "GetSync"}, {inst=BuyWithMoney_1, refName="Price"})

            Price.Text = ("%s"):format(UpgradesUtils.getPrice(upgradeName, currentPlayerUpgrade))
        end
    end
    self._maid:Add2(playerState:getEvent(S.Stores, "Upgrades", "anyUpdate"):Connect(update))
    local state = playerState:get(S.Stores, "Upgrades")
    update(state)

    return maid
end

local binderPlayerGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerGameState"})
local playerGameState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binderPlayerGameState, inst=localPlayer})
function View:updateWithRobloxData()
    local maid = Maid.new()

    local function update(state)
        for productId, _gui  in pairs(self.productIdGui) do
            local stateData = state[productId]
            if not stateData then continue end

            local BuyWithRobux = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="BuyWithRobux"})
            local Price = SharedSherlock:find({"EzRef", "GetSync"}, {inst=BuyWithRobux, refName="Price"})
            Price.Text = ("%s"):format(stateData.priceInRobux)
        end
    end
    maid:Add(playerGameState:getEvent(S.Session, "DevProducts", "addDevProduct"):Connect(update))
    update(playerGameState:get(S.Session, "DevProducts"))

    return maid
end

local ShopItemUx = require(ReplicatedStorage.Ux.ShopItem)
function View:createMoney_1Products()
    local maid = Maid.new()

    self.productIdGuiMoney_1 = {}
    for id, data in pairs(Data.Shop.ShopProducts.products.Money_1) do
        local _gui = maid:Add(DevProductProto:Clone())

        _gui:SetAttribute(id)
        local btn = _gui.Btn

        local ProductImage = btn.ProductImage
        ProductImage.Image = data.thumbnail
        ProductImage.ImageColor3 = Color3.fromRGB(255, 255, 255)

        maid:Add(self.controller:purchaseProduct(btn, data.productId))
        ShopItemUx.addUx(btn, nil, data)

        self.productIdGuiMoney_1[data.productId] = _gui

        _gui.LayoutOrder = data.LayoutOrder
        _gui.Name = id
        _gui.Visible = true
        _gui.Parent = DevProductContainer
    end

    maid:Add(self:updateMultipliersMoney_1())
    maid:Add(self:updateWithRobloxDataMoney_1())

    return maid
end

function View:updateWithRobloxDataMoney_1()
    local maid = Maid.new()

    local function update(state)
        for productId, _gui  in pairs(self.productIdGuiMoney_1) do
            local stateData = state[productId]
            if not stateData then continue end

            local _gui = self.productIdGuiMoney_1[productId]
            if not _gui then continue end

            local productTexts = _gui.Btn.ProductTexts
            productTexts.Price.Btn.Price.Text = ("%s"):format(stateData.priceInRobux)

            -- if data.extraMoney then
            --     TableUtils.setInstance(productTexts.ExtraMoney.TextLabel, {Text = ("(+ %s for Free)"):format(NumberFormatter.numberToEng(math.ceil(data.extraMoney)))})
            --     TableUtils.setInstance(productTexts.SavedRobux.TextLabel, {Text = ("Save %.0f Robux"):format(data.savedRobux)})
            -- end
        end
    end
    maid:Add(playerGameState:getEvent(S.Session, "DevProducts", "addDevProduct"):Connect(update))
    update(playerGameState:get(S.Session, "DevProducts"))

    return maid
end

local Calculators = Mod:find({"Hamilton", "Calculators", "Calculators"})
local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})
function View:updateMultipliersMoney_1()
    local maid = Maid.new()
    local playerState = self.controller.playerState

    local function update()
        local typeEarned = S.Money_1
        local sourceType = S.Money_1Packs
        for productName, productData  in pairs(Data.Shop.ShopProducts.products.Money_1) do
            local _gui = self.productIdGuiMoney_1[productData.productId]
            if not _gui then continue end
            local value = Calculators.calculate(playerState, typeEarned, productData.baseValue, sourceType)
            local productTexts = _gui.Btn.ProductTexts
            productTexts.ShortDescription.TextLabel.Text = ("+%s %s"):format(
                NumberFormatter.numberToEng(value),
                Data.Money.Money[S.Money_1].prettyName
            )
        end
    end
    maid:Add(playerState:getEvent("Session", "Multipliers", "updateMultiplier"):Connect(update))
    update()

    return maid
end


pageManager:addGui(GuiFrame)
function View:open(kwargs)
    local maid = self._maid:Add2(Maid.new(), "Open")

    maid:Add2(function()
        self.CloseShopMoney_1SE:Fire()
    end)
    maid:Add(self:createGui())
    maid:Add(self:handleUpdateUpgrade())
    maid:Add(self:updateWithRobloxData())

    maid:Add(self:createMoney_1Products())

    maid:Add2(ViewUtils.open(self, GuiFrame, pageManager))
    self.OpenShopMoney_1SE:Fire()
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