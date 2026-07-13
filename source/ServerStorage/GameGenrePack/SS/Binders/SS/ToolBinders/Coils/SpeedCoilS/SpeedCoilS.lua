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

local SpeedCoilS = {}
SpeedCoilS.__index = SpeedCoilS
SpeedCoilS.className = "SpeedCoil"
SpeedCoilS.TAG_NAME = SpeedCoilS.className

function SpeedCoilS.new(Tool)
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
    }
    setmetatable(self, SpeedCoilS)

    if not self:getFields() then return end

    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

local S = Data.Strings.Strings
function SpeedCoilS:setSpeed()
    local maid = Maid.new()
    local speedDelta = math.max(math.floor(0.1 * self.charParts.humanoid.WalkSpeed), 16)
    maid:Add(function()
        self.charParts.humanoid.WalkSpeed = self.charParts.humanoid.WalkSpeed - speedDelta
    end)
    self.charParts.humanoid.WalkSpeed = self.charParts.humanoid.WalkSpeed + speedDelta

    return maid
end

function SpeedCoilS:equip()
    local maid = self._maid:Add2(Maid.new(), "Equip")

    print("SpeedCoil 1")
    maid:Add(self:setSpeed())
end

function SpeedCoilS:unequip()
    self._maid:Remove("Equip")
end

function SpeedCoilS:activated()

end

function SpeedCoilS:deactivated()

end

function SpeedCoilS:getFields()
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

function SpeedCoilS:Destroy()
    self._maid:Destroy()
end

return SpeedCoilS