local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Cronos = Mod:find({"Cronos", "Cronos"})
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local TableUtils = Mod:find({"Table", "Utils"})

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local function setAttributes()

end
setAttributes()

local MonsterAiS = {}
MonsterAiS.__index = MonsterAiS
MonsterAiS.className = "MonsterAi"
MonsterAiS.TAG_NAME = MonsterAiS.className

function MonsterAiS.new(Npc)
    local self = {
        Npc = Npc,
        _maid = Maid.new(),
        Attacking = false,
        FollowingPlayer = false,
        Moving = false,
        Navigating = false,
        PatrolPoint = nil,
        Target = nil,
        TimeSinceTarget = nil,
        KillRange = 5.5,
        LastStuck = tick(),

    }
    setmetatable(self, MonsterAiS)

    if not self:getFields() then return end
    self:getPatrolWaypoints()
    self:loadAnimations()
    self:loadAudio()
    self:setSpeed()
    self:setPhysics()
    self:startAnimatio()

    return self
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})

function MonsterAiS:getPatrolWaypoints()
    self._maid:Add(
        WaitFor.Ref("PatrolWaypoints", {inst=self.Map})
        :andThen(function(PatrolWaypoints)
            self.PatrolWaypoints = {}
            for i in ipairs(PatrolWaypoints:GetChildren()) do
                self.PatrolWaypoints[i] = PatrolWaypoints[i]
            end
        end)
    )
end

function MonsterAiS:loadAnimations()
    
end

function MonsterAiS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.Map = SharedSherlock:find({"EzRef", "GetSync"}, {refName="Map"})
            if not self.Map then return end

            local bindersData = {
                {"CharParts", self.Npc},
                {"CharProps", self.Npc},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.Npc.Parent
        end,
        cooldown=nil
    })
end

function MonsterAiS:Destroy()
    self._maid:Destroy()
end

return MonsterAiS