local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local function setAttributes()

end
setAttributes()

local CollectableMutatorsS = {}
CollectableMutatorsS.__index = CollectableMutatorsS
CollectableMutatorsS.className = "CollectableMutators"
CollectableMutatorsS.TAG_NAME = CollectableMutatorsS.className

function CollectableMutatorsS.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
        propsSlots = {},
    }
    setmetatable(self, CollectableMutatorsS)

    -- if not self:getFields() then return end
    -- self:handleMutators()

    return self
end

function CollectableMutatorsS:handleMutators()
    local function update()
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateMutators")

        uMaid:Add2(function()
            self.propsSlots = {}
        end)

        local _muData = {}
        for muName in pairs(self.MutatorsF:GetAttributes()) do
            local muData = Data.Collectables.Mutators.nameData[muName]
            table.insert(_muData, muData)
        end

        -- table.sort(_muData, function(muDataA, muDataB)
        --     return muDataA.priority > muDataB.priority
        -- end)
        for _, muData in ipairs(_muData) do
            -- uMaid:Add2(self[("_set%s"):format(muData.name)](self, muData.name, muData))
            for _, data in ipairs(muData.vfx.handlers) do
                -- if self:priorityChecker(key, muData.priority) then uMaid:Add2(self[method](self, key, muData), key) end
                local key = data[1]
                local method = data[2]
                if self:priorityChecker(key, 1) then uMaid:Add2(self[method](self, key, muData), key) end
            end
        end
    end
    -- 1 event per crop. Diff crops don't fire this event
    self._maid:Add(self.MutatorsF.AttributeChanged:Connect(update))
    update()
end

local Promise = Mod:find({"Promise", "Promise"})
function CollectableMutatorsS:setAllModelColor(key, muData)
    local maid = Maid.new()

    local ogColors = {}
    maid:Add2(function()
        for _, desc in ipairs(self.Model:GetDescendants()) do
            if not desc:IsA("BasePart") then continue end
            desc.Color = ogColors[desc]
        end
    end)

    local color = muData.vfx.colors["1"]
    for _, desc in ipairs(self.Model:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        ogColors[desc] = desc.Color
        desc.Color = color
    end

    maid:Add2(Promise.delay(15):andThen(function()
        for _, desc in ipairs(self.Model:GetDescendants()) do
            if not desc:IsA("BasePart") then continue end
            ogColors[desc] = desc.Color
            desc.Color = color
        end
    end))

    return maid
end

function CollectableMutatorsS:setParticles(key, muData)
    local maid = Maid.new()

    local function update()
        if self._maid.isDestroyed then return end
        -- local enableParticles = self.RootModel:GetAttribute("createParticles")
        -- if not enableParticles then return end

        local particleData = muData.vfx.particles[key]
        if particleData.name == "none" then return end
        local Particles = maid:Add2(ReplicatedStorage.Assets.Particles[particleData.name]:Clone())
        Particles.Enabled = true
        -- local parent = particleData.parent or key

        -- Particles.Parent = ComposedKey.getFirstDescendant(self.RootModel, {"Skeleton", parent})

        local BigPart = nil
        local bigSize = 0
        for i, desc in ipairs(self.RootModel:GetDescendants()) do
            if not desc:IsA("BasePart") then continue end
            local volume = desc.Size.X * desc.Size.Y * desc.Size.Z
            if volume > bigSize then
                bigSize = volume
                BigPart = desc
            end
        end
        Particles.Parent = BigPart
    end
    -- maid:Add(self.RootModel:GetAttributeChangedSignal("createParticles"):Connect(update))
    update()

    return maid
end

function CollectableMutatorsS:setTags(key, muData)
    local maid = Maid.new()

    maid:Add2(function()
        for i, tag in ipairs(muData.tags[key]) do
            self.RootModel:RemoveTag(tag)
        end
    end)
    for i, tag in ipairs(muData.tags[key]) do
        self.RootModel:AddTag(tag)
    end

    return maid
end

function CollectableMutatorsS:priorityChecker(key, newPriority)
    if self.propsSlots[key] and self.propsSlots[key] > newPriority then return false end
    self.propsSlots[key] = newPriority
    return true
end

function CollectableMutatorsS:_setTestMutator_1(muName, muData)
    local maid = Maid.new()

    for i, data in ipairs({
        {"Color", "setAllModelColor"},
        {"Particle_1", "setParticles"},
        {"tagGroup_1", "setTags"}
    }) do
        if self:priorityChecker(data[1], muData.priority) then maid:Add2(self[data[2]](self, data[1], muData), data[1]) end
    end

    return maid
end

function CollectableMutatorsS:NoMutator(muName, muData)
    local maid = Maid.new()

    return maid
end


local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableMutatorsS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.MutatorsF = ComposedKey.getFirstDescendant(self.RootModel, {"Attributes", "Mutators"})
            if not self.MutatorsF then return end

            -- self.Model = ComposedKey.getFirstDescendant(self.RootModel, {"Model"})
            self.Model = self.RootModel
            if not self.Model then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent and self.RootModel:HasTag(CollectableMutatorsS.TAG_NAME)
        end,
        cooldown=nil
    })
end

function CollectableMutatorsS:Destroy()
    self._maid:Destroy()
end

return CollectableMutatorsS