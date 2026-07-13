local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})

local FloatAndFade = {}
FloatAndFade.__index = FloatAndFade

function FloatAndFade.new(kwargs)
    local self = {
        _maid = Maid.new(),
        inst = kwargs.inst,
        cf0 = kwargs.cf0,
        yOffset = kwargs.yOffset,
        rotation = kwargs.rotation or CFrame.Angles(0, math.pi, 0),
        tweenInfo = kwargs.tweenInfo or {1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0},
    }
    setmetatable(self, FloatAndFade)

    self:setTweens()

    return self
end

function FloatAndFade:setTweens()
    local maid = self._maid:Add2(Maid.new(), "setTweens")

    local tweenInfo = TweenInfo.new(unpack(self.tweenInfo))
    local goal = {
        CFrame=self.cf0 * self.rotation + self.yOffset * Vector3.yAxis,
        Size = 2 * self.inst.Size,
        Transparency = 1
    }
    self.tween = TweenService:Create(self.inst, tweenInfo, goal)
    self.tween:Play()

    maid:Add(function()
        self.tween:Cancel()
        self.tween:Destroy()
    end)
end

function FloatAndFade:runTweens(kwargs)
    kwargs = kwargs or {}
    if kwargs.onCompleteCb then
        self._maid:Add(self.tween.Completed:Connect(function()
            kwargs.onCompleteCb()
        end))
    end
    self.tween:Play()
end

function FloatAndFade:Destroy()
    self._maid:Destroy()
end

return FloatAndFade