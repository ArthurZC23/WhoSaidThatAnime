local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local localPlayer = Players.LocalPlayer

local BaseLockWallsC = {}
BaseLockWallsC.__index = BaseLockWallsC
BaseLockWallsC.className = "BaseLockWalls"
BaseLockWallsC.TAG_NAME = BaseLockWallsC.className

BaseLockWallsC.bag = {}

function BaseLockWallsC.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, BaseLockWallsC)

    if not self:getFields() then return end
    self:handleCollision()

    return self
end

function BaseLockWallsC:handleCollision()
    local function update()
        if self._maid.isDestroyed then return end
        local playerId = self.RootModel:GetAttribute("Locked")
        for _, desc in ipairs(self.RootModel:GetDescendants()) do
            if not desc:IsA("BasePart") then continue end
            desc.CanCollide = playerId ~= localPlayer.UserId
        end
    end
    self._maid:Add(self.RootModel:GetAttributeChangedSignal("Locked"):Connect(update))
    update()
end


local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function BaseLockWallsC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

             return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function BaseLockWallsC:Destroy()
    for _, desc in ipairs(self.RootModel:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        desc.CanCollide = false
    end
    self._maid:Destroy()
end

return BaseLockWallsC