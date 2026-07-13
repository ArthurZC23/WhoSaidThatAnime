local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local TableUtils = Mod:find({"Table", "Utils"})
local PlayerUtils = Mod:find({"PlayerUtils", "PlayerUtils"})

local function setAttributes()

end
setAttributes()

local CharFlashAdminS = {}
CharFlashAdminS.__index = CharFlashAdminS
CharFlashAdminS.className = "CharFlashAdmin"
CharFlashAdminS.TAG_NAME = CharFlashAdminS.className

function CharFlashAdminS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharFlashAdminS)

    if not self:getFields() then return end
    self:setSpeed()
    self:dress()
    self:setVfx()

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function CharFlashAdminS:setVfx()
    local Particles = self._maid:Add2(ReplicatedStorage.Assets.Particles.Buffs[self.flashData.Particles]:Clone())
    Particles.Parent = self.charParts.boundingBox

    for _, attach in ipairs(self.attachs) do
        local Trail = self._maid:Add2(ReplicatedStorage.Assets.Trails[self.flashData.Trail]:Clone())
        local A0 = self._maid:Add2(GaiaShared.create("Attachment", {
            Position = attach.Position + 0.5 * Vector3.yAxis,
            Parent = attach.Parent,
        }))
        Trail.Attachment0 = A0
        Trail.Attachment1 = attach
        Trail.Parent = A0
    end
end

function CharFlashAdminS:dress()
    local og = self.charParts.humanoid:GetAppliedDescription()
    self._maid:Add2(function()
        if not self.char.Parent then return end
        self.charParts.humanoid:ApplyDescription(og)
    end)
    local humanoidDescription = self.charParts.humanoid:GetAppliedDescription()
    humanoidDescription.Pants = self.flashData.Pants
    humanoidDescription.Shirt = self.flashData.Shirt
    humanoidDescription.RunAnimation = 124765145869332
    self.charParts.humanoid:ApplyDescription(humanoidDescription)
end

function CharFlashAdminS:setSpeed()
    local prop = self.charProps.props[self.charParts.humanoid]
    local cause = "AdminBuff"
    self._maid:Add(function()
        prop:removeCause("WalkSpeed", cause)
    end)
    prop:set("WalkSpeed", cause, self.flashData.speed)
end


local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharFlashAdminS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.player = PlayerUtils:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            local bindersData = {
                {"CharParts", self.char},
                {"CharProps", self.char},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            self.flashId = self.player:GetAttribute("flashId")
            if not self.flashId then return end
            -- if RunService:IsStudio() then
            --     self.flashId = "2"
            -- end

            self.attachs = {
                ComposedKey.getFirstDescendant(self.char, {"LeftHand", "LeftWristRigAttachment"}),
                ComposedKey.getFirstDescendant(self.char, {"RightHand", "RightWristRigAttachment"}),
                ComposedKey.getFirstDescendant(self.char, {"LeftLowerLeg", "LeftAnkleRigAttachment"}),
                ComposedKey.getFirstDescendant(self.char, {"RightLowerLeg", "RightAnkleRigAttachment"}),
                ComposedKey.getFirstDescendant(self.char, {"Head", "FaceCenterAttachment"}),
            }
            if #self.attachs ~= 5 then return end


            self.flashData = Data.AdminEvents.Flash.Flash.idData[self.flashId]

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=nil
    })
end

function CharFlashAdminS:Destroy()
    self._maid:Destroy()
end

return CharFlashAdminS