local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local Promise = Mod:find({"Promise", "Promise"})
local TweenGroup = Mod:find({"Tween", "TweenGroup"})
local Functional = Mod:find({"Functional"})

local function setAttributes()

end
setAttributes()

local InfernoViewC = {}
InfernoViewC.__index = InfernoViewC
InfernoViewC.className = "InfernoView"
InfernoViewC.TAG_NAME = InfernoViewC.className
InfernoViewC.bagArray = {}

function InfernoViewC.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, InfernoViewC)

    if not self:getFields() then return end
    self:handleView()

    return self
end

function InfernoViewC:handleView()
    local function update(_, parent)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateView")

        uMaid:Add2(self:run())
    end

    update()
end

function InfernoViewC:run()
    local maid = Maid.new()

    local colors = {
        [1] = Color3.fromRGB(253, 30, 0),
        [2] = Color3.fromRGB(255, 166, 0),
        [3] = Color3.fromRGB(235, 219, 2),
    }
    local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)

    maid:Add(Promise.try(function()
        while true do
            self.GlowParts = Functional.filter(self.RootModel:GetDescendants(), function(desc)
                return desc:IsA("BasePart")
            end)
            for _, color in ipairs(colors) do
                local goal = {Color = color}
                local tweens = {}
                for name, Part in pairs(self.GlowParts) do
                    local tween = TweenService:Create(Part, tweenInfo, goal)
                    table.insert(tweens, tween)
                end
                local tweenGroup = TweenGroup.new(tweens)
                tweenGroup:Play()
                tweenGroup:AllCompletedOnce()
                :catchAndPrint()
                :await()
            end
        end
    end))

    return maid
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local TableUtils = Mod:find({"Table", "Utils"})
function InfernoViewC:getFields()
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

function InfernoViewC:Destroy()
    self._maid:Destroy()
end

return InfernoViewC