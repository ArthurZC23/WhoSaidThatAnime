local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local BigBen = Mod:find({"Cronos", "BigBen"})
local Functional = Mod:find({"Functional"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})


local GuiGradientGroupC = {}
GuiGradientGroupC.__index = GuiGradientGroupC
GuiGradientGroupC.className = "GuiGradientGroup"
GuiGradientGroupC.TAG_NAME = GuiGradientGroupC.className

function GuiGradientGroupC.new(gui)

    local self = {
        gui = gui,
        _maid = Maid.new(),
    }
    setmetatable(self, GuiGradientGroupC)

    if not self:getFields() then return end
    self:getGradients()
    if #self.gradients == 0 then return end
    self:runGradients()

    return self
end

local TweenService = game:GetService("TweenService")
local TweenGroup = Mod:find({"Tween", "TweenGroup"})
function GuiGradientGroupC:runGradients()
    local offset = -.5

	local colors = {}
	for i, v in pairs(self.gradients[1].Color.Keypoints) do 
		table.insert(colors, v.Value)
	end

    local num_colors = #colors
    local color_length = 1 / num_colors
    self._maid:Add(BigBen.every(1, "Heartbeat", "frame", true):Connect(function(_, timeStep)
        -- offset += self.speed * timeStep
        -- if math.abs(offset) > 0.5 then
        --     -- self.speed = -self.speed
        --     offset = -.5
        -- end
        local T = self.gui:GetAttribute("gradientPeriod") or 2
        local progress = (tick() % T) / T -- ranges from 0 to 1 based on progress
        local newColors = {}
        local wrapColor = false -- the color at the edges
            
        for i = 1, num_colors + 1 do -- add 1 for extra edge
            local color = colors[i] or colors[i-num_colors] -- accounting for +1
            local position = progress + (i-1)/num_colors -- the current color's position

            if position > 1 then position = position - 1 end -- wrap positions
            if position == 0 or position == 1 then wrapColor = true end -- the color is at edge
            
            table.insert(newColors, ColorSequenceKeypoint.new(position, color))
        end

        if not wrapColor then -- if there were no clean matches on the edge
            local indexProgress = ((1 - progress) / color_length) + 1
            local col1 = colors[math.floor(indexProgress)]
            local col2 = colors[math.ceil(indexProgress)] or colors[1]
            local finalCol = col1:Lerp(col2, indexProgress % 1) -- find the color between these two cols
            
            table.insert(newColors, ColorSequenceKeypoint.new(0, finalCol))
            table.insert(newColors, ColorSequenceKeypoint.new(1, finalCol))
        end
        
        table.sort(newColors, function(a, b)
            return a.Time < b.Time
        end)
        for _, gradient in ipairs(self.gradients) do
            gradient.Color = ColorSequence.new(newColors) 
        end
    end))

    -- local tweenInfo = TweenInfo.new(self.tweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, true, 0)
    -- local goal = {
    --     Rotation = 180,
    -- }
    -- local tweens = Functional.map(self.gradients, function(gradient)
    --     return TweenService:Create(gradient, tweenInfo, goal)
    -- end)
    -- local tweenGroup = TweenGroup.new(tweens)
    -- self._maid:Add(function()
    --     for _, tween in pairs(tweens) do
    --         tween:Cancel()
    --         tween:Destroy()
    --     end
    -- end)
    -- tweenGroup:Play()
end

function GuiGradientGroupC:getGradients()
    self.gradients = Functional.filterThenMap(
        self.gui:GetDescendants(),
        function(desc)
            if desc:GetAttribute("uiGradient") then
                return true
            end
        end,
        function(desc)
            local gradient = self._maid:Add2(ReplicatedStorage.Assets.Guis.UiGradients[desc:GetAttribute("uiGradient")]:Clone())
            gradient.Parent = desc
            gradient.Enabled = true
            return gradient
        end
    )
end

function GuiGradientGroupC:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()

            -- self.tweenTime = self.gui:GetAttribute("gradientTweenTime")
            -- if not self.tweenTime then return end

            -- self.speed = self.gui:GetAttribute("gradientSpeed")
            -- if not self.speed then return end

            return true
        end,
        keepTrying=function()
            return self.gui.Parent
        end,
    })
    return ok
end

function GuiGradientGroupC:Destroy()
    self._maid:Destroy()
end

return GuiGradientGroupC