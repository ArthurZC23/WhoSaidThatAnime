local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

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
local PlayerUtils = Mod:find({"PlayerUtils", "PlayerUtils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local Collisions = Mod:find({"Collisions"})
local CollisionsGroups = Data.Collisions.CollisionGroupsData
local Promise = Mod:find({"Promise", "Promise"})

local function setAttributes()

end
setAttributes()

local CharBaseS = {}
CharBaseS.__index = CharBaseS
CharBaseS.className = "CharBase"
CharBaseS.TAG_NAME = CharBaseS.className

function CharBaseS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharBaseS)

    if not self:getFields() then return end
    self:createRemotes()
    self:loadAnimations()
    self:teleport()
    self:handleGrab()

    -- local steals = self.playerState:get(S.Stores, "Scores")[S.Steals]["allTime"]
    -- self.playerLeaderstats.UpdateLeaderstatsSE:Fire(S.Steals, steals)

    return self
end

function CharBaseS:getModel(assetData)
    local Collectable = assetData.Model:Clone()

    -- self.collectableUtils:setMutators(Collectable, collState.mutators)

    local hrp = Collectable.HumanoidRootPart
    self.Head = ComposedKey.getFirstDescendant(self.char, {"Head"})
    local Attach0 = GaiaShared.create("Attachment", {
        Parent = hrp,
    })
    Attach0.WorldCFrame = self.hatAttach.WorldCFrame + Vector3.new(0, 1, 0)
    local Attach1 = hrp.AttachmentSteal
    Collisions.setCollisionGroupRecursive(Collectable, CollisionsGroups.names.Collectable)
    Collectable:PivotTo(Attach0.WorldCFrame)

    local Humanoid = Collectable:FindFirstChild("Humanoid")
    if Humanoid then
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
        Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        Humanoid.PlatformStand = true
    end

    for i, desc in ipairs(Collectable:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        desc.CanCollide = false
        desc.Massless = true
        desc.Anchored = false
    end
    GaiaShared.create("RigidConstraint", {
        Attachment0 = self.hatAttach,
        Attachment1 = Attach1,
        Parent = Collectable,
    })

    Collectable.Parent = workspace.Tmp.CollectablesGrabMap

    return Collectable
end

function CharBaseS:setCollToItem(assetId, lvl, mu)
    do
        local action = {
            name = "add",
            data = {
                _t = Data.Tools.ToolsTypes.nameData.Collectables.id,
                aId = assetId,
                lvl = lvl,
                mu = mu,
                eq = true,
            },
        }
        self.playerState:set(S.Stores, "Backpack", action)
    end
end

function CharBaseS:handleGrab()
    local function stopGrab(state)
        if self._maid.isDestroyed then return end
    end

    local function startGrab(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "Grab")
        if not next(state.grabs) then return end
        local idx = #state.grabs
        local assetId = state.grabs[idx].id
        local duration = state.grabs[idx].dur
        local lvl = state.grabs[idx].lvl
        local mu = state.grabs[idx].mu
        local assetData = Data.Collectables.Collectables.idData[assetId]
        local rarity = assetData.rarity
        local Collectable = uMaid:Add2(self:getModel(assetData))
        local CollectableHrp = Collectable.PrimaryPart
        uMaid:Add(BigBen.every(30, "Heartbeat", "time_", true):Connect(function()
            CollectableHrp:SetNetworkOwner(self.player)
        end))
        uMaid:Add2(function()
            self.tracks.Grab:Stop()
        end)
        self.tracks.Grab:Play()

        local function becomesItem()
            warn("Collectable becomesItem")
        end

        uMaid:Add2(function()
            do
                local action = {
                    name = "stopGrab",
                    idx = idx,
                }
                self.charState:set(S.Session, "Collectables", action)
            end
        end)

        uMaid:Add2(Promise.any({
            Promise.fromEvent(self.char.Destroying),
            Promise.fromEvent(self.CollectableDroppedRE.OnServerEvent)})
        :andThen(function()
            local collectableSpawnerObj = SharedSherlock:find({"Binders", "getInstById"}, {tag="CollectableSpawner", id=rarity})
            collectableSpawnerObj:spawn({
                id = assetId,
                duration = duration,
                lvl = lvl,
                mu = mu,
            })
            self._maid:Remove("Grab")
        end))
        uMaid:Add2(Promise.fromEvent(self.charState:getEvent(S.Session, "Collectables", "startSurf"))
        :andThen(function()
            self._maid:Remove("Grab")
            Promise.fromEvent(self.charState:getEvent(S.Session, "Collectables", "stopSurf"))
            :timeout(3 * 60)
            :andThen(function()
                self:setCollToItem(assetId, lvl, mu)
            end)
        end))
        uMaid:Add2(self.charState:getEvent(S.Session, "Regions", "InLobby"):Connect(becomesItem))
    end
    self._maid:Add2(self.charState:getEvent(S.Session, "Collectables", "stopGrab"):Connect(stopGrab))
    self._maid:Add2(self.charState:getEvent(S.Session, "Collectables", "startGrab"):Connect(startGrab))
    local state = self.charState:get(S.Session, "Collectables")
    startGrab(state)
end

function CharBaseS:loadAnimations()
    self.tracks = {}
    local Animations = Data.Animations.Animations.R15.Actions
    local animData = {
        {
            name = "Grab",
            anim = Animations.Grab,
            markerCbs = {},
        },
    }
    for i, aData in ipairs(animData) do
        local track = self._maid:Add2(self.charParts.animator:LoadAnimation(aData.anim))
        self.tracks[aData.name] = track
        for _, markerData in ipairs(aData.markerCbs) do
            self._maid:Add(track:GetMarkerReachedSignal(markerData.event):Connect(function()
                self[markerData.cb](self, markerData.kwargs)
            end))
        end
    end
end

function CharBaseS:getStolenModel(assetId, collState)
    local Collectable = Data.Collectables.Collectables.idData[assetId].Model:Clone()

    self.collectableUtils:setMutators(Collectable, collState.mutators)

    Collectable:SetAttribute("Age", collState.age)
    Collectable:AddTag("CollectableAge")

    local hrp = Collectable.HumanoidRootPart
    self.Head = ComposedKey.getFirstDescendant(self.char, {"Head"})
    local Attach0 = GaiaShared.create("Attachment", {
        Parent = hrp,
    })
    Attach0.WorldCFrame = self.hatAttach.WorldCFrame + Vector3.new(0, 1, 0)
    local Attach1 = hrp.AttachmentSteal
    Collisions.setCollisionGroupRecursive(Collectable, CollisionsGroups.names.Collectable)
    Collectable:PivotTo(Attach0.WorldCFrame)

    local Humanoid = Collectable.Humanoid
    Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
    Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    Humanoid.PlatformStand = true

    for i, desc in ipairs(Collectable:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        desc.CanCollide = false
        desc.Massless = true
        desc.Anchored = false
    end
    local RigidConstraint = GaiaShared.create("RigidConstraint", {
        Attachment0 = self.hatAttach,
        Attachment1 = Attach1,
        Parent = Collectable,
    })

    Collectable.Parent = workspace.Tmp

    return Collectable
end

local Promise = Mod:find({"Promise", "Promise"})
function CharBaseS:handleFailSteal(agentCharState)
    local maid = Maid.new()

    local function update()
        self._maid:Remove("Steal")
    end
    maid:Add2(agentCharState:getEvent(S.Session, "Baki", "ragdollFlinge"):Connect(update))

    maid:Add2(Promise.delay(3 * 60):andThen(function()
        self._maid:Remove("Steal")
    end))
    return maid

end

local InstanceDebounce = Mod:find({"Debounce", "InstanceDebounce"})
function CharBaseS:handleCompleteSteal()
    -- Touch base, get stuff
    local maid = Maid.new()

    maid:Add(self.playerBase.BaseEntryToucher.Touched:Connect(InstanceDebounce.playerHrpCooldownPerPlayer(
        function(player)
            if player ~= self.player then return end
            self.completeSteal = true
            self._maid:Remove("Steal")
        end,
        1
    )))

    return maid

end

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
function CharBaseS:startSteal(targetPlayerState, agentCharState, assetId, posId, collState)
    local maid = self._maid:Add2(Maid.new(), "Steal")
    local collectableData = Data.Collectables.Collectables.idData[assetId]
    do
        local action = {
            name = "startSteal",
            aId = assetId,
            mutators = collState.mutators,
            age = collState.age,
        }
        self.playerState:set(S.Session, "Collectables", action)
    end

    do
        local action = {
            name = "startStolen",
            aId = assetId,
            mutators = collState.mutators,
            age = collState.age,
            posId = posId,
        }
        targetPlayerState:set(S.Session, "Collectables", action)
    end

    do
        local action = {
            name = "remove",
            posId = posId,
        }
        targetPlayerState:set(S.Stores, "Collectables", action)
    end

    NotificationStreamRE:FireClient(targetPlayerState.player,
        {
            Text = ("%s STEALING %s"):format(self.player.Name, collectableData.viewName),
        },
        {
            Root = "TopCenter",
            lifetime = 3,
        }
    )

    maid:Add2(function()
        self.tracks.Steal:Stop()
        do
            local action = {
                name = "stopSteal",
            }
            self.playerState:set(S.Session, "Collectables", action)
        end
        if not targetPlayerState.isDestroyed then
            do
                local action = {
                    name = "stopStolen",
                    posId = posId,
                }
                targetPlayerState:set(S.Session, "Collectables", action)
            end
        end

        if self.completeSteal then
            do
                local action = {
                    name = "increment",
                    scoreType = S.Steals,
                    timeType = "allTime",
                    value = 1,
                }
                self.playerState:set(S.Stores, "Scores", action)
                local steals = self.playerState:get(S.Stores, "Scores")[S.Steals]["allTime"]
                self.playerLeaderstats.UpdateLeaderstatsSE:Fire(S.Steals, steals)
            end
            local newPosId = self.playerBase:getEmptyCollectablePosId()
            if newPosId then
                do
                    local action = {
                        name = "add",
                        posId = newPosId,
                        aId = assetId,
                        mutators = collState.mutators,
                        age  = collState.age,
                    }
                    self.playerState:set(S.Stores, "Collectables", action)
                end
                -- NotificationStreamRE:FireClient(self.player,
                --     {
                --         Text = ("You STOLE %s from %s"):format(collectableData.viewName, targetPlayerState.player.Name),
                --     },
                --     {
                --         Root = "TopCenter",
                --     }
                -- )
                -- NotificationStreamRE:FireClient(targetPlayerState.player,
                --     {
                --         Text = ("%s STOLE %s from YOU!"):format(self.player.Name, collectableData.viewName),
                --     },
                --     {
                --         Root = "TopCenter",
                --     }
                -- )
        
            else
                NotificationStreamRE:FireClient(self.player, {
                    Text = (("No space in Tycoon"):format()),
                })
            end
        else
            if not targetPlayerState.isDestroyed then
                do
                    local action = {
                        name = "add",
                        posId = posId,
                        aId = assetId,
                        mutators = collState.mutators,
                        age  = collState.age,
                    }
                    targetPlayerState:set(S.Stores, "Collectables", action)
                end
            end
        end
        self.completeSteal = nil
    end)

    self.tracks.Steal:Play()
    self.StolenModel = maid:Add2(self:getStolenModel(assetId, collState))
    local StolenModelHrp = self.StolenModel.HumanoidRootPart
    maid:Add(BigBen.every(30, "Heartbeat", "time_", true):Connect(function()
        StolenModelHrp:SetNetworkOwner(self.player)
    end))
    maid:Add2(self:handleCompleteSteal())
    maid:Add2(self:handleFailSteal(agentCharState))

    return maid
end

local CFrameUtils = Mod:find({"Mosby", "CFrameUtils"})
function CharBaseS:teleport()
    if Data.Engine.Engine.testSpawnAllTime and RunService:IsStudio() then return end
    print("Teleport")
    local cf = CFrameUtils.pivotOnWorldTop(self.char, self.playerBase.PlayerSRef)
    self.char:PivotTo(cf)
end


function CharBaseS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.char, {
        events = {"CollectableDropped"},
        functions = {},
    }))
end

function CharBaseS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharBaseS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local Devices = ReplicatedStorage.Devices
            self.collectableUtils = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CollectableUtils", inst = Devices.CollectableUtils})
            if not self.collectableUtils then return end

            self.player = PlayerUtils:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            self.Head = ComposedKey.getFirstDescendant(self.char, {"Head"})
            if not self.Head then return end
            self.hatAttach = ComposedKey.getFirstDescendant(self.Head, {"HatAttachment"})
            if not self.hatAttach then return end

            self.Backpack = ComposedKey.getFirstDescendant(self.player, {"Backpack"})
            if not self.Backpack then return end

            self.rootAttach = ComposedKey.getFirstDescendant(self.char, {"HumanoidRootPart", "RootAttachment"})
            if not self.rootAttach then return end

            self.baseId = self.player:GetAttribute("baseId")
            if not self.baseId then return end

            self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            if not self.TycoonArea then return end

            self.BasesF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="Bases"})
            if not self.BasesF then return end
            self.BasesF = self.BasesF:FindFirstChild("Bases")
            if not self.BasesF then return end

            self.Base = ComposedKey.getFirstDescendant(self.BasesF, {self.baseId, "Base"})
            if not self.Base then return end

            self.PlayerSRef = ComposedKey.getFirstDescendant(self.Base, {"Skeleton", "PlayerSRef"})
            if not self.PlayerSRef then return end

            local bindersData = {
                {"CharParts", self.char},
                {"CharState", self.char},
                {"CharProps", self.char},
                {"PlayerState", self.player},
                {"PlayerBase", self.player},
                {"PlayerLeaderstats", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=nil
    })
end

function CharBaseS:Destroy()
    self._maid:Destroy()
end

return CharBaseS