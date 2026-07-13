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
local TableUtils = Mod:find({"Table", "Utils"})

local localPlayer = Players.LocalPlayer

local function setAttributes()

end
setAttributes()

local DeveloperProductpProximityPromptC = {}
DeveloperProductpProximityPromptC.__index = DeveloperProductpProximityPromptC
DeveloperProductpProximityPromptC.className = "DeveloperProductpProximityPrompt"
DeveloperProductpProximityPromptC.TAG_NAME = DeveloperProductpProximityPromptC.className

function DeveloperProductpProximityPromptC.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, DeveloperProductpProximityPromptC)

    if not self:getFields() then return end
    self:createProximityPrompt()
    self:handleProximityPrompt()
    -- self:handleTouch()
    -- self:setView()

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function DeveloperProductpProximityPromptC:createProximityPrompt()
    self.proxPrompt = self._maid:Add2(GaiaShared.create("ProximityPrompt", {
        Parent = self.attach,
        ClickablePrompt = true,
        Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
        GamepadKeyCode = Enum.KeyCode.ButtonX,
        KeyboardKeyCode = Enum.KeyCode.E,
        MaxActivationDistance = 20,
        ActionText = "Buy!",
        HoldDuration = 0.25,
        RequiresLineOfSight = false,
    }))
end

function DeveloperProductpProximityPromptC:handleProximityPrompt()
    self._maid:Add2(self.proxPrompt.Triggered:Connect(function()
        local productId = Data.DataStoreShared.DeveloperProducts.idData[self.devProduct].productId
        local TryDeveloperPurchaseRE = ComposedKey.getEvent(ReplicatedStorage, "TryDeveloperPurchase")
        if not TryDeveloperPurchaseRE then return end
        TryDeveloperPurchaseRE:FireServer(productId)
    end))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function DeveloperProductpProximityPromptC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.devProduct = self.RootModel:GetAttribute("devProduct")
            if not self.devProduct then return end

            self.attach = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="ProximityPromptAttach"})
            if not self.attach then return end

            local bindersData = {
                {"PlayerState", localPlayer},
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

function DeveloperProductpProximityPromptC:Destroy()
    self._maid:Destroy()
end

return DeveloperProductpProximityPromptC