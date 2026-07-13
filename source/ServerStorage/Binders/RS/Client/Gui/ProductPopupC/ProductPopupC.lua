local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local localPlayer = Players.LocalPlayer

local binderPlayerGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerGameState"})
local playerGameState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binderPlayerGameState, inst=localPlayer})

local function setAttributes()

end
setAttributes()

local ProductPopupC = {}
ProductPopupC.__index = ProductPopupC
ProductPopupC.className = "ProductPopup"
ProductPopupC.TAG_NAME = ProductPopupC.className

function ProductPopupC.new(RootGui)
    local self = {
        RootGui = RootGui,
        _maid = Maid.new(),
    }
    setmetatable(self, ProductPopupC)

    if not self:getFields() then return end
    self:setView()
    self:setButtons()
    self:handleUx()
    self:handlePurchase()

    return self
end

function ProductPopupC:handlePurchase()
    local function update()
        if self._maid.isDestroyed then return end
        self.RootGui:Destroy()
    end
    self._maid:Add(self.playerState:getEvent(S.Stores, "GamePasses", "addGamePass"):Connect(update))
end

function ProductPopupC:setView()
    if self.productType == "GamePass" then
        self._maid:Add(self:updateGpWithRobloxData())
    end
end

local TableUtils = Mod:find({"Table", "Utils"})
function ProductPopupC:updateGpWithRobloxData()
    local maid = Maid.new()
    local function update(state)
        local data = state[self.productId]
        if not data then return end
        TableUtils.setInstance(self.Thumbnail, {Image = data.thumbnail})
        self.ProductName.Text = data.prettyName
    end
    maid:Add(playerGameState:getEvent("Session", "GamePasses", "addGamePass"):Connect(update))
    update(playerGameState:get("Session", "GamePasses"))

    return maid
end

local Promise = Mod:find({"Promise", "Promise"})
local PurchaseGpRE = ComposedKey.getEvent(ReplicatedStorage, "PurchaseGp")
function ProductPopupC:setButtons()
    self._maid:Add(self.YesButton.Activated:Connect(function()
        if self.productType == "GamePass" then
            PurchaseGpRE:FireServer(self.productId)
        end
    end))
    self._maid:Add(self.NoButton.Activated:Connect(function()
        self.RootGui:Destroy()
    end))
    local lifetime = 8
    if RunService:IsStudio() then
        lifetime = 100
    end
    self._maid:Add(Promise.delay(lifetime):andThen(function()
        self.RootGui:Destroy()
    end))
end

local TweenGroup = Mod:find({"Tween", "TweenGroup"})
local TweenService = game:GetService("TweenService")
local ButtonsUx = require(ReplicatedStorage.Ux.Buttons)
function ProductPopupC:handleUx()
    for i, Button in ipairs({self.YesButton, self.NoButton}) do
        self._maid:Add2(ButtonsUx.addUx(Button, {
            dilatation = {
                expandFactor = {
                    X=1.1,
                    Y=1.1,
                }
            }
        }))
    end

    local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, true, 0)
    local goal = {
        Rotation = 180,
    }
    local tweens = {
        TweenService:Create(self.ProductNameGradient, tweenInfo, goal),
        TweenService:Create(self.BackgroundGradient, tweenInfo, goal)
    }
    local tweenGroup = TweenGroup.new(tweens)
    self._maid:Add(function()
        for _, tween in pairs(tweens) do
            tween:Cancel()
            tween:Destroy()
        end
    end)
    tweenGroup:Play()
end

function ProductPopupC:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            local bindersData = {
                {"PlayerState", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            self.productId = self.RootGui:GetAttribute("productId")
            if not self.productId then return end

            self.productType = self.RootGui:GetAttribute("productType")
            if not self.productType then return end

            self.Thumbnail = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootGui, refName="Thumbnail"})
            if not self.Thumbnail then return end

            self.ProductName = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootGui, refName="ProductName"})
            if not self.ProductName then return end

            self.YesButton = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootGui, refName="YesButton"})
            if not self.YesButton then return end

            self.NoButton = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootGui, refName="NoButton"})
            if not self.NoButton then return end

            self.ProductNameGradient = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootGui, refName="ProductNameGradient"})
            if not self.ProductNameGradient then return end

            self.BackgroundGradient = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootGui, refName="BackgroundGradient"})
            if not self.BackgroundGradient then return end

            return true
        end,
        keepTrying=function()
            return self.RootGui.Parent
        end,
    })
    return ok
end

function ProductPopupC:Destroy()
    self._maid:Destroy()
end

return ProductPopupC