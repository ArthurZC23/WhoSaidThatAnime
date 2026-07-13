local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Janitor = require(ReplicatedStorage.MegaPack.Cleaner.Janitor.Janitor)

local Timeline = {}
Timeline.__index = Timeline

function Timeline.new(duration)
    local self = {}
    setmetatable(self, Timeline)
    self.duration = duration
    self.tracks = {}
    self._janitor = Janitor.new()
    return self
end

function Timeline:addTracks(tracks)
    for _, trk in ipairs(tracks) do
        table.insert(self.tracks, trk)
        self._janitor:Add(trk)
    end
end

function Timeline:Destroy()
    self._janitor:Destroy()
end

return Timeline