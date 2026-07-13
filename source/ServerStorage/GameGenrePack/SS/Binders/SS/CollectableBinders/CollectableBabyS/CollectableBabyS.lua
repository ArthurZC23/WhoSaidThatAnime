local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local TableUtils = Mod:find({"Table", "Utils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local CFrameUtils = Mod:find({"Mosby", "CFrameUtils"})
local Promise = Mod:find({"Promise", "Promise"})
local BigBen = Mod:find({"Cronos", "BigBen"})

local function setAttributes()

end
setAttributes()

local CollectableBabyS = {}
CollectableBabyS.__index = CollectableBabyS
CollectableBabyS.className = "CollectableBaby"
CollectableBabyS.TAG_NAME = CollectableBabyS.className

function CollectableBabyS.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableBabyS)

    if not self:getFields() then return end
    self:setAdornments()

    return self
end

function CollectableBabyS:setAdornments()
    local collectableData = Data.Collectables.Collectables.idData[self.id]
    for i, data in ipairs(collectableData.adornments["Baby"] or {}) do
        local Adornment = self._maid:Add2(ReplicatedStorage.Assets.Models.Adornments[data.name]:Clone())
        Adornment:ScaleTo(data.scale)
        Adornment.Parent = self.RootModel

        local Attach1 = self.RootModel.References:WaitForChild(data.name, 10)
        if Attach1 then
            Attach1 = Attach1.Value
            Adornment.RigidConstraint.Attachment1 = Attach1
        end
    end
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableBabyS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.id = self.RootModel:GetAttribute("CollectableId")
            if not self.id then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableBabyS:Destroy()
    self._maid:Destroy()
end

return CollectableBabyS