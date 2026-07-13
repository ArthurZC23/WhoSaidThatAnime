local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local BarsData = Data.Bars.Bars

local module = {}

local function smoothBarChange(self, state, action, barGui, current, max)
    local duration = action.tweenDuration or 1
    local tween = TweenService:Create(
        barGui.Current,
        TweenInfo.new(
            duration,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out,
            0,
            false,
            0
        ),
        {
            Size = UDim2.fromScale(current / max, 1),
        }
    )

    tween:Play()
    -- Better to have immediate feedback
    -- barGui.TextLabel.Text = ("%s / %s"):format(current, max)

    -- local conn = barGui.Current:GetPropertyChangedSignal("Size"):Connect(function()
    --     print("CONN")
    --     local current_ = barGui.Current.Size.X.Scale * max
    --     barGui.TextLabel.Text = ("%d / %d"):format(current_, max)
    -- end)
    -- tween.Completed:Connect(function()
    --     conn:Disconnect()
    --     conn = nil
    -- end)
    -- tween:Play()
end

module._update = {
    [BarsData.setType.damage] = function(self, state, action, barGui, current, max)
        smoothBarChange(self, state, action, barGui, current, max)
    end,
    [BarsData.setType.recovery] = function(self, state, action, barGui, current, max)
        smoothBarChange(self, state, action, barGui, current, max)
    end,
    [BarsData.setType.immediate] = function(self, state, action, barGui, current, max)
        barGui.Current.Size = UDim2.fromScale(current / max, 1)
        -- barGui.TextLabel.Text = ("%s / %s"):format(current, max)
    end
}

return module