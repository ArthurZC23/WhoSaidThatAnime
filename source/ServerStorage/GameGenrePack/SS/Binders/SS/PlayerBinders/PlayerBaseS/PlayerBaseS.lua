warn("Close other player base")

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

local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local function setAttributes()

end
setAttributes()

local PlayerBaseS = {}
PlayerBaseS.__index = PlayerBaseS
PlayerBaseS.className = "PlayerBase"
PlayerBaseS.TAG_NAME = PlayerBaseS.className

function PlayerBaseS.new(player)
    local self = {
        player = player,
        _maid = Maid.new(),
        Collectables = {},
    }
    setmetatable(self, PlayerBaseS)

    if not self:getFields1() then return end
    self:setPlayerNetwork()
    self:createRemotes()
    -- self:handleLock()
    self:setPlayerBase()
    self:addPlayerBaseFolder()
    if not self:getFields2() then return end
    self:handleBaseUpgrade()
    -- -- self:setShopsNpcs()
    self:customizePlayerBase()
    -- self:handleLowerBoundMoney()
    -- -- self:setStartLock()
    self:handleAddRemoveCollectables()

    return self
end

function PlayerBaseS:isPosIdEmpty(collState, posId)
    for uid, collData in pairs(collState.st) do
        if collData.posId == posId then
            warn(("([PlayerBaseS:handleAddRemoveCollectables] posId %s is already taken by %s"):format(posId, uid))
            return
        end
    end
    return true
end

function PlayerBaseS:getCollUidFromPosId(collState, posId)
    local collUid
    for uid, collData in pairs(collState.st) do
        if collData.posId ~= posId then continue end
            collUid = uid
    end
    return collUid
end

function PlayerBaseS:handleAddRemoveCollectables()
    self.network:Connect(self.AddCollectableToBaseRE.OnServerEvent, function(player, posId, aId)
        local collState = self.playerState:get(S.Stores, "Collectables")
        if not self:isPosIdEmpty(collState, posId) then return end
        if self.player:GetAttribute("eqCollAid") ~= aId then return end
        local uid = self.player:GetAttribute("eqCollBackpackUid")
        if not uid then return end
        local char = player.Character
        if not char then return end
        local charTools = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharTools", inst = char})
        if not charTools then return end
        local Tool = charTools.tools[uid]
        if not Tool then return end

        do
            local action = {
                name = "add",
                aId = aId,
                posId = posId,
                mu =  {},
                lvl = 1,
            }
            self.playerState:set(S.Stores, "Collectables", action)
        end

        warn("Add coll to base")

        Tool:Destroy()
    end)

    self.network:Connect(self.RemoveCollectableToBaseRE.OnServerEvent, function(player, posId)
        local uid = self:getCollUidFromPosId(posId)
        do
            local action = {
                name = "remove",
                uid = uid,
            }
            self.playerState:set(S.Stores, "Collectables", action)
        end
        warn("Becomes item in player backpack")
    end)
end

