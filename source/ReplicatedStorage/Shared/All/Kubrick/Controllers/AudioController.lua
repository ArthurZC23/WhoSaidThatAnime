local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})

local AudioController = {}
AudioController.__index = AudioController

AudioController.soundtrack = nil

function AudioController.new()
    local self = {}
    setmetatable(self, AudioController)
	self._janitor = Maid.new()
    return self
end

function AudioController:playSoundtrack(soundtrack)
    self:stopSoundtrack()
    AudioController.soundtrack = soundtrack
	AudioController.soundtrack:Play()
	self._janitor:Add(function()
		self:stopSoundtrack()
		
	end)
end

function AudioController:playSuperSoundtrack(soundtrack)
	if AudioController.soundtrack == soundtrack then return end
	self:stopSoundtrack()
	AudioController.soundtrack = soundtrack
	AudioController.soundtrack:Play()
end

function AudioController:stopSoundtrack(t)
	t = t or 1
	local soundtrack = AudioController.soundtrack
	if soundtrack then
		
		local originalVolume = soundtrack.Volume
		local tweenInfo = TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0)
		local goal = {Volume=0}
		local tween = TweenService:Create(soundtrack, tweenInfo, goal)
		tween:Play()
		tween.Completed:Wait()
		soundtrack:Stop()
		soundtrack.Volume = originalVolume
		if AudioController.soundtrack and AudioController.soundtrack == soundtrack then
			AudioController.soundtrack = nil
		end
	end
end

function AudioController:playSFX(sfx)
	sfx:Play()
	self._janitor:Add(function()
		sfx:Stop()
	end)
end

function AudioController:Destroy()
	self._janitor:Destroy()
end

return AudioController