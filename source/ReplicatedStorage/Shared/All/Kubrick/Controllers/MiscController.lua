local MiscController = {}
MiscController.__index = MiscController

function MiscController.new()
    local self = {}
    setmetatable(self, MiscController)
    return self
end

function MiscController:run(func, kwargs)
    func(kwargs)
end

function MiscController:Destroy()

end

return MiscController