function PlayerBaseS:handleBaseUpgrade()
    for _, desc in ipairs(self.Base:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        desc.Transparency = 1
        desc.CanCollide = false
    end

    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateBaseUpgrade")
        local currentUpgrade = state.baseUpgrade
        local numPos = 0
        for i = 1, currentUpgrade do
            local baseData = Data.Bases.Bases.baseUpgrades[tostring(i)]
            if baseData.cumulativeRewards.baseViews then
                for _, baseView in ipairs(baseData.cumulativeRewards.baseViews) do
                    local Model = ComposedKey.getFirstDescendant(self.Base, {"Model", baseView})
                    for _, desc in ipairs(Model:GetDescendants()) do
                        if not desc:IsA("BasePart") then continue end
                        if desc.Parent.Name == "Skeleton" then continue end
                        desc.Transparency = desc:GetAttribute("transpDefault") or 0
                        desc.CanCollide = desc:GetAttribute("canCollide") or true
                    end
                end
            end

            if baseData.cumulativeRewards.numPos then
                numPos += baseData.cumulativeRewards.numPos
            end
        end
        print("numPos", numPos)
        if state.numPos < numPos then
            do
                local action = {
                    name = "setNumPositions",
                    value = numPos,
                }
                self.playerState:set(S.Stores, "Bases", action)
            end
        end
        numPos = math.max(state.numPos, numPos)
        local numCollectables = TableUtils.len(self.Collectables)
        if numCollectables < numPos then
            for j = numCollectables + 1, numPos do
                -- print("Collectable", j)
                local posId = tostring(j)
                local CollectableF = self.CollectableF[posId]
                CollectableF.Model:Destroy()
                local CollectableSRef = ComposedKey.getFirstDescendant(CollectableF, {"Skeleton", "SRef"})
                local Collectable = ReplicatedStorage.Assets.Models.Bases.CollectableProto:Clone()
                Collectable:PivotTo(CollectableSRef:GetPivot())
                Collectable.Name = "Model"
                Collectable:SetAttribute("posId", posId)
                Collectable:AddTag("CollectableBaseSpot")
                Collectable.Parent = CollectableF
                self.Collectables[posId] = Collectable
                print(("posId Collectable is: %s"):format(self.Collectables[posId]:GetFullName()))
            end
        end
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Bases", "setBaseUpgrade"):Connect(update))
    local state = self.playerState:get(S.Stores, "Bases")
    update(state)
end

function PlayerBaseS:handleLock()
    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateLock")
        if state.lock.timer then
            uMaid:Add2(self:lockWall())
        else
            self._maid:Remove("LockedBase")
            self._maid:Remove("UpdateLock")
        end
    end

    self._maid:Add2(self.playerState:getEvent(S.Session, "Bases", "setLock"):Connect(update))
    local state = self.playerState:get(S.Session, "Bases")
    update(state)
end

function PlayerBaseS:setShopsNpcs()
    self.ShopFood_1 = self._maid:Add2(ReplicatedStorage.Assets.Models.Shops.ShopFood_1:Clone())
    self.ShopFood_1:PivotTo(self.PlayerSRef:GetPivot())
    self.ShopFood_1:SetAttribute("shopName", "ShopFood_1")
    self.ShopFood_1:SetAttribute("playerId", self.player.UserId)
    self.ShopFood_1:AddTag("ShopPhy")
    self.ShopFood_1.Parent = self.Base

    self.NpcShopFood_1 = self.ShopFood_1.Npc
    self.NpcShopFood_1:SetAttribute("uid", ("NpcShopFood_1_%s"):format(self.player.UserId))
    self.NpcShopFood_1:AddTag("EzRef")
    self.NpcShopFood_1:AddTag("CharParts")
    self.NpcShopFood_1:AddTag("Npc")
    self.NpcShopFood_1:SetAttribute("animationId", "81418601487263")
    self.NpcShopFood_1:AddTag("LoopAnimation")
end


local GaiaShared = Mod:find({"Gaia", "Shared"})
function PlayerBaseS:addPlayerBaseFolder()
    self.BaseF = self._maid:Add2(GaiaShared.create("Folder", {
        Name = ("BaseFolder_%s"):format(self.player.UserId),
        Parent = workspace.Tmp,
    }))
end

local Promise = Mod:find({"Promise", "Promise"})
function PlayerBaseS:handleLowerBoundMoney()
    -- Cannot have 0 money
    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateMinMoney")
        local minValue = Data.Collectables.Collectables.idData["1"].price.value
        if state.current < minValue then
            local duration = 60
            if RunService:IsStudio() then
                duration = 10
            end
            uMaid:Add2(Promise.delay(duration):andThen(function()
                task.defer(function()
                    do
                        local action = {
                            name = "Increment",
                            value = 2 * minValue - state.current,
                        }
                        self.playerState:set(S.Stores, "Money_1", action)
                    end
                end)
            end))
        end
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Money_1", "Update"):Connect(update))
    local state = self.playerState:get(S.Stores, "Money_1")
    update(state)
end


local Calculators = Mod:find({"Hamilton", "Calculators", "Calculators"})
function PlayerBaseS:handleCollectZone()
    local maid = Maid.new()

    local function update(state)
        if maid.isDestroyed then return end
        local uMaid = maid:Add2(Maid.new(), "UpdateCollectZoneCashMultiplier")
        local baseValue = 1
        local value = Calculators.calculateNoRound(self.playerState, S.Money_1, baseValue, S.MoneySourceAsset)
        self.CashMultiplier.Text = ("x%s"):format(value)
    end
    maid:Add2(self.playerState:getEvent(S.Session, "Multipliers", "updateMultiplier"):Connect(update))
    local state = self.playerState:get(S.Session, "Multipliers")
    update(state)

    return maid
end

function PlayerBaseS:getEmptyCollectablePosId()
    local baseState = self.playerState:get(S.Stores, "Bases")
    local collectableStoresState = self.playerState:get(S.Stores, "Collectables")
    local collectableSessionState = self.playerState:get(S.Session, "Collectables")
    local maxCollectables = baseState.numPos
    for i = 1, maxCollectables do
        local posId = tostring(i)
        if
            collectableStoresState.st[posId] == nil
            and collectableSessionState.mv[posId] == nil
            and collectableSessionState.stolen[posId] == nil
        then return posId end
    end
    return
end

function PlayerBaseS:setPlayerBaseIcon()
    local maid = Maid.new()

    local function addThumb(state)
        if maid.isDestroyed then return end
        if not state.thumbs[self.player.Name] then return end
        self.PlayerBaseMarker.Icon.ImageLabel = state.thumbs[self.player.Name]["HS352"]
    end
    maid:Add2(gameState:getEvent(S.Session, "PlayerThumbnails", "setThumbnails"):Connect(addThumb), "UpdateThumb")
    addThumb(gameState:get(S.Session, "PlayerThumbnails"))
    self.PlayerBaseMarker.TextLabel.Text = self.player.Name

    return maid
end

local InstanceDebounce = Mod:find({"Debounce", "InstanceDebounce"})
function PlayerBaseS:handleLockBase()
    local maid = Maid.new()

    maid:Add2(self.LockButtonToucher.Touched:Connect(InstanceDebounce.playerHrpCooldownPerPlayer(
        function(player)
            if player ~= self.player then return end
            local offset = 60
            local currentRebirth = self.playerState:get(S.Stores, "Rebirth").cur
            for i = 1, tonumber(currentRebirth) do
                local rebData = Data.Rebirth.Rebirth.idData[tostring(i)]
                if not rebData.cumulativeRewards.lockBaseExtra then continue end
                offset += rebData.cumulativeRewards.lockBaseExtra
            end
            -- if RunService:IsStudio() then
            --     offset = 5
            -- end
            self:setLock(offset)
        end,
        1
    )))

    return maid
end

function PlayerBaseS:setLock(duration)
    local baseState = self.playerState:get(S.Session, "Bases")
    if baseState.lock.timer then return end

    local maid = self._maid:Add2(Maid.new(), "LockedBase")

    local t1 = Cronos:getTime() + duration
    maid:Add2(Promise.delay(duration):andThen(function()
        self._maid:Remove("LockedBase")
        self._maid:Remove("LockedBase")
    end))
    maid:Add2(function()
        task.defer(function()
            do
                local action = {
                    name = "setLock",
                }
                self.playerState:set(S.Session, "Bases", action)
            end
        end)
    end)
    do
        local action = {
            name = "setLock",
            t1 = t1,
        }
        self.playerState:set(S.Session, "Bases", action)
    end
end

function PlayerBaseS:setStartLock()
    local duration = 30
    if RunService:IsStudio() then
        duration = 1
    end
    self:setLock(duration)
end

function PlayerBaseS:lockWall()
    local maid = Maid.new()

    maid:Add2(function()
        -- self.BaseLockWalls.CanCollide = false
        self.BaseLockWalls:SetAttribute("Locked", nil)
        self.BaseLockWalls:RemoveTag("BaseLockWalls")
        for _, desc in ipairs(self.BaseLockLasers:GetDescendants()) do
            if not desc:IsA("BasePart") then continue end
            desc.Transparency = 1
        end
    end)
    -- self.BaseLockWalls.CanCollide = true
    self.BaseLockWalls:SetAttribute("Locked", self.player.UserId)
    self.BaseLockWalls:AddTag("BaseLockWalls")
    for _, desc in ipairs(self.BaseLockLasers:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        if desc.Name == "Laser" then
            desc.Transparency = 0.5
        else
            desc.Transparency = 0
        end
    end

    return maid
end

function PlayerBaseS:handleFriendPermission()

end


function PlayerBaseS:setPlayerBase()
    self.baseId = self.baseSpawner:getEmptyBaseId()
    local player = self.playerState.player
    self._maid:Add2(function()
        do
            local action = {
                name = "removePlayerBase",
                id = self.baseId,
            }
            gameState:set(S.Session, "Bases", action)
        end
    end)
    do
        local action = {
            name = "setBase",
            id = self.baseId,
        }
        self.playerState:set(S.Session, "Bases", action)
    end
    do
        local action = {
            name = "addPlayerBase",
            id = self.baseId,
            playerId = player.UserId,
        }
        gameState:set(S.Session, "Bases", action)
    end
    player:SetAttribute("baseId", self.baseId)
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PlayerBaseS:customizePlayerBase()
    self._maid:Add2(self:setPlayerBaseIcon())
    self._maid:Add2(self:handleCollectZone())
    -- self._maid:Add2(self:handleLockBase())
    self._maid:Add2(self:handleMoneyPoolsToucher())
    self._maid:Add2(self:handleMoneyPoolsView())
    self._maid:Add2(self:handleOfflineMoneyPoolsView())
end

function PlayerBaseS:handleMoneyPoolsToucher()
    local maid = Maid.new()
    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateMoneyPoolsTouchers")
        for posId, collectableState in pairs(state.st) do
            uMaid:Add2(WaitFor.Get({
                getter = function()
                    local CollectableF = self.CollectableF[posId]
                    local Toucher = ComposedKey.getFirstDescendant(CollectableF, {"Skeleton", "GrabMoneyToucher"})
                    if not Toucher then return end
                    local res = {
                        Toucher = Toucher,
                    }
                    return res
                end,
                keepTrying = function()
                    return self.player.Parent and self.player:HasTag(PlayerBaseS.TAG_NAME)
                end,
            })
            :andThen(function(res)
                local Toucher = res.Toucher
                Toucher.CanTouch = true
                uMaid:Add2(Toucher.Touched:Connect(InstanceDebounce.playerHrpCooldownPerPlayer(
                    function(player)
                        if player ~= self.player then return end
                        local moneyType = S.Money_1
                        local baseState = self.playerState:get(S.Stores, "Bases")
                        do
                            local value = baseState.pool[posId]
                            do
                                local action = {
                                    name = "resetMoneyPool",
                                    posId = posId,
                                }
                                self.playerState:set(S.Stores, "Bases", action)
                            end
                            if value then
                                local action = {
                                    name = "Increment",
                                    value = value,
                                    ux = true,
                                }
                                self.playerState:set(S.Stores, moneyType, action)
                            end
                        end
                        do
                            local offlineValue = baseState.poolOff[posId]
                            if offlineValue then
                                do
                                    local action = {
                                        name = "resetMoneyOfflinePool",
                                        posId = posId,
                                    }
                                    self.playerState:set(S.Stores, "Bases", action)
                                end
                                do
                                    local action = {
                                        name = "Increment",
                                        value = offlineValue,
                                        ux = true,
                                    }
                                    self.playerState:set(S.Stores, moneyType, action)
                                end
                            end
                        end
                    end,
                    1
                )))
            end))
        end
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Collectables", "set"):Connect(update))
    local state = self.playerState:get(S.Stores, "Collectables")
    update(state)

    return maid
end

function PlayerBaseS:handleOfflineMoneyPoolsView()
    local maid = Maid.new()

    local function update(state, action)
        if self._maid.isDestroyed then return end
        local posId = action.posId
        local uMaid = self._maid:Add2(Maid.new(), "UpdateOfflineMoneyPoolsView")
        uMaid:Add2(WaitFor.Get({
            getter = function()
                local CollectableF = self.CollectableF[posId]
                local MoneyPoolGui = SharedSherlock:find({"EzRef", "GetSync"}, {inst=CollectableF, refName="MoneyPool"})
                if not MoneyPoolGui then return end
                if not MoneyPoolGui:HasTag("MoneyPool") then MoneyPoolGui:AddTag("MoneyPool") end
                local res = {
                    MoneyPoolGui = MoneyPoolGui,
                }
                return res
            end,
            keepTrying = function()
                return self.player.Parent and self.player:HasTag(PlayerBaseS.TAG_NAME)
            end,
        })
        :andThen(function(res)
            local MoneyPoolGui = res.MoneyPoolGui
            local value = state.poolOff[posId]
            if value and value > 0 then
                MoneyPoolGui:SetAttribute("MoneyPoolOffline", value)
            else
                MoneyPoolGui:SetAttribute("MoneyPoolOffline", nil)
            end
        end))
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Bases", "setMoneyOfflinePool"):Connect(update))
    local state = self.playerState:get(S.Stores, "Bases")
    for posId, value in pairs(state.poolOff) do
        update(state, {posId = posId, value = value})
    end

    return maid
end

function PlayerBaseS:handleMoneyPoolsView()
    local maid = Maid.new()

    local function update(state, action)
        if self._maid.isDestroyed then return end
        local posId = action.posId
        local uMaid = self._maid:Add2(Maid.new(), "UpdateMoneyPoolsView")
        uMaid:Add2(WaitFor.Get({
            getter = function()
                local CollectableF = self.CollectableF[posId]
                local MoneyPoolGui = SharedSherlock:find({"EzRef", "GetSync"}, {inst=CollectableF, refName="MoneyPool"})
                if not MoneyPoolGui then return end
                if not MoneyPoolGui:HasTag("MoneyPool") then MoneyPoolGui:AddTag("MoneyPool") end
                local res = {
                    MoneyPoolGui = MoneyPoolGui,
                }
                return res
            end,
            keepTrying = function()
                return self.player.Parent and self.player:HasTag(PlayerBaseS.TAG_NAME)
            end,
        })
        :andThen(function(res)
            local MoneyPoolGui = res.MoneyPoolGui
            local value = state.pool[posId]
            if value and value > 0 then
                MoneyPoolGui:SetAttribute("MoneyPool", value)
            else
                MoneyPoolGui:SetAttribute("MoneyPool", nil)
            end
        end))
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Bases", "setMoneyPool"):Connect(update))
    local state = self.playerState:get(S.Stores, "Bases")
    for posId, value in pairs(state.pool) do
        update(state, {posId = posId, value = value})
    end

    return maid
end

function PlayerBaseS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {"AddCollectableToBase", "RemoveCollectableToBase"},
        functions = {},
    }))
