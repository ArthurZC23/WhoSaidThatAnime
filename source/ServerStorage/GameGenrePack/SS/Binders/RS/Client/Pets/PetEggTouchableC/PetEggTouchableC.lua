local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})

local localPlayer = Players.LocalPlayer

local PetEggTouchableC = {}
PetEggTouchableC.__index = PetEggTouchableC
PetEggTouchableC.TAG_NAME = "PetEggTouchable"
PetEggTouchableC.className = PetEggTouchableC.TAG_NAME

function PetEggTouchableC.new(RootModel)
    if not (RootModel:IsDescendantOf(workspace) or RootModel:GetAttribute("ForceBind")) then return end

	local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
	setmetatable(self, PetEggTouchableC)

    if not self:getFields() then return end
    self:setProximityPrompt()
    self:handleProximityPrompt()

	return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function PetEggTouchableC:setProximityPrompt()
    self.proxPrompt = self._maid:Add2(GaiaShared.create("ProximityPrompt", {
        Parent = self.Egg,
        ClickablePrompt = true,
        Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
        GamepadKeyCode = Enum.KeyCode.ButtonX,
        KeyboardKeyCode = Enum.KeyCode.E,
        MaxActivationDistance = 20,
        ActionText = "Hatch!",
        HoldDuration = 0.25,
        RequiresLineOfSight = false,
    }))
end

local PetsSafetyCheck = Mod:find({"Pets", "PetsSafetyCheck"})
local NotificationStreamSE = SharedSherlock:find({"Bindable", "async"}, {root=ReplicatedStorage, signal="NotificationStream"})

function PetEggTouchableC:handleProximityPrompt()
    self._maid:Add2(self.proxPrompt.Triggered:Connect(function(player)
        local quantity = 1
        local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = localPlayer})
        if not playerState then return end
        if not PetsSafetyCheck.canPlayerAcquireNewPets(playerState, quantity) then
            NotificationStreamSE:Fire({
                Text = ("Max pet capacity!"),
            })
            return
        end
        local HatchEggFreeRE = ComposedKey.getEvent(self.RootModel, "HatchEggFree")
        if not HatchEggFreeRE then return end
        HatchEggFreeRE:FireServer("open1", {emote = {
            id = "SpiderDance",
            dur = 7,
        }})
        -- self.proxPrompt:Destroy()
    end))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PetEggTouchableC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.Model = ComposedKey.getFirstDescendant(self.RootModel, {"Model"})
            if not self.Model then return end

            self.Egg = ComposedKey.getFirstDescendant(self.Model, {"Egg"})
            if not self.Egg then return end

            self.eggId = self.RootModel:GetAttribute("eggId")
            if not self.eggId then return end

            self.eggData = Data.Pets.PetsEggs[self.eggId]

            local bindersData = {
                {"PlayerState", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent and self.RootModel:HasTag(PetEggTouchableC.TAG_NAME)
        end,
        cooldown=nil
    })
end

function PetEggTouchableC:Destroy()
    self._maid:Destroy()
end

return PetEggTouchableC