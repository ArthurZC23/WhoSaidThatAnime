local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local NotificationStreamSE = SharedSherlock:find({"Bindable", "async"}, {root=ReplicatedStorage, signal="NotificationStream"})

local localPlayer = Players.LocalPlayer

local function setAttributes()

end
setAttributes()

local ShopPhyC = {}
ShopPhyC.__index = ShopPhyC
ShopPhyC.className = "ShopPhy"
ShopPhyC.TAG_NAME = ShopPhyC.className

function ShopPhyC.new(RootModel)
    if not RootModel:IsDescendantOf(workspace) then return end
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, ShopPhyC)

    if not self:getFields() then return end
    self:handleOpenShopGui()

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function ShopPhyC:handleOpenShopGui()

    self._maid:Add2(self.ProximityPromptOpenShop.PromptHidden:Connect(function()
        if self.Highlight then self.Highlight:Destroy() end
    end))
    self._maid:Add2(self.ProximityPromptOpenShop.PromptShown:Connect(function()
        self.Highlight = self._maid:Add2(GaiaShared.create("Highlight", {
            Adornee = self.Npc,
            Enabled = true,
            Parent = self.Npc,
            FillTransparency = 1,
        }))
    end))
    self._maid:Add2(self.ProximityPromptOpenShop.Triggered:Connect(function()
        if self.RootModel:GetAttribute("playerId") and self.RootModel:GetAttribute("playerId") ~= localPlayer.UserId then
            NotificationStreamSE:Fire({
                Text = (self.RootModel:GetAttribute("shopNotOpenMessage") or "This is not your base shop!"),
            })
            return
        end
        local openBtnLikeEvent = SharedSherlock:find({"Bindable", "sync"}, {root=ReplicatedStorage, signal=self.shopName})
        if not openBtnLikeEvent then return end
        openBtnLikeEvent:Fire(true)
    end))
end

function ShopPhyC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.shopName = self.RootModel:GetAttribute("shopName")
            if not self.shopName then return end

            self.Npc = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="Npc"})
            if not self.Npc then return end

            self.ProximityPromptOpenShop = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="ProximityPromptOpenShop"})
            if not self.ProximityPromptOpenShop then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function ShopPhyC:Destroy()
    self._maid:Destroy()
end

return ShopPhyC