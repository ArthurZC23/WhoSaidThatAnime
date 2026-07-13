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

local RainbowViewC = {}
RainbowViewC.__index = RainbowViewC
RainbowViewC.className = "RainbowView"
RainbowViewC.TAG_NAME = RainbowViewC.className
RainbowViewC.bagArray = {}

function RainbowViewC.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, RainbowViewC)

    if not self:getFields() then return end
    self:handleView()

    return self
end

function RainbowViewC:handleView()
    local function update(_, parent)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateView")
        -- if not self.RootModel:IsDescendantOf(workspace) then return end
        -- local view = self.RootModel:GetAttribute("View")
        -- if not view then return end
        uMaid:Add2(self:runRainbow())
    end
    -- Tools
    -- self._maid:Add2(self.RootModel.AncestryChanged:Connect(update))
    -- Base crops
    -- self._maid:Add(self.RootModel:GetAttributeChangedSignal("View"):Connect(update))
    update()
end

function RainbowViewC:runRainbow()
    local maid = Maid.new()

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
function RainbowViewC:getFields()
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

function RainbowViewC:Destroy()
    self._maid:Destroy()
end

return RainbowViewC