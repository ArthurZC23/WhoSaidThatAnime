local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Promise = Mod:find({"Promise", "Promise"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local ButtonsUx = require(ReplicatedStorage.Ux.Buttons)
local GuiClasses = Mod:find({"Gui", "GuiClasses"})
local GridLayout = require(GuiClasses.Layout.Grid.Grid)
local AssetsUtils = Mod:find({"Assets", "Shared", "Utils"})
local Debounce = Mod:find({"Debounce", "Debounce"})
local ViewUtils = Mod:find({"Gui", "ViewUtils"})

local localPlayer = Players.LocalPlayer
local ClientSherlock = Mod:find({"Sherlocks", "Client"})
local pageManager = ClientSherlock:find({"PageManager", "FrontPage"})

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")
local GuiFrame = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="GuiFrame"})
local PriceFr = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="PriceFr"})
local PriceButton = SharedSherlock:find({"EzRef", "Get"}, {inst=PriceFr, refName="Button"})

local View = {}
View.__index = View
View.className = "StarterPackView"
View.TAG_NAME = View.className

local function setAttributes()

end
setAttributes()

function View.new(controller)
    local self = {
        _maid = Maid.new(),
        controller = controller,
        playerState = controller.playerState,
    }
    setmetatable(self, View)
    if not self:getFields() then return end
    self:handleAutoOpen()

    return self
end

function View:handleAutoOpen()
    self._maid:Add2(Promise.delay(5):andThen(function()
        local state = self.playerState:get(S.Stores, "ProdOffers")
        local offerData = Data.ProdOffers.ProdOffers.nameData[S.StarterPack]
        local offerId = offerData.id
        local offerState = state.run[offerId]
        if not offerState then return end
        self:open()
    end), "AutoOpen")
end

function View:createGui()
    local maid = Maid.new()

    self._maid:Add2(PriceButton.Activated:Connect(function()
        local productId = Data.DataStoreShared.DeveloperProducts.nameData["StarterPack"].productId
        local TryDeveloperPurchaseRE = ComposedKey.getEvent(ReplicatedStorage, "TryDeveloperPurchase")
        if not TryDeveloperPurchaseRE then return end
        TryDeveloperPurchaseRE:FireServer(productId)
    end))

    return maid
end

pageManager:addGui(GuiFrame)
function View:open()
    self._maid:Remove("AutoOpen")
    local maid = self._maid:Add2(Maid.new(), "Open")
    maid:Add2(Promise.fromEvent(self.playerState:getEvent(S.Stores, "ProdOffers", "finishOffer"), function(state, action)
        return action.reason == "p"
    end)
    :andThen(function()
        self:close()
    end))
    maid:Add(self:createGui())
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