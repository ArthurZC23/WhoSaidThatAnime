local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local function setAttributes()

end
setAttributes()

local Obstacle16C = {}
Obstacle16C.__index = Obstacle16C
Obstacle16C.className = "Obstacle16"
Obstacle16C.TAG_NAME = Obstacle16C.className

function Obstacle16C.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, Obstacle16C)

    if not self:getFields() then return end
    self:startObstacle()

    return self
end

function Obstacle16C:startObstacle()

end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function Obstacle16C:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.Balls = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="Balls"})
            if not self.Balls then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function Obstacle16C:Destroy()
    self._maid:Destroy()
end

return Obstacle16C