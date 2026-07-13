local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MegaPack = ReplicatedStorage.MegaPack

local HamletBridgeRE = ReplicatedStorage.Remotes.Events:WaitForChild("HamletBridge")

local Hamlet = require(script.Parent.Hamlet)

HamletBridgeRE.OnClientEvent:Connect(function(scene, yield)
	local hamlet = Hamlet.new(scene)
	if yield then
		hamlet:runSceneYield()
	else
		hamlet:runScene()
	end
	
end)