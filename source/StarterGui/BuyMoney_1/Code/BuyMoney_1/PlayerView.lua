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
local GaiaShared = Mod:find({"Gaia", "Shared"})
local Calculators = Mod:find({"Hamilton", "Calculators", "Calculators"})
local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})
local PrettyNames = Data.Strings.PrettyNames

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")
local GuiFrame = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="GuiFrame"})
local DevProductProto = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="DevProductProto"})
local DevProductContainer = DevProductProto.Parent
DevProductProto.Parent = nil

local localPlayer = Players.LocalPlayer
local ClientSherlock = Mod:find({"Sherlocks", "Client"})
local pageManager = ClientSherlock:find({"PageManager", "FrontPage"})

local View = {}
View.__index = View
View.className = "BuyMoney_1View"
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

local ButtonsUx = require(ReplicatedStorage.Ux.Buttons)
local TableUtils = Mod:find({"Table", "Utils"})


local binderPlayerGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerGameState"})
local playerGameState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binderPlayerGameState, inst=localPlayer})

function View:updateWithRobloxData()
    local maid = Maid.new()

    local function update(state)
        for productId, _gui  in pairs(self.productIdGui) do
            local stateData = state[productId]
            if not stateData then continue end

            local _gui = self.productIdGui[productId]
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

function View:updateMultipliers()
    local maid = Maid.new()
    local playerState = self.controller.playerState

    local function update()
        local typeEarned = S.Money_1
        local sourceType = S.Money_1Packs
        for productName, productData  in pairs(Data.Shop.ShopProducts.products.Money_1) do
            local _gui = self.productIdGui[productData.productId]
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


local ShopItemUx = require(ReplicatedStorage.Ux.ShopItem)
function View:createGuis()
    local maid = Maid.new()

    self.productIdGui = {}
    for id, data in pairs(Data.Shop.ShopProducts.products.Money_1) do
        local _gui = maid:Add(DevProductProto:Clone())

        _gui:SetAttribute(id)
        local btn = _gui.Btn

        local ProductImage = btn.ProductImage
        ProductImage.Image = data.thumbnail
        ProductImage.ImageColor3 = Color3.fromRGB(255, 255, 255)

        maid:Add(self.controller:purchaseProduct(btn, data.productId))
        ShopItemUx.addUx(btn, nil, data)

        self.productIdGui[data.productId] = _gui

        _gui.LayoutOrder = data.LayoutOrder
        _gui.Name = id
        _gui.Visible = true
        _gui.Parent = DevProductContainer
    end

    maid:Add(self:updateMultipliers())
    maid:Add(self:updateWithRobloxData())

    return maid
end

pageManager:addGui(GuiFrame)
function View:open(kwargs)
    local maid = self._maid:Add2(Maid.new(), "Open")

    maid:Add(self:createGuis())
    maid:Add(ViewUtils.open(self, GuiFrame, pageManager))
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