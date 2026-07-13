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

local SaddleWormS = {}
SaddleWormS.__index = SaddleWormS
SaddleWormS.className = "SaddleWorm"
SaddleWormS.TAG_NAME = SaddleWormS.className

function SaddleWormS.new(Tool)
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
        monsterUids = {},
    }
    setmetatable(self, SaddleWormS)

    if not self:getFields() then return end
    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

function SaddleWormS:equip()
    local maid = self._maid:Add2(Maid.new(), "Equip")
    maid:Add2(function()
        self.char:SetAttribute("canRideWorm", nil)
    end)
    self.char:SetAttribute("canRideWorm", true)

    local function update()
        if maid.isDestroyed then return end
        local toolStash = self.playerState:get(S.Stores, "Backpack").st
        local toolState = toolStash[self.toolUid]
        self.Tool.Name = (("Ride Worm x%s"):format(toolState.qty))
        local uid = self.char:GetAttribute("isRidenWorm")
        if not uid then return end
        if self.monsterUids[uid] then return end
        self.monsterUids[uid] = true

        toolState.qty = toolState.qty - 1
        if toolState.qty <= 0 then
            do
                local action = {
                    name = "remove",
                    uid = self.toolUid,
                }
                self.playerState:set(S.Stores, "Backpack", action)
            end
        else
            self.Tool.Name = (("Ride Worm x%s"):format(toolState.qty))
            do
                local action = {
                    name = "setBackpack",
                    uid = self.toolUid,
                    data = toolState,
                }
                self.playerState:set(S.Stores, "Backpack", action)
            end
        end
    end
    maid:Add(self.char:GetAttributeChangedSignal("isRidenWorm"):Connect(update))
    update()
end

function SaddleWormS:unequip()
    self._maid:Remove("Equip")
end

function SaddleWormS:activated()

end

function SaddleWormS:deactivated()

end

function SaddleWormS:getFields()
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

            return true
        end,
        keepTrying=function()
            return self.Tool.Parent
        end,
        cooldown=1
    })
end

function SaddleWormS:Destroy()
    self._maid:Destroy()
end

return SaddleWormS