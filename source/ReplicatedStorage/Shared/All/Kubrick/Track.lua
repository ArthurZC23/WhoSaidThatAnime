local Track = {}
Track.__index = Track

function Track.new(object, keyframes)
    local self = {}
    setmetatable(self, Track)
    self.object = object
    self.keyframes = keyframes
    return self
end

function Track:Destroy()
    self.object:Destroy()
end

return Track