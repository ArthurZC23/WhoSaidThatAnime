local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})

local localPlayer = Players.LocalPlayer

local HeadViewC = {}
HeadViewC.__index = HeadViewC
HeadViewC.className = "HeadView"
HeadViewC.TAG_NAME = HeadViewC.className

HeadViewC.bag = {}

function HeadViewC.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, HeadViewC)

    if not self:getFields() then return end
    self:handleView()

    return self
end

local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})
function HeadViewC:handleView()
    local function update()
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "View_%s")
        local newCollEqUx = localPlayer:GetAttribute(("NewCollEqUx_%s"):format(self.posId))
        if newCollEqUx then
            for i, desc in ipairs(self.RootModel:GetDescendants()) do
                if not desc:IsA("BasePart") then continue end
                desc.Transparency = 1
            end
            return
        end

        for i, desc in ipairs(self.RootModel:GetDescendants()) do
            if not desc:IsA("BasePart") then continue end
            desc.Transparency = desc:GetAttribute("transpDefault") or 0
        end
    end
    self._maid:Add(localPlayer:GetAttributeChangedSignal(("NewCollEqUx_%s"):format(self.posId)):Connect(update))
    update()
end

-- Noob eyes are bad on ball faces
local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function HeadViewC:getFields()
    return WaitFor.GetAsync({
        getter=function()

            self.posId = self.RootModel:GetAttribute("posId")
            if not self.posId then return end
            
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

function HeadViewC:Destroy()
    self._maid:Destroy()
end

return HeadViewC