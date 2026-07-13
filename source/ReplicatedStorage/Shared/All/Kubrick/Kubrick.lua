-- After skip/promise cancel, postMovie need to cleanup
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Janitor = require(ReplicatedStorage.MegaPack.Cleaner.Janitor.Janitor)
local Promise = require(ReplicatedStorage.MegaPack.Promise.Promise)

local Utils = require(script.Parent.KubrickUtils)

local Remotes = ReplicatedStorage.Remotes
local MovieStoppedRE = Remotes.Events:WaitForChild("MovieStopped")

local player = Players.LocalPlayer
local Bindables = player.PlayerScripts:WaitForChild("Bindables")
local MovieStoppedBE = Bindables.Events:WaitForChild("MovieStopped")
local SkipMovieBE = Bindables.Events:WaitForChild("SkipMovie")
local EnableSkipMovieBE = Bindables.Events:WaitForChild("EnableSkipMovie")

local Kubrick = {}
Kubrick.__index = Kubrick

function Kubrick.new(movieName, timeline, kwargs)
    local self = {}
    setmetatable(self, Kubrick)
    if type(movieName) ~= "string" then
        error(
            ("Kubrick require a valid movie name string. %s isn't a valid."):format(movieName), 2)
    end
    self.movieName = movieName
    self.timeline = timeline
    self.kwargs = kwargs or {}
    self.timeScale = self.kwargs.timeScale or 1
    self.preTimeline = self.kwargs.preTimeline or {}
    self.postTimeline = self.kwargs.postTimeline or {}
    self.moviePromise = nil
    self._janitor = Janitor.new()
    self._janitor:Add(function ()
        MovieStoppedRE:FireServer(self.movieName, "Finished")
	end)
	self._janitor:Add(function ()
        MovieStoppedBE:Fire(self.movieName)
    end)

    return self
end

function Kubrick:_allowSkip()
	 self._janitor:Add(function()
		EnableSkipMovieBE:Fire(false)
	end)
    self._janitor:Add(SkipMovieBE.Event:Connect(
        function()
            self.moviePromise:cancel()            
        end)
    )
    EnableSkipMovieBE:Fire(true)
end

function Kubrick:_play(tracks, warnMessage, type)

    return Promise.try(
		function ()
			local keyframeDataByTime = Utils.groupKeyframesByTime(tracks)
            if type == "Movie" then
                if self.kwargs.isSkipable then
                    self:_allowSkip()
				                end
                self.moviePromise = Promise.all(Utils.runKeyframes(keyframeDataByTime, self.timeScale))
                return self.moviePromise
			            elseif type == "Post" then
                return Promise.all(Utils.runKeyframes(keyframeDataByTime, self.timeScale))
                :finallyCall(self.Destroy, self)
            else
                return Promise.all(Utils.runKeyframes(keyframeDataByTime, self.timeScale))
            end
        end
    )
	:catch(function(err)
            warn((warnMessage):format(self.movieName, tostring(err)))
        end)
end

function Kubrick:_playPreMovie()
    local catchMessage = "Error in pre movie %s\nError: %s"
    return self:_play(self.preTimeline.tracks or {}, catchMessage, "Pre")
end

function Kubrick:_playMovie()
    local catchMessage = "Error in movie %s\nError: %s"
    return self:_play(self.timeline.tracks, catchMessage, "Movie")
end

function Kubrick:_playPostMovie()
    local catchMessage = "Error in post movie %s\nError: %s"
    return self:_play(self.postTimeline.tracks or {}, catchMessage, "Post")
end

function Kubrick:play()
    return self:_playPreMovie()
		:andThenCall(self._playMovie, self)
		:finally(
			function()
				for _, track in ipairs(self.timeline.tracks) do
					track:Destroy()
				end
			end)
        :finallyCall(self._playPostMovie, self)

end

function Kubrick:Destroy()
    self._janitor:Destroy()
end

return Kubrick