local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})

local NpcActor = {}
NpcActor.__index = NpcActor

function NpcActor.new(npc, face)
    local self = {}
    setmetatable(self, NpcActor)
	self.npc = npc
	self.hrp = npc.HumanoidRootPart
	self.face = face
	self.motor6DJanitors = {}
	self.animations = {}
	self._janitor = Maid.new()
    return self
end

function NpcActor:preloadAnimation(animationId)
	local humanoid = self.npc:FindFirstChild("Humanoid") or self.npc:FindFirstChild("AnimationController")
	if not humanoid then return end
	local animation = Instance.new("Animation")
	animation.AnimationId = animationId
	local animationTrack = humanoid:LoadAnimation(animation)
	self.animations[animationId] = animationTrack
end

function NpcActor:animate(animationId, props, fadeTime, weight, speed, markerCallbacks)
	fadeTime = fadeTime or 0.100000001
	weight = weight or 1
	speed = speed or 1
	if self.animations[animationId] then
		if props then
			for key, val in pairs(props) do
				self.animations[animationId][key] = val
			end
		end
		if markerCallbacks then
			for marker, callback in pairs(markerCallbacks) do
				self.animations[animationId]:GetMarkerReachedSignal(marker):Connect(
					function()
						callback(self, self.animations[animationId])
					end)
			end
		end
		self.animations[animationId]:Play()

	end
end

function NpcActor:stopAnimation(animationId)
	if self.animations[animationId] then
		self.animations[animationId]:Stop()
	end
end

function NpcActor:setNetworkOwnership(owner)
	local hrp = self.npc:FindFirstChild("HumanoidRootPart")
	if hrp then
		hrp:SetNetworkOwner(owner)
	end
end

function NpcActor:move(position, callback, ...)
    local humanoid = self.npc:FindFirstChild("Humanoid")
    if not humanoid then return end
	local t0 = tick()
	if callback then
		local conn
		conn = humanoid.MoveToFinished:Connect(function(...)
			callback(humanoid, self.hrp, ...)
			conn:Disconnect()
			conn = nil			
		end			
		)
	end	
	humanoid:MoveTo(position)
end

function NpcActor:setFacialExpression(faceExpression)
	self.face.Texture = faceExpression  
end

function NpcActor:setMotor6DOffset(id, jointsData)
	--local janitor = Janitor.new()
	--for _, data in ipairs(jointsData) do
	--	data.joint.Transform = data.TransformFunction(data.joint.Transform)
	--end
	--self.motor6DJanitors[id] = janitor
	self._janitor["Motor6D"..id]:Add(
		RunService.Stepped:Connect(function()
			for _, data in ipairs(jointsData) do
				data.joint.Transform = data.TransformFunction(data.joint.Transform)
			end
		end),
		"Disconnect",
		"Motor6D"..id
	) 
	
end

function NpcActor:forceMotor6DPose(id, jointsData)
	--local janitor = Janitor.new()
	--for _, data in ipairs(jointsData) do
	--	data.joint.Transform = data.cf
	--end
	--self.motor6DJanitors[id] = janitor
	self._janitor:Add(
		RunService.Stepped:Connect(function()
			for _, data in ipairs(jointsData) do
				data.joint.Transform = data.cf
			end
		end),
		"Disconnect",
		"Motor6D"..id
	) 
end

function NpcActor:clearMotor6D(id)
	self._janitor:Remove("Motor6D"..id)
end


function NpcActor:Destroy()
	self.npc:Destroy()
end

return NpcActor