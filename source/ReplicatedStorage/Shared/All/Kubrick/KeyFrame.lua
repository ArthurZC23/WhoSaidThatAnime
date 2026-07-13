local KeyFrame = {}
KeyFrame.__index = KeyFrame

function KeyFrame.new(time_, method, args)
    local self = {}
    setmetatable(self, KeyFrame)
    self.time_ = time_
    self.method = method
    self.args = args
    return self
end

function KeyFrame:getArgsTuple()
    return unpack(self.args)
end

return KeyFrame