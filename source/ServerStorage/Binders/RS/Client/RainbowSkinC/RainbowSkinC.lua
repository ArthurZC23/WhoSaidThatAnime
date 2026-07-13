local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local Promise = Mod:find({"Promise", "Promise"})
local TweenGroup = Mod:find({"Tween", "TweenGroup"})
local Functional = Mod:find({"Functional"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local function setAttributes()

end
setAttributes()

local RainbowSkinC = {}
RainbowSkinC.__index = RainbowSkinC
RainbowSkinC.className = "RainbowSkin"
RainbowSkinC.TAG_NAME = RainbowSkinC.className
RainbowSkinC.bagArray = {}

function RainbowSkinC.new(RootModel)
    if not RootModel:IsDescendantOf(workspace) then return end

    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, RainbowSkinC)

    if not self:getFields() then return end
    self:runRainbow()

    return self
end

function RainbowSkinC:runRainbow()
    local colors = {
        [1] = Color3.fromRGB(176, 55, 34),
        [2] = Color3.fromRGB(168, 106, 0),
        [3] = Color3.fromRGB(152, 152, 0),
        [4] = Color3.fromRGB(0, 158, 0),
        [5] = Color3.fromRGB(0, 0, 255),
        [6] = Color3.fromRGB(94, 0, 166),
        [7] = Color3.fromRGB(172, 94, 172),
    }
    local tweenInfo = TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)

    self._maid:Add(Promise.try(function()
        while true do
            self.Parts = Functional.filter(self.RootModel:GetDescendants(), function(desc)
                return desc:IsA("BasePart")
            end)

            for _, color in ipairs(colors) do
                local goal = {Color = color}
                local tweens = {}
                for _, Part in ipairs(self.Parts) do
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
end

function RainbowSkinC:getFields()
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

function RainbowSkinC:Destroy()
    self._maid:Destroy()
end

return RainbowSkinC