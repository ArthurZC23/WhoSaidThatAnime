 local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local CasUtils = Mod:find({"UserInput", "CasUtils"})
local ClientSherlock = Mod:find({"Sherlocks", "Client"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})

local Proximity = {}
Proximity.__index = Proximity
Proximity.className = "Proximity"
Proximity.TAG_NAME = Proximity.className

local ACTIONS = {
    OPEN_1 = "Open 1 pet egg",
    OPEN_3 = "Open 3 pet eggs",
    OPEN_AUTO = "Open pet eggs automatically"
}

function Proximity.new(entity)
    local self = {
        _maid = Maid.new(),
        entity = entity,
        view = entity.view,
        uiGui = entity.view.uiGui,
    }
    setmetatable(self, Proximity)

    if not self:getFields() then return end

    local proximityPrompt = self.proximityPromptAttach.ProximityPrompt
    local maxActivationDistance = self.entity.RootModel:GetAttribute("maxActivationDistance")
    if maxActivationDistance then
        proximityPrompt.MaxActivationDistance = maxActivationDistance
    end
    self:handleProximityPrompt(proximityPrompt)

    return self
end

function Proximity:destroyNonEssentialButtons()
    self.open3Btn:Destroy()
    self.openAutoBtn:Destroy()
end

function Proximity:handleProximityPrompt(proximityPrompt)
    proximityPrompt.PromptShown:Connect(function(inputType)
        local maid = Maid.new()

        do
            maid:Add(self.open1Btn.Activated:Connect(function() self.entity:open1() end))

            ContextActionService:BindAction(
                ACTIONS.OPEN_1,
                CasUtils.InputBegin(
                    function() self.entity:open1() end),
                false,
                Enum.KeyCode.U,
                Enum.KeyCode.ButtonR2
            )

            maid:Add(function()
                ContextActionService:UnbindAction(ACTIONS.OPEN_1)
            end)
        end

        if self.currencyType == "Robux" then
            self:destroyNonEssentialButtons()
        else
            do
                maid:Add(self.open3Btn.Activated:Connect(function() self.entity:open3() end))

                ContextActionService:BindAction(
                    ACTIONS.OPEN_3,
                    CasUtils.InputBegin(
                        function() self.entity:open3() end),
                    false,
                    Enum.KeyCode.R,
                    Enum.KeyCode.ButtonL2
                )
            end

            do
                maid:Add(self.openAutoBtn.Activated:Connect(function() self.entity:openAuto() end))

                ContextActionService:BindActionAtPriority(
                    ACTIONS.OPEN_AUTO,
                    CasUtils.InputBegin(
                        function()
                            self.entity:openAuto()
                            return Enum.ContextActionResult.Sink
                        end),
                    false,
                    Enum.ContextActionPriority.Medium.Value,
                    Enum.KeyCode.T,
                    Enum.KeyCode.ButtonR1
                )
            end
            maid:Add(function()
                ContextActionService:UnbindAction(ACTIONS.OPEN_3)
                ContextActionService:UnbindAction(ACTIONS.OPEN_AUTO)
            end)
        end

        maid:Add(function()
            self.view.uiGui.Root.Visible = false
        end)

        maid:Add(self.view:handlePetDiscovery())

        maid:Add(proximityPrompt.PromptHidden:Connect(function()
            maid:Destroy()
        end))

        self.view.uiGui.Root.Visible = true
	end)
end

local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function Proximity:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.proximityPromptAttach = SharedSherlock:find({"EzRef", "Get"}, {inst=self.entity.RootModel, refName="PromptAttachment"})
            if not self.proximityPromptAttach then return end

            self.proximityPromptAttach = SharedSherlock:find({"EzRef", "Get"}, {inst=self.entity.RootModel, refName="PromptAttachment"})
            if not self.proximityPromptAttach then return end

            self.open1Btn = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.uiGui, refName="Open1Btn"})
            if not self.open1Btn then return end

            self.open3Btn = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.uiGui, refName="Open3Btn"})
            if not self.open3Btn then return end

            self.openAutoBtn = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.uiGui, refName="OpenAutoBtn"})
            if not self.openAutoBtn then return end

            return true
        end,
        keepTrying=function()
            return self.entity.RootModel.Parent and self.entity.RootModel:HasTag(self.entity.TAG_NAME)
        end,
        cooldown=nil
    })
end

function Proximity:Destroy()
    self._maid:Destroy()
end

return Proximity