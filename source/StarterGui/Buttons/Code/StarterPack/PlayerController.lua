local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")
local StarterPackFr = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="StarterPackFr"})
local BuyBtn = StarterPackFr:WaitForChild("BuyBtn")

local localPlayer = Players.LocalPlayer

local Controller = {}
Controller.__index = Controller
Controller.className = "StarterPackController"
Controller.TAG_NAME = Controller.className

function Controller.new(playerGuis)
    local self = {
        _maid = Maid.new(),
        playerGuis = playerGuis,
        player = playerGuis.player,
    }
    setmetatable(self, Controller)
    if not self:getFields() then return end
    self:handleStarterPack()
    return self
end

function Controller:handleStarterPack()
    StarterPackFr.Visible = false

    local function update(state)

        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateStarterPack")

        local offerData = Data.ProdOffers.ProdOffers.nameData[S.StarterPack]
        local offerId = offerData.id
        local offerState = state.run[offerId]
        if not offerState then return end

        uMaid:Add2(function()
            BuyBtn:RemoveTag("InflateDeflateGui")
            StarterPackFr.Visible = false
        end)
        StarterPackFr.Visible = true
        BuyBtn:AddTag("InflateDeflateGui")
        -- uMaid:Add2(BuyBtn.Activated:Connect(function()
        --     local productId = Data.DataStoreShared.DeveloperProducts.nameData["StarterPack"].productId
        --     local TryDeveloperPurchaseRE = ComposedKey.getEvent(ReplicatedStorage, "TryDeveloperPurchase")
        --     if not TryDeveloperPurchaseRE then return end
        --     TryDeveloperPurchaseRE:FireServer(productId)
        -- end))

    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "ProdOffers", "finishOffer"):Connect(update))
    self._maid:Add2(self.playerState:getEvent(S.Stores, "ProdOffers", "startOffer"):Connect(update))
    local state = self.playerState:get(S.Stores, "ProdOffers")
    update(state)
end

function Controller:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local char = localPlayer.Character
            if not (char and char.Parent) then return end
            local bindersData = {
                {"PlayerState", localPlayer},
                {"PlayerGuis", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return gui.Parent
        end,
        cooldown=1
    })
    return ok
end

function Controller:Destroy()
    self._maid:Destroy()
end

return Controller

