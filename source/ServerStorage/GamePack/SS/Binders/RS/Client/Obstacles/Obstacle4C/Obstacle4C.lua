local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Cronos = Mod:find({"Cronos", "Cronos"})
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local TableUtils = Mod:find({"Table", "Utils"})

local function setAttributes()

end
setAttributes()

local Obstacle4C = {}
Obstacle4C.__index = Obstacle4C
Obstacle4C.className = "Obstacle4"
Obstacle4C.TAG_NAME = Obstacle4C.className

function Obstacle4C.new(rootModel)
    local self = {
        rootModel = rootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, Obstacle4C)

    if not self:getFields() then return end

    return self
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function Obstacle4C:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.rootModel.Parent
        end,
        cooldown=nil
    })
end

function Obstacle4C:Destroy()
    self._maid:Destroy()
end

return Obstacle4C