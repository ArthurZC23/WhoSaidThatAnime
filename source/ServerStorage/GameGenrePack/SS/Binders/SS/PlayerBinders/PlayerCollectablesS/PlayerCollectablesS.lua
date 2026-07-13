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
local Promise = Mod:find({"Promise", "Promise"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local CFrameUtils = Mod:find({"Mosby", "CFrameUtils"})
local Collisions = Mod:find({"Collisions"})
local CollisionsGroups = Data.Collisions.CollisionGroupsData

local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local function setAttributes()

end
setAttributes()

local PlayerCollectablesS = {}
PlayerCollectablesS.__index = PlayerCollectablesS
PlayerCollectablesS.className = "PlayerCollectables"
PlayerCollectablesS.TAG_NAME = PlayerCollectablesS.className

function PlayerCollectablesS.new(player)
    local self = {
        player = player,
        _maid = Maid.new(),
    }
    setmetatable(self, PlayerCollectablesS)

    if not self:getFields() then return end
    self:setPlayerNetwork()
    self:createRemotes()
    -- self._maid:Add2(self:handleStolenCollectables())
    self._maid:Add2(self:handleCollectables())

    return self
end

function PlayerCollectablesS:handleStolenCollectables()
    local maid = Maid.new()

    local function remove(state, action)
        if maid.isDestroyed then return end
        maid:Remove(("Pos_%s"):format(action.posId))
    end

    local function add(state, action)
        if maid.isDestroyed then return end
        local uMaid = maid:Add2(Maid.new(), ("Pos_%s"):format(action.posId))
        local CollectableRootModel = self.playerBase.Collectables[action.posId]
        uMaid:Add2(WaitFor.Get({
            getter = function()
                local CollectableSpawn = ComposedKey.getFirstDescendant(CollectableRootModel, {"Skeleton", "CollectableSpawn"})
                local res = {
                    CollectableSpawn = CollectableSpawn,
                }
                return res
            end,
            keepTrying = function()
                return self.player.Parent and self.player:HasTag(PlayerCollectablesS.TAG_NAME)
            end,
        })
        :andThen(function(res)
            local Collectable = uMaid:Add2(Data.Collectables.Collectables.idData[action.aId].Model:Clone())
            Collisions.setCollisionGroupRecursive(Collectable, CollisionsGroups.names.Collectable)
            local CollectableHrp = Collectable.HumanoidRootPart
            CollectableHrp.Anchored = true
            local cf = CFrameUtils.pivotOnWorldTop(Collectable, res.CollectableSpawn)
            Collectable:PivotTo(cf)
            for i, desc in ipairs(Collectable:GetDescendants()) do
                if not (desc:IsA("BasePart") or desc:IsA("Decal")) then continue end
                if desc.Transparency == 0 then desc.Transparency = 0.5 end
            end

            local StolenGui = ReplicatedStorage.Assets.Guis.CollectableStolen:Clone()
            StolenGui.Adornee = CollectableHrp
            StolenGui.Parent = CollectableHrp

            Collectable:SetAttribute("TycoonPosId", action.posId)
            Collectable:SetAttribute("playerId", self.player.UserId)
            Collectable.Parent = CollectableRootModel
        end))
    end
    maid:Add2(self.playerState:getEvent(S.Session, "Collectables", "stopStolen"):Connect(remove))
    maid:Add2(self.playerState:getEvent(S.Session, "Collectables", "startStolen"):Connect(add))
    local state = self.playerState:get(S.Session, "Collectables")
    for posId, collectableStateData in pairs(state.stolen) do
        add(state, {posId = posId, aId = collectableStateData.aId, mu = collectableStateData.mu})
    end

    return maid
end

function PlayerCollectablesS:handleCollectables()
    local maid = Maid.new()

    local function remove(state, action)
        if maid.isDestroyed then return end
        maid:Remove(("Pos_%s"):format(action.posId))
    end

    local function add(state, action)
        if maid.isDestroyed then return end
        local uMaid = maid:Add2(Maid.new(), ("Pos_%s"):format(action.posId))
        local CollectableRootModel = self.playerBase.Collectables[action.posId]
        uMaid:Add2(WaitFor.Get({
            getter = function()
                local CollectableSpawn = ComposedKey.getFirstDescendant(CollectableRootModel, {"Skeleton", "CollectableSpawn"})
                if not CollectableSpawn then return end
                local res = {
                    CollectableSpawn = CollectableSpawn,
                }
                return res
            end,
            keepTrying = function()
                return self.player.Parent and self.player:HasTag(PlayerCollectablesS.TAG_NAME)
            end,
        })
        :andThen(function(res)
            local collectableData = Data.Collectables.Collectables.idData[action.aId]
            local Collectable = uMaid:Add2(collectableData.Model:Clone())
            Collisions.setCollisionGroupRecursive(Collectable, CollisionsGroups.names.Collectable)
            local CollectableHrp = Collectable.HumanoidRootPart
            CollectableHrp.Anchored = false
            -- Collectable:ScaleTo(collectableData.scales.min)
            -- Collectable.Humanoid.HipHeight = collectableData.hipHeight.min
            CollectableHrp.CanCollide = true
            local cf = CFrameUtils.pivotOnWorldTop(Collectable, res.CollectableSpawn)
            Collectable:PivotTo(cf)
            Collectable.Parent = CollectableRootModel

            Collectable:SetAttribute("TycoonPosId", action.posId)
            Collectable:SetAttribute("playerId", self.player.UserId)
            self.collectableUtils:setMutators(Collectable, action.mu)
            Collectable:SetAttribute("wasOffline", action.wasOffline)
            Collectable:AddTag("CollectableInTycoon")
            Collectable:AddTag("CollectableInTycoonPOther")
            -- task.defer(function()
            --     Collectable:SetAttribute("Age", action.age)
            --     Collectable:AddTag("CollectableAge")
            -- end)

            if collectableData.animations then
                local Animator = Collectable.Humanoid.Animator
                local Track = self._maid:Add2(Animator:LoadAnimation(collectableData.animations.idle))
                Track:Play()
            end
        end))
    end
    maid:Add2(self.playerState:getEvent(S.Stores, "Collectables", "remove"):Connect(remove))
    maid:Add2(self.playerState:getEvent(S.Stores, "Collectables", "add"):Connect(add))
    local state = self.playerState:get(S.Stores, "Collectables")
    for uid, collectableStateData in pairs(state.st) do
        local posId = collectableStateData.posId
        add(state, {
            uid = uid,
            posId = posId,
            aId = collectableStateData.aId,
            mu = collectableStateData.mu,
            age = collectableStateData.age,
            wasOffline = true,
        })
    end

    return maid
end

function PlayerCollectablesS:addMutators(Collectable)

end

function PlayerCollectablesS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {},
        functions = {},
    }))
end

function PlayerCollectablesS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

function PlayerCollectablesS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
                {"PlayerBase", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            local Devices = ReplicatedStorage.Devices
            self.collectableUtils = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CollectableUtils", inst = Devices.CollectableUtils})
            if not self.collectableUtils then return end

            self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            if not self.TycoonArea then return end

            self.BasesF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="Bases"})
            if not self.BasesF then return end
            self.BasesF = self.BasesF:FindFirstChild("Bases")
            if not self.BasesF then return end

            local baseState = self.playerState:get(S.Session, "Bases")
            self.baseId = baseState.base
            if not self.baseId then return end

            self.Base = ComposedKey.getFirstDescendant(self.BasesF, {self.baseId, "Base"})
            if not self.Base then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=nil
    })
end

function PlayerCollectablesS:getFields2()
    return WaitFor.GetAsync({
        getter=function()

            return true
        end,
        keepTrying=function()
            return self.player.Parent and self.player:HasTag(PlayerCollectablesS.TAG_NAME)
        end,
        cooldown=nil
    })
end

function PlayerCollectablesS:Destroy()
    self._maid:Destroy()
end

return PlayerCollectablesS