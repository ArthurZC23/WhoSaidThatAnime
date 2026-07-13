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
local ItemsUtils = Mod:find({"Items", "Shared", "Utils"})

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")
local GuiFrame = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="GuiFrame"})
local ItemsPage = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="ItemsPage"})
local ItemProto = SharedSherlock:find({"EzRef", "Get"}, {inst=ItemsPage, refName="ItemProto"})
EzRefUtils.runEzRef(ItemProto)
local UpdateContainer = ItemProto.Parent
ItemProto.Parent = nil

local localPlayer = Players.LocalPlayer
local ClientSherlock = Mod:find({"Sherlocks", "Client"})
local pageManager = ClientSherlock:find({"PageManager", "FrontPage"})

local View = {}
View.__index = View
View.className = "ShopItems_1View"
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

    return self
end

local AssetsUtils = Mod:find({"Assets", "Shared", "Utils"})
function View:createGui(kwargs)
    local maid = Maid.new()

    self.productIdGui = {}
    for id, uiData in pairs(Data.Shop.ShopItems.idData) do
        local _gui = maid:Add2(ItemProto:Clone())
        local ItemName = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="ItemName"})
        local ItemDescription = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="ItemDescription"})

        ItemName.Text = uiData.viewName
        ItemDescription.Text = uiData.description

        local Vpf = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="Vpf"})
        AssetsUtils.setModel(Vpf, "Tool", {
            assetId = id,
            toolType = "BasicTools",
            cameraProps = uiData.vpf,
            WorldModel = Vpf.WorldModel,
        })

        self.productIdGui[uiData.productId] = _gui
        do
            local BuyWithMoney_1 = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="BuyWithMoney_1"})
            local Price = SharedSherlock:find({"EzRef", "GetSync"}, {inst=BuyWithMoney_1, refName="Price"})
            Price.Text = ("%s"):format(uiData.price)

            local Btn = SharedSherlock:find({"EzRef", "GetSync"}, {inst=BuyWithMoney_1, refName="Button"})
            maid:Add2(Btn.Activated:Connect(function()
                local BuyItemRE = ComposedKey.getEvent(localPlayer, "BuyItem")
                if not BuyItemRE then return end
                BuyItemRE:FireServer(uiData.name)
            end))
        end

        do
            local BuyWithRobux = SharedSherlock:find({"EzRef", "GetSync"}, {inst=_gui, refName="BuyWithRobux"})
            if uiData.hasRobuxPrice then
                local Btn = SharedSherlock:find({"EzRef", "GetSync"}, {inst=BuyWithRobux, refName="Button"})
                maid:Add2(Btn.Activated:Connect(function()
                    local TryDeveloperPurchaseRE = ComposedKey.getEvent(ReplicatedStorage, "TryDeveloperPurchase")
                    if not TryDeveloperPurchaseRE then return end
                    TryDeveloperPurchaseRE:FireServer(uiData.productId)
                end))
            else
                BuyWithRobux.Visible = false
            end
        end

        _gui.Name = id
        _gui.Visible = true
        _gui.Parent = UpdateContainer
    end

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

function View:open(kwargs)
    local maid = self._maid:Add2(Maid.new(), "Open")

    maid:Add2(function()
        pageManager:close(GuiFrame, false)
    end)
    maid:Add(self:createGui())
    maid:Add(self:updateWithRobloxData())
    pageManager:open(GuiFrame, false)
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