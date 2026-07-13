local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local TableUtils = Mod:find({"Table", "Utils"})
local CharUtils = Mod:find({"CharUtils", "CharUtils"})

local localPlayer = Players.LocalPlayer

local function setAttributes()

end
setAttributes()

local CollectableToolC = {}
CollectableToolC.__index = CollectableToolC
CollectableToolC.className = "CollectableTool"
CollectableToolC.TAG_NAME = CollectableToolC.className

function CollectableToolC.new(Tool)
    if not (Tool:IsDescendantOf(workspace) or Tool:FindFirstAncestor("Backpack")) then return end
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableToolC)
    if not self:getTool() then return end

    local isLocalChar = CharUtils.isLocalChar(self.char)
    if not isLocalChar then return end

    if not self:getFields() then return end
    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

function CollectableToolC:equip()
    local maid = self._maid:Add2(Maid.new(), "Equip")

    local tag = "CollectableBaseSpot"
    maid:Add2(function()
        for _, inst in pairs(CollectionService:GetTagged(tag)) do
            local obj = SharedSherlock:find({"Binders", "getInstObj"}, {tag = tag, inst = inst})
            if not obj then return end
            obj:disableAddCollProximityPrompt()
        end
    end)

    for _, inst in pairs(CollectionService:GetTagged(tag)) do
        if inst:GetAttribute("collUid") then continue end
        local obj = SharedSherlock:find({"Binders", "getInstObj"}, {tag = tag, inst = inst})
        if not obj then return end
        obj:enableAddCollProximityPrompt()
    end
end

function CollectableToolC:unequip()
    self._maid:Remove("Equip")
end

function CollectableToolC:activated()

end

function CollectableToolC:deactivated()

end

function CollectableToolC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            do
                local bindersData = {
                    {"CharParts", self.char},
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

function CollectableToolC:getTool()
    return WaitFor.GetAsync({
        getter=function()
            do
                local bindersData = {
                    {"Tool", self.Tool},
                }
                if not BinderUtils.addBindersToTable(self, bindersData) then return end
            end
            self.char = self.tool.char
            self.handle = self.tool.handle

            return true
        end,
        keepTrying=function()
            return self.Tool.Parent
        end,
        cooldown=1
    })
end

function CollectableToolC:Destroy()
    self._maid:Destroy()
end

return CollectableToolC