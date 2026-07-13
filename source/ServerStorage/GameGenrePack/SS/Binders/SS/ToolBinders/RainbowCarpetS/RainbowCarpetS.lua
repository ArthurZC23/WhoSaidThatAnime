local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local TableUtils = Mod:find({"Table", "Utils"})

local function setAttributes()

end
setAttributes()

local RainbowCarpetS = {}
RainbowCarpetS.__index = RainbowCarpetS
RainbowCarpetS.className = "RainbowCarpet"
RainbowCarpetS.TAG_NAME = RainbowCarpetS.className

function RainbowCarpetS.new(Tool)
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
    }
    setmetatable(self, RainbowCarpetS)

    if not self:getFields() then return end

    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

local S = Data.Strings.Strings
function RainbowCarpetS:equip()
    local maid = self._maid:Add2(Maid.new(), "Equip")
end

function RainbowCarpetS:unequip()
    self._maid:Remove("Equip")
end

function RainbowCarpetS:activated()

end

function RainbowCarpetS:deactivated()

end

function RainbowCarpetS:getFields()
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
                }
                if not BinderUtils.addBindersToTable(self, bindersData) then return end
            end

            return true
        end,
        keepTrying=function()
            return self.Tool.Parent
        end,
        cooldown=1
    })
end

function RainbowCarpetS:Destroy()
    self._maid:Destroy()
end

return RainbowCarpetS