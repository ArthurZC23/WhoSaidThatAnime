local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local S = Data.Strings.Strings

local function setAttributes()

end
setAttributes()

local FlashSpeedS = {}
FlashSpeedS.__index = FlashSpeedS
FlashSpeedS.className = "FlashSpeed"
FlashSpeedS.TAG_NAME = FlashSpeedS.className

function FlashSpeedS.new(Tool)
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
    }
    setmetatable(self, FlashSpeedS)

    if not self:getFields() then return end
    if not self:checkDuration() then return end
    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

function FlashSpeedS:checkDuration()
    local toolState = self.playerState:get(S.Stores, "Backpack").st[self.toolUid]
    local duration = toolState.duration or self.toolData.duration
    if duration <= 0 then
        do
            local action = {
                name = "remove",
                uid = self.toolUid,
            }
            self.playerState:set(S.Stores, "Backpack", action)
        end
        return
    end
    return true
end

function FlashSpeedS:setSpeed()
    local maid = Maid.new()
    local prop = self.charProps.props[self.charParts.humanoid]
    local basicToolId = self.Tool:GetAttribute("BasicToolsId")
    local toolData = Data.Tools.BasicTools.BasicTools.idData[basicToolId]
    local cause = "FlashSpeed"
    maid:Add(function()
        prop:removeCause("WalkSpeed", cause)
    end)
    prop:set("WalkSpeed", cause, toolData.speed)
    return maid
end

function FlashSpeedS:dress()
    local maid = Maid.new()

    local og = self.charParts.humanoid:GetAppliedDescription()
    maid:Add2(function()
        if not self.char.Parent then return end
        self.charParts.humanoid:ApplyDescription(og)
    end)
    local humanoidDescription = self.charParts.humanoid:GetAppliedDescription()
    humanoidDescription.RunAnimation = 124765145869332
    self.charParts.humanoid:ApplyDescription(humanoidDescription)

    return maid
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function FlashSpeedS:setVfx()
    local maid = Maid.new()

    local Particles = maid:Add2(ReplicatedStorage.Assets.Particles.Buffs[self.toolData.Particles]:Clone())
    Particles.Parent = self.charParts.boundingBox

    for _, attach in ipairs(self.attachs) do
        local Trail = maid:Add2(ReplicatedStorage.Assets.Trails[self.toolData.Trail]:Clone())
        local A0 = maid:Add2(GaiaShared.create("Attachment", {
            Position = attach.Position + 0.5 * Vector3.yAxis,
            Parent = attach.Parent,
        }))

        Trail.Attachment0 = A0
        Trail.Attachment1 = attach
        Trail.Parent = A0
    end

    return maid
end

function FlashSpeedS:setDuration()
    local maid = Maid.new()

    local toolState = self.playerState:get(S.Stores, "Backpack").st[self.toolUid]
    local duration = Data.Engine.Engine.gameConfig.toolDuration or toolState.duration
    maid:Add(BigBen.every(1, "Heartbeat", "time_", false):Connect(function()
        toolState = self.playerState:get(S.Stores, "Backpack").st[self.toolUid]
        duration = math.max(0, duration - 1)
        toolState.duration = duration
        do
            local action = {
                name = "setBackpack",
                uid = self.toolUid,
                data = toolState,
            }
            self.playerState:set(S.Stores, "Backpack", action)
        end
        if duration <= 0 then
            do
                local action = {
                    name = "remove",
                    uid = self.toolUid,
                }
                self.playerState:set(S.Stores, "Backpack", action)
            end
        end
    end))
    return maid
end

function FlashSpeedS:equip()
    local maid = self._maid:Add2(Maid.new(), "Equip")
    maid:Add(self:setSpeed())
    maid:Add(self:setVfx())
    maid:Add(self:dress())
    maid:Add(self:setDuration())
end

function FlashSpeedS:unequip()
    self._maid:Remove("Equip")
end

function FlashSpeedS:activated()

end

function FlashSpeedS:deactivated()

end

function FlashSpeedS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            do
                local bindersData = {
                    {"Tool", self.Tool},
                }
                if not BinderUtils.addBindersToTable(self, bindersData) then return end
            end
            self.char = self.tool.char
            self.player = self.tool.player

            do
                local bindersData = {
                    {"CharParts", self.char},
                    {"CharProps", self.char},
                    {"PlayerState", self.player},
                }
                if not BinderUtils.addBindersToTable(self, bindersData) then return end
            end
            self.toolData = Data.Tools.BasicTools.BasicTools.idData[self.Tool:GetAttribute("BasicToolsId")]

            self.toolUid = self.Tool:GetAttribute("backpackUid")
            if not self.toolUid then return end

            self.attachs = {
                ComposedKey.getFirstDescendant(self.char, {"LeftHand", "LeftWristRigAttachment"}),
                ComposedKey.getFirstDescendant(self.char, {"RightHand", "RightWristRigAttachment"}),
                ComposedKey.getFirstDescendant(self.char, {"LeftLowerLeg", "LeftAnkleRigAttachment"}),
                ComposedKey.getFirstDescendant(self.char, {"RightLowerLeg", "RightAnkleRigAttachment"}),
                ComposedKey.getFirstDescendant(self.char, {"Head", "FaceCenterAttachment"}),
            }
            if #self.attachs ~= 5 then return end

            return true
        end,
        keepTrying=function()
            return self.Tool.Parent
        end,
        cooldown=1
    })
end

function FlashSpeedS:Destroy()
    self._maid:Destroy()
end

return FlashSpeedS