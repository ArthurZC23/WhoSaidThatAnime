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
local Welder = Mod:find({"Welder"})

local function setAttributes()

end
setAttributes()

local CharCollectablesS = {}
CharCollectablesS.__index = CharCollectablesS
CharCollectablesS.className = "CharCollectables"
CharCollectablesS.TAG_NAME = CharCollectablesS.className

function CharCollectablesS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharCollectablesS)

    if not self:getFields() then return end
    self:loadAnimations()
    self:handleGrabCollectable()

    return self
end

function CharCollectablesS:handleGrabCollectable()
    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateGrab")
        local collStateData = state.grab
        if not collStateData then return end

        uMaid:Add2(function()
            self.tracks.GrabCollectable:Stop()
        end)

        local collectableId = collStateData.assetId
        local collectableData = Data.Collectables.Collectables.idData[collectableId]
        self.tracks.GrabCollectable:Play()

        local Collectable = uMaid:Add2(collectableData.MapSpawn:Clone())
        self.collectableUtils:setMutators(Collectable, collStateData.mutators)

        for _, desc in ipairs(Collectable:GetDescendants()) do
            if not desc:IsA("BasePart") then continue end
            desc.Anchored = true
            desc.CanCollide = false
            desc.Massless = true
        end
        local cf0 = self.charParts.head:GetPivot()
        Collectable:PivotTo(cf0 + 4 * Vector3.yAxis)

        local A1 = self.FaceCenterAttachment:Clone()
        A1.CFrame = CFrame.new(0, 2.5, 0)
        A1.Parent = self.FaceCenterAttachment.Parent

        Welder.weld(Collectable)
        uMaid:Add2(GaiaShared.create("RigidConstraint", {
            Parent = Collectable,
            Attachment0 = Collectable.Skeleton.SRefSpawn.Attachment,
            Attachment1 = A1,
        }))

        Collectable.Parent = workspace.Tmp

        uMaid:Add2(self:handleBaseDelivery())
        uMaid:Add2(self:handleGetHit())
    end
    self._maid:Add2(self.charState:getEvent(S.Session, "Collectables", "stopGrab"):Connect(update))
    self._maid:Add2(self.charState:getEvent(S.Session, "Collectables", "startGrab"):Connect(update))
    local state = self.charState:get(S.Session, "Collectables")
    update(state)
end

function CharCollectablesS:getCollectablePosId(newCollData)
    local playerSessionCollectables = self.playerState:get(S.Session, "Collectables")
    local newTier = newCollData.tier
    local groupTierPosId = playerSessionCollectables.groups.tierPosId[newTier] or {}

    -- -- Dont start with head
    -- if not next(groupTierPosId) then
        -- return Data.Collectables.Collectables.HeadPiecesEncoder.Head
    -- end

    local available = {}
    for _, posId in pairs(Data.Collectables.Collectables.HeadPiecesEncoder) do
        available[posId] = true
    end
    for posId, uids in pairs(groupTierPosId) do
        if next(uids) then available[posId] = nil end
    end
    if next(available) then
        local playerStoresCollectables = self.playerState:get(S.Stores, "Collectables")
        for posId in pairs(available) do
            if playerStoresCollectables.eq[posId] == nil then
                return posId
            end
        end
        local posId, _ = next(available)
        return posId
    end

    -- Random repeated
    local totalSize = TableUtils.len(Data.Collectables.Collectables.HeadPiecesEncoder)
    local posId = tostring(Random.new():NextInteger(1, totalSize))
    return posId
end

local InstanceDebounce = Mod:find({"Debounce", "InstanceDebounce"})
function CharCollectablesS:handleBaseDelivery()
    local maid = Maid.new()

    self.GetCollectableToucher.CanQuery = true
    self.GetCollectableToucher.CanTouch = true
    maid:Add2(self.GetCollectableToucher.Touched:Connect(InstanceDebounce.playerHrpCooldownPerPlayer(
            function(player, char, candidate)
                if char ~= self.char then return end
                local state = self.charState:get(S.Session, "Collectables")
                if not state.grab then return end

                local playerStoreCollectables = self.playerState:get(S.Stores, "Collectables")

                local collStateData = state.grab
                do
                    local action = {
                        name = "stopGrab",
                    }
                    self.charState:set(S.Session, "Collectables", action)
                end

                do
                    local action = {
                        name = "playSfx",
                        sfx = "PlaceDown",
                    }
                    self.playerState:set(S.Session, "Ux", action)
                end

                local newData = Data.Collectables.Collectables.idData[collStateData.aId]
                local posId = self:getCollectablePosId(newData)

                do
                    local action = {
                        name = "add",
                        aId = collStateData.aId,
                        posId = posId,
                        mutators = collStateData.mutators,
                    }
                    self.playerState:set(S.Stores, "Collectables", action)
                end

                playerStoreCollectables = self.playerState:get(S.Stores, "Collectables")
                local newUid = playerStoreCollectables.nextCollId
                newUid = tostring(tonumber(newUid) - 1)

                local eqUid = playerStoreCollectables.eq[posId]

                if not eqUid then
                    do
                        local action = {
                            name = "eq",
                            posId = posId,
                            uid = newUid,
                            ux = "newCollEq",
                        }
                        self.playerState:set(S.Stores, "Collectables", action)
                    end

                    do
                        local action = {
                            name = "stopGrab",
                            aId = collStateData.aId,
                            posId = posId,
                        }
                        self.charState:set(S.Session, "Ux", action)
                    end

                else
                    -- local eqData = Data.Collectables.Collectables.idData[eqStateData.assetId]
                    -- if newData.tier > eqData.tier then
                    --     do
                    --         local action = {
                    --             name = "eq",
                    --             posId = posId,
                    --             uid = newUid
                    --         }
                    --         self.playerState:set(S.Stores, "Collectables", action)
                    --     end
                    -- else

                    -- end
                end
            end,
            0.5
        )))

    return maid
end

function CharCollectablesS:handleGetHit()
    local maid = Maid.new()

    return maid
end

function CharCollectablesS:loadAnimations()
    self.tracks = {}
    local animData = {
        {
            name = "GrabCollectable",
            anim = Data.Animations.Animations.R15.Actions.GrabCollectable,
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

function CharCollectablesS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.char, {
        events = {},
        functions = {},
    }))
end

function CharCollectablesS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharCollectablesS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local Devices = ReplicatedStorage.Devices
            self.collectableUtils = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CollectableUtils", inst = Devices.CollectableUtils})
            if not self.collectableUtils then return end

            self.player = PlayerUtils:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            self.Backpack = ComposedKey.getFirstDescendant(self.player, {"Backpack"})
            if not self.Backpack then return end

            self.rootAttach = ComposedKey.getFirstDescendant(self.char, {"HumanoidRootPart", "RootAttachment"})
            if not self.rootAttach then return end

            self.FaceCenterAttachment = ComposedKey.getFirstDescendant(self.char, {"Head", "FaceCenterAttachment"})
            if not self.FaceCenterAttachment then return end

            self.RightGripAttachment = ComposedKey.getFirstDescendant(self.char, {"RightHand", "RightGripAttachment"})
            if not self.RightGripAttachment then return end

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

            self.GetCollectableToucher = ComposedKey.getFirstDescendant(self.Base, {"Skeleton", "GetCollectableToucher"})
            if not self.GetCollectableToucher then return end

            local bindersData = {
                {"PlayerState", self.player},
                {"CharParts", self.char},
                {"CharState", self.char},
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

function CharCollectablesS:Destroy()
    self._maid:Destroy()
end

return CharCollectablesS