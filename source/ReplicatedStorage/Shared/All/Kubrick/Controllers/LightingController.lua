local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local LightingController = {}
LightingController.__index = LightingController

function LightingController.new()
    local self = {}
    setmetatable(self, LightingController)
    return self
end

function LightingController:setProps(props)
	for key, value in pairs(props) do
		Lighting[key] = value
	end
end

function LightingController:setColorCorrectionProps(props)
	for key, value in pairs(props) do
		Lighting.ColorCorrection[key] = value
	end
end

function LightingController:setPostProcessingProps(postPorcessing, props)
	for key, value in pairs(props) do
		Lighting[postPorcessing][key] = value
	end
end

function LightingController:tweenPostProcessingProps(postPorcessing, tweenInfo, goal)
	local tween  = TweenService:Create(Lighting[postPorcessing], tweenInfo, goal)
	tween:Play()
end

function LightingController:tween(tweenInfo, goal)
    local tween  = TweenService:Create(Lighting, tweenInfo, goal)
    tween:Play()
end

function LightingController:Destroy()
end

return LightingController