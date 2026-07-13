local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})

local function setAttributes()

end
setAttributes()

local CollectableAgeS = {}
CollectableAgeS.__index = CollectableAgeS
CollectableAgeS.className = "CollectableAge"
CollectableAgeS.TAG_NAME = CollectableAgeS.className

function CollectableAgeS.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableAgeS)

    if not self:getFields() then return end
    self:handleAgeUpdate()

    return self
end

function CollectableAgeS:handleAgeUpdate()
    local collectableData = Data.Collectables.Collectables.idData[self.id]
    local totalAge = collectableData.age.total
    local function update()
        if self._maid.isDestroyed then return end

        local age = self.RootModel:GetAttribute("Age")
        local ageRange = age / totalAge
        local agePhase
        if ageRange < 0.2 then
            agePhase = "Baby"
        elseif ageRange < 0.4 then
            agePhase = "Toddler"
        elseif ageRange < 0.6 then
            agePhase = "Kid"
        elseif ageRange < 1 then
            agePhase = "Teen"
        else
            agePhase = "Adult"
        end
        local currentAgePhase = self.RootModel:GetAttribute("AgePhase")
        self.RootModel:SetAttribute("AgePhase", agePhase)

        if currentAgePhase ~= agePhase then
            local minScale = collectableData.scales.min
            local maxScale = collectableData.scales.max

            self.RootModel:ScaleTo((1 - ageRange) * minScale + ageRange * maxScale)

            if self.ageTag then
                self.RootModel:RemoveTag(self.ageTag)
            end
            self.ageTag = ("Collectable%s"):format(agePhase)
            self.RootModel:AddTag(self.ageTag)
        end
    end
    self._maid:Add(self.RootModel:GetAttributeChangedSignal("Age"):Connect(update))
    update()
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableAgeS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.id = self.RootModel:GetAttribute("CollectableId")
            if not self.id then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            self.MutatorsF = ComposedKey.getFirstDescendant(self.RootModel, {"Attributes", "Mutators"})
            if not self.MutatorsF then return end

            self.hrp = ComposedKey.getFirstDescendant(self.RootModel, {"HumanoidRootPart"})
            if not self.hrp then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableAgeS:Destroy()
    self._maid:Destroy()
end

local CollectionService = game:GetService("CollectionService")
local BigBen = Mod:find({"Cronos", "BigBen"})
BigBen.every(1, "Heartbeat", "time_", false):Connect(function()
    for i, Collectable in ipairs(CollectionService:GetTagged("CollectableInTycoon")) do
        if Collectable:GetAttribute("DontChangeAge") then continue end

        local collectableAge  = SharedSherlock:find({"Binders", "getInstObj"}, {tag = CollectableAgeS.TAG_NAME, inst = Collectable})
        if not collectableAge then continue end

        local collectableInTycoon  = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CollectableInTycoon", inst = Collectable})
        if not collectableInTycoon then continue end

        local posId = collectableInTycoon.posId
        local collAid = collectableInTycoon.id
        local playerState = collectableInTycoon.playerState
        local collectableData = Data.Collectables.Collectables.idData[collAid]
        local age = Collectable:GetAttribute("Age")
        local totalAge = collectableData.age.total
        local ageStep = 1
        local newAge = math.min(age + ageStep, totalAge)
        if newAge == age then continue end
        do
            local action = {
                name = "setAge",
                posId = posId,
                age = newAge,
            }
            playerState:set(S.Stores, "Collectables", action)
        end

        Collectable:SetAttribute("Age", newAge)
    end
end)

return CollectableAgeS