end

function PlayerBaseS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
    self.network:addDebounce({
        args={self.player, 0.1},
    })
end

function PlayerBaseS:getFields1()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            local Devices = ReplicatedStorage.Devices
            self.baseSpawner = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "BaseSpawner", inst = Devices.BaseSpawner})
            if not self.baseSpawner then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=nil
    })
end

function PlayerBaseS:getFields2()
    return WaitFor.GetAsync({
        getter=function()
            self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            if not self.TycoonArea then return end

            self.BasesF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="Bases"})
            if not self.BasesF then return end
            self.BasesF = self.BasesF:FindFirstChild("Bases")
            if not self.BasesF then return end

            self.Base = ComposedKey.getFirstDescendant(self.BasesF, {self.baseId, "Base"})
            if not self.Base then return end

            -- self.BaseEntryToucher = ComposedKey.getFirstDescendant(self.Base, {"Skeleton", "BaseEntryToucher"})
            -- if not self.BaseEntryToucher then return end

            self.PlayerSRef = ComposedKey.getFirstDescendant(self.Base, {"Skeleton", "PlayerSRef"})
            if not self.PlayerSRef then return end

            self.PlayerBaseMarker = ComposedKey.getFirstDescendant(self.Base, {"Skeleton", "PlayerBaseMarkerSRef", "Attachment", "PlayerBaseMarker"})
            if not self.PlayerBaseMarker then return end

            -- self.CollectZoneToucher = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.Base, refName=("CollectZoneToucher")})
            -- if not self.CollectZoneToucher then return end

            -- self.CashMultiplier = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.Base, refName=("CashMultiplier")})
            -- if not self.CashMultiplier then return end

            -- self.LockButtonToucher = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.Base, refName=("LockButtonToucher")})
            -- if not self.LockButtonToucher then return end

            -- self.BaseLock = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.Base, refName=("BaseLock")})
            -- if not self.BaseLock then return end

            -- self.BaseLockWalls = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.BaseLock, refName=("Walls")})
            -- if not self.BaseLockWalls then return end

            -- self.BaseLockLasers = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.BaseLock, refName=("BaseLockLasers")})
            -- if not self.BaseLockLasers then return end

            -- self.BaseLockLasers = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.BaseLock, refName=("BaseLockLasers")})
            -- if not self.BaseLockLasers then return end

            local maxCollectables = Data.Bases.Bases.maxCollectables
            self.CollectableF = {}
            for i = 1, maxCollectables do
                self.CollectableF[tostring(i)] = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.Base, refName=("Collectable_%s"):format(tostring(i))})
            end
            if TableUtils.len(self.CollectableF) ~= maxCollectables then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=nil
    })
end

function PlayerBaseS:Destroy()
    self._maid:Destroy()
end

return PlayerBaseS