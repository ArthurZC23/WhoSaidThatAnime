local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local LocalDebounce = Mod:find({"Debounce", "Local"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local GaiaShared = Mod:find({"Gaia", "Shared"})

local MorphPhyC = {}
MorphPhyC.__index = MorphPhyC
MorphPhyC.className = "MorphPhy"
MorphPhyC.TAG_NAME = MorphPhyC.className

function MorphPhyC.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, MorphPhyC)
    if not self:getFields() then return end
    self:dress()
    self:setGui()
    self:addProximityPrompt()
    self:handleProximityPrompt()

    return self
end

function MorphPhyC:dress()
    if self.morphId == "0" then return end
    -- print("morphId", self.morphId, typeof(Data.Appearance.Morphs.Morphs.idData[self.morphId]))
    self.Morph = self._maid:Add2(Data.Appearance.Morphs.Morphs.idData[self.morphId].model:Clone())
    self.Morph:PivotTo(self.MorphProto:GetPivot())
    self.Morph.Parent = self.MorphProto.Parent
    self.MorphProto:Destroy()
    self.Morph.HumanoidRootPart.Anchored = false
    task.delay(10, function()
        self.Morph.HumanoidRootPart.Anchored = true
    end)
    self.attach = ComposedKey.getFirstDescendant(self.Morph, {"HumanoidRootPart", "RootAttachment"})
end

function MorphPhyC:setGui()
    local TextLabel = ComposedKey.getFirstDescendant(self.RootModel, {"Gui", "SurfaceGui", "TextLabel"})
    local data = Data.Appearance.Morphs.Morphs.idData[self.morphId]
    if TextLabel then
        if self.morphId ~= "0" then
            TextLabel.Text = ("%s"):format(data.prettyName)
        else
            TextLabel.Text = ("Reset")
        end
    end
end

function MorphPhyC:addProximityPrompt()
    self.ProximityPrompt = self._maid:Add2(GaiaShared.create("ProximityPrompt", {
        Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
        HoldDuration = 0.25,
        MaxActivationDistance = 10,
        ActionText = "Morph",
        RequiresLineOfSight = false,
        Parent = self.attach,
    }))
end

local localPlayer = Players.LocalPlayer
function MorphPhyC:handleProximityPrompt()
    self._maid:Add2(self.ProximityPrompt.Triggered:Connect(function(player)
        -- local team = player:GetAttribute("team")
        -- if team ~= "human" then return end
        if not localPlayer:GetAttribute("FreeMorphs") then
            local NotificationStreamSE = SharedSherlock:find({"Bindable", "async"}, {root=ReplicatedStorage, signal="NotificationStream"})
            NotificationStreamSE:Fire({
                Text = ("Wait timer to get FREE MORPHS!"),
            })
            return
        end
        local ChangeMorphRE = ComposedKey.getEvent(player, "ChangeMorph")
        if not ChangeMorphRE then return end
        ChangeMorphRE:FireServer(self.morphId)
    end))
end

local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local localPlayer = Players.LocalPlayer

function MorphPhyC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.attach = ComposedKey.getFirstDescendant(self.RootModel, {"Morph", "HumanoidRootPart", "RootAttachment"})
            if not self.attach then return end

            self.morphId = self.RootModel:GetAttribute("morphId")
            if not self.morphId then return end

            self.MorphProto = self.RootModel:FindFirstChild("Morph")
            if not self.MorphProto then return end

            local bindersData = {
                {"PlayerGuis", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=1
    })
end

function MorphPhyC:Destroy()
    self._maid:Destroy()
end

return MorphPhyC