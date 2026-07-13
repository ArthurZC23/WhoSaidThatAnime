local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})

local SpinUpAndDown = {}
SpinUpAndDown.__index = SpinUpAndDown

function SpinUpAndDown.new(kwargs)
    local self = {
        _maid = Maid.new(),
        inst = kwargs.inst,
        cf0 = kwargs.cf0,
        yOffset = kwargs.yOffset,
        rotation = kwargs.rotation or CFrame.Angles(0, math.pi, 0),
        tweenInfoUp = kwargs.tweenInfoUp or {1.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0},
        tweenInfoDown = kwargs.tweenInfoDown or {1, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0},
    }
    setmetatable(self, SpinUpAndDown)

    self:setTweens()

    return self
end

function SpinUpAndDown:setTweens()
    local maid = self._maid:Add2(Maid.new(), "setTweens")

    self.tweens = {}

    self.tweens.up = TweenService:Create(
        self.inst,
        TweenInfo.new(unpack(self.tweenInfoUp)),
        {CFrame=self.cf0 * CFrame.Angles(0, math.pi, 0) + self.yOffset * Vector3.yAxis}
    )

	self.tweens.down = TweenService:Create(
        self.inst,
        TweenInfo.new(unpack(self.tweenInfoDown)),
        {CFrame=self.cf0}
    )

    maid:Add(function()
        for _, tween in pairs(self.tweens) do
            tween:Cancel()
            tween:Destroy()
        end
    end)

    maid:Add2(self.tweens.up.Completed:Connect(function()
        if self.tweens.down then self.tweens.down:Play() end
	end))

    maid:Add2(self.tweens.down.Completed:Connect(function()
        if self.tweens.up then self.tweens.up:Play() end
	end))
end

function SpinUpAndDown:runTweens()
    self.tweens.up:Play()
end

function SpinUpAndDown:Destroy()
    self._maid:Destroy()
end

return SpinUpAndDown