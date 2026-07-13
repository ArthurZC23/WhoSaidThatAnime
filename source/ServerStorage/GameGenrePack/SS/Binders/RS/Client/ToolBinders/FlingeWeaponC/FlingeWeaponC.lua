local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local TableUtils = Mod:find({"Table", "Utils"})
local CharUtils = Mod:find({"CharUtils", "CharUtils"})

local function setAttributes()

end
setAttributes()

local FlingeWeaponC = {}
FlingeWeaponC.__index = FlingeWeaponC
FlingeWeaponC.className = "FlingeWeapon"
FlingeWeaponC.TAG_NAME = FlingeWeaponC.className

function FlingeWeaponC.new(Tool)
    if not (Tool:IsDescendantOf(workspace) or Tool:FindFirstAncestor("Backpack")) then return end
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
    }
    setmetatable(self, FlingeWeaponC)
    if not self:getTool() then return end

    local isLocalChar = CharUtils.isLocalChar(self.char)
    if not isLocalChar then return end

    if not self:getFields() then return end
    -- self:preloadAnimations()
    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

-- function FlingeWeaponC:preloadAnimations()
--     self.tracks = {}
--     local function update()
--         if self._maid.isDestroyed then return end
--         local uMaid = self._maid:Add2(Maid.new(), "Update")

--         local Hold = Data.Animations.Animations.R15.Tools.Hold
--         local animData = {
--             {
--                 name = "Hold",
--                 anim = Hold,
--                 markerCbs = {},
--             },
--         }
--         for i, aData in ipairs(animData) do
--             local track = uMaid:Add2(self.charParts.animator:LoadAnimation(aData.anim))
--             self.tracks[aData.name] = track
--             uMaid:Add2(function()
--                 self.tracks[aData.name]:Stop()
--                 self.tracks[aData.name] = nil
--             end)
--             for _, markerData in ipairs(aData.markerCbs) do
--                 uMaid:Add(track:GetMarkerReachedSignal(markerData.event):Connect(function()
--                     self[markerData.cb](self, markerData.kwargs)
--                 end))
--             end
--         end
--     end
--     update()
-- end

function FlingeWeaponC:equip()
    local maid = self._maid:Add2(Maid.new(), "Equip")

    -- self.tracks.Hold:Play()
    -- maid:Add2(function()
    --     if not self.tracks.Hold then return end
    --     self.tracks.Hold:Stop()
    -- end)

    -- maid:Add(self.charRagdoll.SetRagdollSE:Connect(function(isRagdoll)
    --     if isRagdoll then

    --     else
    --         task.defer(function()
    --             self.tracks.Hold:Play()
    --         end)
    --     end
    -- end))


end

function FlingeWeaponC:unequip()
    self._maid:Remove("Equip")
end

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local Mouse = localPlayer:GetMouse()
function FlingeWeaponC:activated()

end

function FlingeWeaponC:deactivated()

end

function FlingeWeaponC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            do
                local bindersData = {
                    {"CharParts", self.char},
                    {"CharProps", self.char},
                    {"CharAttachments", self.char},
                    {"CharRagdoll", self.char},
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

function FlingeWeaponC:getTool()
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

function FlingeWeaponC:Destroy()
    self._maid:Destroy()
end

return FlingeWeaponC