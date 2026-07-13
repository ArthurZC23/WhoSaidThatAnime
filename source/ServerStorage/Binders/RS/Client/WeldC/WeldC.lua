local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Welder = Mod:find({"Welder"})

local WeldC = {}
WeldC.__index = WeldC
WeldC.TAG_NAME = "Weld"

function WeldC.new(obj)
    --if not obj:FindFirstAncestorOfClass("Workspace") then return end
	local self = {}
	setmetatable(self, WeldC)
    self.obj = obj
    print("WeldC.new", obj:GetFullName())
    Welder.weld(obj)
	return self
end

function WeldC:Destroy()
end

return WeldC