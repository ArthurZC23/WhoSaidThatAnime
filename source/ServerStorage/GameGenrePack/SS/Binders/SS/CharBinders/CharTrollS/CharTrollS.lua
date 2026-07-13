local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local Promise = Mod:find({"Promise", "Promise"})
local Bach = Mod:find({"Bach", "Bach"})
local BigBen = Mod:find({"Cronos", "BigBen"})

local Blur = Lighting.Blur

local camera = workspace.CurrentCamera
local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local CharTrollS = {}
CharTrollS.__index = CharTrollS
CharTrollS.className = "CharTroll"
CharTrollS.TAG_NAME = CharTrollS.className

local function setAttributes()

end
setAttributes()

function CharTrollS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharTrollS)

    if not self:getFields() then return end
    self:createSignals()
    self:addProximityPrompt()
    self:handleProximityPromt()
    self:handleBlind()
    self:handleFreeze()
    self:handleJumpScare()

    return self
end

local ServerStorage = game:GetService("ServerStorage")
local TryDeveloperPurchaseBE = ServerStorage.Bindables.Events:WaitForChild("TryDeveloperPurchase")
function CharTrollS:handleProximityPromt()
    self._maid:Add2(self.ProximityPrompt.Triggered:Connect(function(agentPlayer)
        -- local targetPlayer = self.player
        local trollData = Data.Troll.Troll.nameData["TrollFling"]
        local trollId = trollData.id

        self.TrollDeviceObj.RequestTrollSE:Fire(agentPlayer, trollId, self.player.Name)

        -- local agentPlayerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = agentPlayer})
        -- if not agentPlayerState then return end

        -- do
        --     local action = {
        --         name = "setTarget",
        --         data = {player = targetPlayer},
        --     }
        --     agentPlayerState:set(S.Session, "Troll", action)
        -- end
        -- local trollState = agentPlayerState:get(S.Stores, "Troll")
        -- local count = trollState.st[trollId]
        -- if count and count > 0 then
        --     do
        --         local action = {
        --             name = "remove",
        --             id = trollId,
        --             value = 1,
        --         }
        --         agentPlayerState:set(S.Stores, "Troll", action)
        --     end
        --     self[("%s"):format(trollData.handler)](self, self.playerState, trollData, self.char)
        -- else
        --     local productId = trollData.productId
        --     TryDeveloperPurchaseBE:Fire(agentPlayerState, productId)
        -- end
    end))
end

function CharTrollS:addProximityPrompt()
    local attach = self.RootRigAttachment

    self.ProximityPrompt = self._maid:Add2(GaiaShared.create("ProximityPrompt", {
        Parent = attach,
        ClickablePrompt = true,
        Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
        GamepadKeyCode = Enum.KeyCode.ButtonX,
        KeyboardKeyCode = Enum.KeyCode.E,
        MaxActivationDistance = 14,
        ActionText = "Fling",
        HoldDuration = 0.1,
        RequiresLineOfSight = false,
        Style = Enum.ProximityPromptStyle.Default,
        Enabled = false,
        Name = "PushPp",
    }))
end

function CharTrollS:handleBlind()

end

function CharTrollS:handleFreeze()
    local function update(state)
        local maid = self._maid:Add2(Maid.new(), "TrollFreeze")
        if not state.freeze.on then return end
        local prop = self.charProps.props[self.charParts.humanoid]
        if prop then
            local cause = "Troll"
            maid:Add2(function()
                prop:removeCause("WalkSpeed", cause)
                prop:removeCause("JumpPower", cause)
            end)
            prop:set("WalkSpeed", cause, 0)
            prop:set("JumpPower", cause, 0)
        end
        local Ice = maid:Add2(ReplicatedStorage.Assets.Models.Troll.Freeze[("Ice"):format()]:Clone())
        Ice:SetAttribute("transpDefault", 0.2)
        Ice.RigidConstraint.Attachment1 = ComposedKey.getFirstDescendant(self.char, {("HumanoidRootPart"):format(), "RootAttachment"})
        Ice.Parent = self.char
    end
    self._maid:Add(self.playerState:getEvent(S.Session, "Troll", "setFreeze"):Connect(update))
    local state = self.playerState:get(S.Session, "Troll")
    update(state)
end

function CharTrollS:handleJumpScare()

end

function CharTrollS:createSignals()
    return self._maid:Add(GaiaShared.createBinderSignals(self, self.char, {
        events = {},
    }))
end

local Devices = ReplicatedStorage.Devices
function CharTrollS:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            self.player = Players:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            local TrollDevice = ReplicatedStorage.Devices.TrollDevice
            self.TrollDeviceObj = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "TrollDevice", inst = TrollDevice})
            if not self.TrollDeviceObj then return end

            local bindersData = {
                {"CharParts", self.char},
                {"CharProps", self.char},
                {"PlayerState", self.player},
            }

            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            self.RootRigAttachment = ComposedKey.getFirstDescendant(self.charParts.hrp, {"RootRigAttachment"})
            if not self.RootRigAttachment then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent and self.char:HasTag(CharTrollS.TAG_NAME)
        end,
        cooldown=1
    })
    return ok
end

function CharTrollS:Destroy()
    self._maid:Destroy()
end

return CharTrollS

