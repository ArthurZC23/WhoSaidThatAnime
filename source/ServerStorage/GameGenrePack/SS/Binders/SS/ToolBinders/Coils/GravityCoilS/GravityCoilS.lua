local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local function setAttributes()

end
setAttributes()

local GravityCoilS = {}
GravityCoilS.__index = GravityCoilS
GravityCoilS.className = "GravityCoil"
GravityCoilS.TAG_NAME = GravityCoilS.className

function GravityCoilS.new(Tool)
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
    }
    setmetatable(self, GravityCoilS)

    if not self:getFields() then return end
    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function GravityCoilS:setAntiGravity()
    local maid = Maid.new()

    maid:Add(GaiaShared.create("VectorForce", {
        Force = self.charParts.hrp.AssemblyMass *  0.75 * workspace.Gravity * Vector3.yAxis,
        ApplyAtCenterOfMass = true,
        RelativeTo = Enum.ActuatorRelativeTo.World,
        Attachment0 = self.attach,
        Parent = self.charParts.hrp,
    }))

    return maid
end

function GravityCoilS:equip()
    local maid = self._maid:Add2(Maid.new(), "Equip")
    maid:Add(self:setAntiGravity())
end

function GravityCoilS:unequip()
    self._maid:Remove("Equip")
end

function GravityCoilS:activated()

end

function GravityCoilS:deactivated()

end

function GravityCoilS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            do
                local bindersData = {
                    {"Tool", self.Tool},
                }
                if not BinderUtils.addBindersToTable(self, bindersData) then return end
            end
            self.char = self.tool.char

            do
                local bindersData = {
                    {"CharParts", self.char},
                    {"CharProps", self.char},
                }
                if not BinderUtils.addBindersToTable(self, bindersData) then return end
            end
            
            self.attach = ComposedKey.getFirstDescendant(self.charParts.hrp, {"RootAttachment"})
            if not self.attach then return end

            return true
        end,
        keepTrying=function()
            return self.Tool.Parent
        end,
        cooldown=1
    })
end

function GravityCoilS:Destroy()
    self._maid:Destroy()
end

return GravityCoilS