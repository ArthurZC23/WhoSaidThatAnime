local GuiManager = {}
GuiManager.__index = GuiManager

function GuiManager.new(guiObj)
    local self = {}
    setmetatable(self, GuiManager)
    self.guiObj = guiObj
    return self
end

function GuiManager:set(key, value)
    self.guiObj[key] = value
end

return GuiManager