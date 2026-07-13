local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local NpcsData = Data.Npcs.Npcs
local NpcsTags = Data.Npcs.Tags
local HumanoidStates = Data.Npcs.HumanoidStates
local Collisions = Mod:find({"Collisions"})
local CollisionsGroups = Data.Collisions.CollisionGroupsData
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Cronos = Mod:find({"Cronos", "Cronos"})
local TableUtils = Mod:find({"Table", "Utils"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local EzRefUtils = Mod:find({"EzRef", "Utils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})


local NpcS = {}
NpcS.__index = NpcS
NpcS.className = "Npc"
NpcS.TAG_NAME = NpcS.className

-- Similar to PlayerCharacterS
function NpcS.new(char)
    if not char:IsDescendantOf(workspace) then return end
    local npcId = char:GetAttribute("NpcId") -- id is not unique
    local npcData = NpcsData.idData[npcId]
    assert(npcId, ("Npc %s doesn't have id."):format(char:GetFullName()))
    assert(npcData, ("Npc %s doesn't have data."):format(char:GetFullName()))

    local self = {
        _maid = Maid.new(),
        char = char,
        npcId = npcId,
        npcData = npcData,
    }
    setmetatable(self, NpcS)

    self:addUidToChar(char)
    if not self:getFields() then return end
    self:setCollisionGroup(char)
    self:createAnimator(char)
    self:setNetworkOwner()
    self:setAllowedHumanoidStates()
    self:loadTags()

    self.char:SetAttribute("IsAppearanceLoaded", true)

    return self
end

function NpcS:addUidToChar(char)
    local uid = self.char:GetAttribute("uid")
    if not uid then
        uid = (("npc%s_%s"):format(self.npcId, tostring(os.clock())))
        self.char:SetAttribute("uid", uid)
    end
    self._maid:Add(EzRefUtils.addEzRef(char, ("Char_%s"):format(uid), {ReferencesFId="workspace"}))
end

function NpcS:createAnimator(char)
    local humanoid = char:FindFirstChild("Humanoid")
    if not humanoid then return end
    local animator = humanoid:FindFirstChild("Animator")
    if not animator then
        animator = GaiaShared.create("Animator", {Parent = humanoid})
    end
end

function NpcS:loadTags()
    -- load npcType and npc tags
    for _, tag in ipairs(NpcsTags.tags[self.npcData.npcType]) do
        CollectionService:AddTag(self.char, tag)
    end
    for _, tag in ipairs(self.npcData.tags) do
        CollectionService:AddTag(self.char, tag)
    end
end

function NpcS:setCollisionGroup(char)
    local collisionGroup = CollisionsGroups.names[char:GetAttribute("CollisionGroup") or "Npc"]
    for _, child in ipairs(char:GetChildren()) do
        if not child:IsA("BasePart") then continue end
        Collisions.setCollisionGroup(child, collisionGroup)
    end
end

-- function NpcS:initComponents()
--     for _, class in pairs(NpcSComponents) do
--         local obj = class.new(self)
--         if obj then
--             self._maid:Add(obj)
--         else
--             return false
--         end
--     end
--     return true
-- end

function NpcS:setNetworkOwner()
    local networkOwner = self.char:FindFirstChild("NetworkOwner")
    if networkOwner then networkOwner = networkOwner.Value end

    if not self.charParts.hrp.Anchored then
        for _, desc in ipairs(self.char:GetDescendants()) do
            if not desc:IsA("BasePart") then continue end
            desc:SetNetworkOwner(networkOwner)
        end
    end
end

function NpcS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            local bindersData = {
                {"CharParts", self.char},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
    })
    return ok
end

function NpcS:setAllowedHumanoidStates()
    local humanoidStates = HumanoidStates[self.npcData.npcType]
    for humState, val in pairs(humanoidStates) do
        self.charParts.humanoid:SetStateEnabled(humState, val)
    end
end

function NpcS:walkAsyncToPosition(pDestiny, kwargs)
    kwargs = kwargs or {}

    local speed = self.charParts.humanoid.WalkSpeed
    local p0 = math.huge * Vector3.new(1, 1, 1)
    local p1 = self.charParts.hrp.Position
    local distance = (pDestiny - p1).Magnitude
    local tTotal = distance / speed

    local t = 0

    local count = 0
    local stopCount = 0
    local threshold = 5

    while t < (tTotal + 3) and  ((pDestiny - self.charParts.hrp.Position).Magnitude > threshold) and stopCount < 60  do
        self.charParts.humanoid:MoveTo(pDestiny)
        local step = Cronos.wait()
        t += step
        p0 = p1
        p1 = self.charParts.hrp.Position
        if (p1 - p0).Magnitude < 1e-1 then
            stopCount += 1
        else
            stopCount = 0
        end
        count += 1
        -- print("Count: ", count)
        -- print("StopCount: ", stopCount)
    end

    -- print("WALK: ", (pDestiny - self.charParts.hrp.Position).Magnitude, threshold, (pDestiny - self.charParts.hrp.Position).Magnitude <= threshold)
    return ((pDestiny - self.charParts.hrp.Position).Magnitude <= threshold)
end

function NpcS:Destroy()
    self._maid:Destroy()
end

return NpcS