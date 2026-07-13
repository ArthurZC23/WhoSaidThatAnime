local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local TableUtils = Mod:find({"Table", "Utils"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local S = Data.Strings.Strings

local Promise = Mod:find({"Promise", "Promise"})

local function setAttributes()

end
setAttributes()

local CollectableToolS = {}
CollectableToolS.__index = CollectableToolS
CollectableToolS.className = "CollectableTool"
CollectableToolS.TAG_NAME = CollectableToolS.className

function CollectableToolS.new(Tool)
    if not (Tool:IsDescendantOf(workspace) or Tool:FindFirstAncestor("Backpack")) then return end
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableToolS)

    if not self:getFields() then return end
    self:loadSounds()
    self:createRemotes()
    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

function CollectableToolS:loadSounds()
    self.sounds = {}
    for _, soundData in ipairs({
        -- {name = "Swing", sound = ReplicatedStorage.Assets.Sounds.Tools.Swing},
    }) do
        local sound = self._maid:Add2(soundData.sound:Clone())
        sound.Parent = self.handle
        self.sounds[soundData.name] = sound
    end
end

function CollectableToolS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.tool.tool, {
        events = {},
        functions = {},
    }))
end

function CollectableToolS:equip()
    local maid = self._maid:Add2(Maid.new(), "Equip")
    maid:Add2(function()
        self.player:SetAttribute("eqCollAid", nil)
        self.player:SetAttribute("eqCollBackpackUid", nil)
    end)
    self.player:SetAttribute("eqCollAid", self.Tool:GetAttribute("aId"))
    self.player:SetAttribute("eqCollBackpackUid", self.Tool:GetAttribute("backpackUid"))
end

function CollectableToolS:unequip()
    self._maid:Remove("Equip")
end

function CollectableToolS:activated()

end

function CollectableToolS:deactivated()

end

function CollectableToolS:getFields()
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

function CollectableToolS:Destroy()
    self._maid:Destroy()
end

return CollectableToolS