local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local TableUtils = Mod:find({"Table", "Utils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local S = Data.Strings.Strings

local function setAttributes()

end
setAttributes()

local ToolBasicWeldS = {}
ToolBasicWeldS.__index = ToolBasicWeldS
ToolBasicWeldS.className = "ToolBasicWeld"
ToolBasicWeldS.TAG_NAME = ToolBasicWeldS.className

function ToolBasicWeldS.new(Tool)
    if not (Tool:IsDescendantOf(workspace) or Tool:FindFirstAncestor("Backpack")) then return end
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
    }
    setmetatable(self, ToolBasicWeldS)

    if not self:getFields() then return end
    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

function ToolBasicWeldS:setItemCFrame()
    local maid = Maid.new()
    self.handle.Anchored = false

    self.itemPart0 = ComposedKey.getFirstDescendant(self.char, {"RightHand"})
    self.attach0 = self.charAttachments.attachs["RightGripAttachment"]

    local GhostPart = maid:Add(GaiaShared.clone(ReplicatedStorage.Assets.Parts.GhostPart, {
        Anchored = false,
        Name = "ToolP",
        Parent = self.char,
    }))
    GhostPart:PivotTo(self.attach0.WorldCFrame)
    local attach1 = GaiaShared.create("Attachment", {
        Name = "A1",
        Parent = GhostPart,
    })

    GaiaShared.create("RigidConstraint", {
        Parent = GhostPart,
        Attachment0 = attach1,
        Attachment1 = self.attach0,
    })

    local motor = maid:Add(GaiaShared.create("Motor6D", {
        Part0 = GhostPart,
        Part1 = self.handle,
        C0 = CFrame.new(0, 0, 0),
        C1 = CFrame.new(0, 0, 0),
        Name = "ToolRoot",
        Parent = self.handle,
    }))
    maid:Add(function()
        motor:Destroy()
        self.Tool:PivotTo(self.Tool:GetPivot() + 1e3 * Vector3.yAxis)
    end)

    return maid
end

function ToolBasicWeldS:equip()
    local maid = self._maid:Add2(Maid.new(), "Equip")
    maid:Add(self:setItemCFrame())
end

function ToolBasicWeldS:unequip()
    self._maid:Remove("Equip")
end

function ToolBasicWeldS:activated()
    -- if self.active then return end
    -- self.active = true
    -- local maid = self._maid:Add2(Maid.new(), "Active")

    -- Promise.try(function()

    -- end)
    -- :catch(function(err)
    --     warn(tostring(err))
    -- end)
    -- :finally(function()
    --     self._maid:Remove("Active")
    -- end)
end

function ToolBasicWeldS:deactivated()

end

function ToolBasicWeldS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            do
                local bindersData = {
                    {"Tool", self.Tool},
                }
                if not BinderUtils.addBindersToTable(self, bindersData) then return end
            end
            self.player = self.tool.player
            self.char = self.tool.char
            self.handle = self.tool.handle

            do
                local bindersData = {
                    {"CharAttachments", self.char},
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

function ToolBasicWeldS:Destroy()
    self._maid:Destroy()
end

return ToolBasicWeldS