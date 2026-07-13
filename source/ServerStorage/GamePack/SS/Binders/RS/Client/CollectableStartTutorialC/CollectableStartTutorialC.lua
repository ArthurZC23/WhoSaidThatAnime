local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local NotificationStreamSE = SharedSherlock:find({"Bindable", "async"}, {root=ReplicatedStorage, signal="NotificationStream"})

local localPlayer = Players.LocalPlayer

local function setAttributes()

end
setAttributes()

local CollectableStartTutorialC = {}
CollectableStartTutorialC.__index = CollectableStartTutorialC
CollectableStartTutorialC.className = "CollectableStartTutorial"
CollectableStartTutorialC.TAG_NAME = CollectableStartTutorialC.className

function CollectableStartTutorialC.new(RootModel)
    if not RootModel:IsDescendantOf(workspace) then return end
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableStartTutorialC)

    if not self:getFields() then return end
    self:handleNotOwner()

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function CollectableStartTutorialC:handleNotOwner()
    if self.owner ~= localPlayer.UserId then
        self.RootModel:Destroy()
    end
end

function CollectableStartTutorialC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.owner = self.RootModel:GetAttribute("owner")
            if not self.owner then return end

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

function CollectableStartTutorialC:Destroy()
    self._maid:Destroy()
end

return CollectableStartTutorialC