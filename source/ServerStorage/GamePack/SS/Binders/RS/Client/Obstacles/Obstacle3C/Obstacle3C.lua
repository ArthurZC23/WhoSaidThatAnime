local CollectionService = game:GetService("CollectionService")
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

local Obstacle3C = {}
Obstacle3C.__index = Obstacle3C
Obstacle3C.className = "Obstacle3"
Obstacle3C.TAG_NAME = Obstacle3C.className

function Obstacle3C.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, Obstacle3C)

    if not self:getFields() then return end
    self:handleDisapperingFloors()


    return self
end

function Obstacle3C:handleDisapperingFloors()
    for i, floor in ipairs(self.DisaperringFloors:GetChildren()) do
        if not floor:IsA("BasePart") then continue end
        floor:SetAttribute("DisappearFadeOutDuration", 2)
        floor:SetAttribute("DisappearInvisibleDuration", 3)
        CollectionService:AddTag(floor, "DisappearBlock")
    end
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function Obstacle3C:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.DisaperringFloors = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="DisaperringFloors"})
            if not self.DisaperringFloors then return end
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

function Obstacle3C:Destroy()
    self._maid:Destroy()
end

return Obstacle3C