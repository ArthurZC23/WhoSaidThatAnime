local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local Promise = Mod:find({"Promise", "Promise"})
local CharUtils = Mod:find({"CharUtils", "CharUtils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})

local camera = workspace.CurrentCamera

local CharRagdollC = {}
CharRagdollC.__index = CharRagdollC
CharRagdollC.className = "CharRagdoll"
CharRagdollC.TAG_NAME = CharRagdollC.className

function CharRagdollC.new(char)
    local isLocalChar = CharUtils.isLocalChar(char)
    if not isLocalChar then return end

    local self = {
        char = char,
        _maid = Maid.new(),
        ragdollOn = false,
    }
    setmetatable(self, CharRagdollC)

    if not self:getFields() then return end
    self:handleSetRagdoll()

    return self
end

function CharRagdollC:handleSetRagdoll()
    self.SetRagdollRE.OnClientEvent:Connect(function(isRagdoll, kwargs)
        self:setRagdoll(isRagdoll, kwargs)
    end)
end

function CharRagdollC:setRagdoll(isRagdoll, kwargs)
    if self.char:GetAttribute("Dead") and (not isRagdoll) then return end
    kwargs = kwargs or {}
    if isRagdoll then
        if self.ragdollOn then return end
        self.ragdollOn = true
        --
        -- self.charMovement:lockMovementInput()
        --

        if kwargs.Impulse then
            self.charParts.hrp:ApplyImpulse(kwargs.Impulse.mag * kwargs.Impulse.dir)
        end

        if kwargs.AngularImpulse then
            local magnitude = kwargs.AngularImpulse
            local random = Random.new()
            local vec = Vector3.new(
                random:NextNumber(),
                random:NextNumber(),
                random:NextNumber()
            ).Unit
            self.charParts.hrp:ApplyAngularImpulse(magnitude * vec)
        end
        -- camera.CameraSubject = self.charParts.head
        self.charParts.humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
        local humanoidState = kwargs.humanoidState or Enum.HumanoidStateType.Ragdoll
        self.charParts.humanoid:ChangeState(humanoidState)
        -------------------
        -- CollectionService:RemoveTag(self.char, "CharCoreAnimationsR6")
        -- self.char:RemoveTag("CharCoreAnimationsR15")
        -------------------
        for _, track in pairs(self.charParts.animator:GetPlayingAnimationTracks()) do
            track:Stop(0)
            -- Promise.fromEvent(track.DidLoop)
            --     :timeout(1)
            --     :finally(function()
            --         track:Stop(0)
            --     end)
        end
        for _, desc in ipairs(self.char:GetDescendants()) do
            if desc:IsA("Motor6D") and desc.Parent:GetAttribute("charLimb") then
                desc.Enabled = false
            elseif desc:IsA("BallSocketConstraint") then
                desc.Enabled = true
            end
        end
        self._maid:Add2(function()
            self.ragdollOn = false
            --
            -- self.charMovement:unlockMovementInput()
            --
            -- camera.CameraSubject = self.charParts.humanoid
            self.charParts.humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
            self.charParts.humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
            -------------------
            -- CollectionService:AddTag(self.char, "CharCoreAnimationsR6")
            -- self.char:AddTag("CharCoreAnimationsR15")
            -------------------

            for _, desc in ipairs(self.char:GetDescendants()) do
                if desc:IsA("Motor6D") and desc.Parent:GetAttribute("charLimb") then
                    desc.Enabled = true
                elseif desc:IsA("BallSocketConstraint") then
                    desc.Enabled = false
                end
            end
            for _, track in pairs(self.charParts.animator:GetPlayingAnimationTracks()) do
                track:Stop(0)
            -- Promise.delay(4)
            -- :finally(function()
            --     track:Stop(0)
            -- end)
            end
        end, "Ragdoll")
    else
        self._maid:Remove("Ragdoll")
    end
end

function CharRagdollC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            self.player = Players:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            local bindersData = {
                {"CharState", self.char},
                {"CharParts", self.char},
                {"CharProps", self.char},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            self.SetRagdollRE = ComposedKey.getFirstDescendant(self.char, {"Remotes", "Events", "SetRagdoll"})
            if not self.SetRagdollRE then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent and self.char:HasTag(CharRagdollC.TAG_NAME)
        end,
        cooldown=nil
    })
    return ok
end

function CharRagdollC:Destroy()
    self._maid:Destroy()
end

return CharRagdollC