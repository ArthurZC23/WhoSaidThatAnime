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

local ToolGamePassCheckS = {}
ToolGamePassCheckS.__index = ToolGamePassCheckS
ToolGamePassCheckS.className = "ToolGamePassCheck"
ToolGamePassCheckS.TAG_NAME = ToolGamePassCheckS.className

function ToolGamePassCheckS.new(Tool)
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
    }
    setmetatable(self, ToolGamePassCheckS)

    if not self:getFields() then return end

    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

local S = Data.Strings.Strings
function ToolGamePassCheckS:equip()
    local maid = self._maid:Add2(Maid.new(), "Equip")

    if self.player:GetAttribute(self.gamepass) then return end

    task.defer(function()
        self.charParts.humanoid:UnequipTools()
    end)

    local PurchaseGpSE = SharedSherlock:find({"Bindable", "sync"}, {root = ReplicatedStorage, signal = "PurchaseGp"})
    if not PurchaseGpSE then return end
    PurchaseGpSE:Fire(self.player, Data.GamePasses.GamePasses.nameToData[self.gamepass].id)
end

function ToolGamePassCheckS:unequip()
    self._maid:Remove("Equip")
end

function ToolGamePassCheckS:activated()

end

function ToolGamePassCheckS:deactivated()

end

function ToolGamePassCheckS:getFields()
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

            local toolType = self.Tool:GetAttribute("toolType")
            if not toolType then return end
            local toolId = self.Tool:GetAttribute(("%sId"):format(toolType))
            if not toolId then return end
            self.toolData = Data.Tools[toolType][toolType].idData[toolId]

            self.gamepass = self.toolData.gamepass
            if not self.gamepass then return end

            return true
        end,
        keepTrying=function()
            return self.Tool.Parent
        end,
        cooldown=1
    })
end

function ToolGamePassCheckS:Destroy()
    self._maid:Destroy()
end

return ToolGamePassCheckS