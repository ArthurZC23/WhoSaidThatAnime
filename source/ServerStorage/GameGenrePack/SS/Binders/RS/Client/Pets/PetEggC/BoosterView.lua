local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")


local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Data = Mod:find({"Data", "Data"})
local BoostsUi = Data.Boosts.UI
local BoostsEggUi = BoostsUi.egg
local TableUtils = Mod:find({"Table", "Utils"})

local ClientSherlock = Mod:find({"Sherlocks", "Client"})

local player = Players.LocalPlayer
local binder = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerState"})
local playerState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binder, inst=player})

local TryDeveloperPurchaseRE = ReplicatedStorage.Remotes.Events:WaitForChild("TryDeveloperPurchase")

local BoosterView = {}
BoosterView.__index = BoosterView
BoosterView.className = "BoosterView"
BoosterView.TAG_NAME = BoosterView.className

function BoosterView.new(view)
    local self = {
        _maid = Maid.new(),
        view = view,
        entity = view.entity,
    }
    setmetatable(self, BoosterView)

    if not self:getFields() then return end

    self:addBoostersView()
    self:updateBoostView()
    self:purchaseMoreBoost()

    return self
end

function BoosterView:purchaseMoreBoost()
    for _, child in ipairs(self.boostsFr:GetChildren()) do
        if
            not child:IsA("GuiObject")
            or child.Name == "Header"
        then continue end
        child.Boost.Activated:Connect(function()
            if child.Boost.Off.Visible then
                TryDeveloperPurchaseRE:FireServer(child:GetAttribute("ProductId"))
            end
        end)
    end
end

function BoosterView:updateBoostView()
    local function update(state)
        for _, child in ipairs(self.boostsFr:GetChildren()) do
            if
                not child:IsA("GuiObject")
                or child.Name == "Header"
            then continue end
            child.Boost.On.Visible = (state[child.Name] ~= nil)
            child.Boost.Off.Visible = (state[child.Name] == nil)
        end
    end
    playerState:getEvent("Stores", "Boosts", "removeBoost"):Connect(function(state, action)
        update(state)
    end)
    playerState:getEvent("Stores", "Boosts", "addBoost"):Connect(function(state, action)
        update(state)
    end)
    update(playerState:get("Stores", "Boosts"))
end

function BoosterView:addBoostersView()

    local boostTemplate = self.boostsFr:WaitForChild("BoostTemplate")

    for _, data in pairs(BoostsEggUi) do
        local boost = boostTemplate:Clone()
        TableUtils.setInstance(boost, data.instance)
        boost:SetAttribute("ProductId", data.developerProduct["id"])
        boost.Parent = self.boostsFr
    end
    boostTemplate:Destroy()
end

local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function BoosterView:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.boostsFr = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.view.uiGui, refName="BoostsFrame"})
            if not self.boostsFr then return end

            return true
        end,
        keepTrying=function()
            return self.entity.RootModel.Parent and self.entity.RootModel:HasTag(self.entity.TAG_NAME)
        end,
        cooldown=nil
    })
end

function BoosterView:Destroy()
    self._maid:Destroy()
end

return BoosterView