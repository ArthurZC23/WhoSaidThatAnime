local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local function setAttributes()

end
setAttributes()

local MutatorItemS = {}
MutatorItemS.__index = MutatorItemS
MutatorItemS.className = "MutatorItem"
MutatorItemS.TAG_NAME = MutatorItemS.className

function MutatorItemS.new(Tool)
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
    }
    setmetatable(self, MutatorItemS)

    if not self:getFields() then return end
    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})

function MutatorItemS:equip()
    local maid = self._maid:Add2(Maid.new(), "Equip")

end

function MutatorItemS:unequip()
    self._maid:Remove("Equip")
end

function MutatorItemS:activated()

end

function MutatorItemS:deactivated()

end

function MutatorItemS:getFields()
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

function MutatorItemS:Destroy()
    self._maid:Destroy()
end

return MutatorItemS