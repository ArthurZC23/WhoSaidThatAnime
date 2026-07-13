local Dialogue = {}
Dialogue.__index = Dialogue

function Dialogue.new(text, props, kwargs)
    local self = {}
    setmetatable(self, Dialogue)
    self.text = text
    self.props = props
    self.kwargs = kwargs
    return self
end

return Dialogue