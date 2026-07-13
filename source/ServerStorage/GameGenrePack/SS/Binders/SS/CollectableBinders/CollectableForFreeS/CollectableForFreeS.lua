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

local CollectableForFreeS = {}
CollectableForFreeS.__index = CollectableForFreeS
CollectableForFreeS.className = "CollectableForFree"
CollectableForFreeS.TAG_NAME = CollectableForFreeS.className

function CollectableForFreeS.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableForFreeS)

    if not self:getFields() then return end
    self:setNetworkOwner()
    self:setFreeInterface()

    return self
end

function CollectableForFreeS:setNetworkOwner()
    self._maid:Add(BigBen.every(2, "Heartbeat", "time_", true):Connect(function()
        self.hrp:SetNetworkOwner(nil)
    end))
end

function CollectableForFreeS:setFreeInterface()
    self:addProximityPrompt()
    self:handleSaleRequest()
end

function CollectableForFreeS:addProximityPrompt()
    self.proxPrompt = self._maid:Add2(GaiaShared.create("ProximityPrompt", {
        Parent = self.attach,
        ClickablePrompt = true,
        Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
        GamepadKeyCode = Enum.KeyCode.ButtonX,
        KeyboardKeyCode = Enum.KeyCode.E,
        MaxActivationDistance = 20,
        ActionText = "FREE!",
        HoldDuration = 0.25,
        RequiresLineOfSight = false,
    }))
end

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
function CollectableForFreeS:handleSaleRequest()
    self._maid:Add2(self.proxPrompt.Triggered:Connect(function(player)
        local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = player})
        if not playerState then return end

        local playerBase = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerBase", inst = player})
        if not playerBase then return end

        local hasSpace = self.collectableUtils:playerHasCollectableSpaceInTycoon(playerState)
        if not hasSpace then return end

        local collectablesSessionState = playerState:get(S.Session, "Collectables")
        local isStealing = collectablesSessionState.stealing
        if isStealing then
            NotificationStreamRE:FireClient(playerState.player, {
                Text = (("Cannot buy while stealing!"):format(Data.Collectables.Collectables.viewName)),
            })
            return
        end

        local posId = playerBase:getEmptyCollectablePosId()

        local collectableData = Data.Collectables.Collectables.idData[self.id]
        -- local priceData = collectableData.price
        -- local moneyState = playerState:get(S.Stores, priceData.moneyType)
        -- local current = moneyState.current
        -- if current < priceData.value then
        --     NotificationStreamRE:FireClient(player, {
        --         Text = ("Not enough money!"),
        --     })
        --     return
        -- end
        local baseState = playerState:get(S.Session, "Bases")
        local baseId = baseState.base
        local BaseCollectableWp = ComposedKey.getFirstDescendant(self.BasesF, {baseId, "Base", "Skeleton", "CollectableSRef"})
        if not BaseCollectableWp then
            NotificationStreamRE:FireClient(player, {
                Text = ("You don't have a base!"),
            })
            return
        end

        -- do
        --     local action = {
        --         name = "Decrement",
        --         value = priceData.value,
        --         ux = true,
        --     }
        --     playerState:set(S.Stores, priceData.moneyType, action)
        -- end
        self._maid:Remove("SaleRequest")
        self.proxPrompt.Enabled = false
        self:moveToOwnerBase(playerState, BaseCollectableWp, posId)

    end), "SaleRequest")
end

function CollectableForFreeS:moveToOwnerBase(playerState, BaseCollectableWp, posId)
    self._maid:Remove("Walk")
    local mutators = self.collectableUtils:getMutators(self.MutatorsF)
    do
        local action = {
            name = "addMoving",
            posId = posId,
            aId = self.id,
            mutators = mutators,
        }
        playerState:set(S.Session, "Collectables", action)
    end
    local res = self:DirectWalk(BaseCollectableWp:GetPivot().Position)
    self._maid:Add2(res.maid)
    self._maid:Add2(res.promise
    :andThen(function()
        do
            local action = {
                name = "removeMoving",
                posId = posId,
            }
            playerState:set(S.Session, "Collectables", action)
        end
        do
            local action = {
                name = "add",
                posId = posId,
                aId = self.id,
                mutators = mutators,
                age = self.RootModel:GetAttribute("Age"),
            }
            playerState:set(S.Stores, "Collectables", action)
        end
        self.RootModel:Destroy()
    end))
end

function CollectableForFreeS:setAnimation()
    local collectableData = Data.Collectables.Collectables.idData[self.id]
    if collectableData.animations then
        local Animator = self.humanoid.Animator
        local Track = self._maid:Add2(Animator:LoadAnimation(collectableData.animations.walk))
        Track:Play()
    end
end

function CollectableForFreeS:DirectWalk(targetPoint, kwargs)
    local maid = Maid.new()

    if script:GetAttribute("ShowDirectWalkTarget") then
        self.DirectWalkDebugIdx = self.DirectWalkDebugIdx or 0
        self.DirectWalkDebugIdx += 1
        local debugPart = self._maid:Add2(GaiaShared.clone(ReplicatedStorage.Assets.Parts.DebugIdx, {
            Name = ("DirectWalkDebug_%s"):format(self.DirectWalkDebugIdx),
            Size = Vector3.new(1, 1, 1),
            Transparency = 0.5,
            Position = targetPoint,
            Parent = workspace.Studio.Tmp
        }))
        debugPart.SurfaceGui.TextLabel.Text = tostring(self.DirectWalkDebugIdx)
        if kwargs._type == "target" then
            debugPart.Color = Color3.fromRGB(255, 0, 0)
        elseif kwargs._type == "navigation" then
            debugPart.Color = Color3.fromRGB(0, 255, 0)
        elseif kwargs._type == "unstucking" then
            debugPart.Color = Color3.fromRGB(0, 0, 255)
        elseif kwargs._type == "directNavigation" then
            debugPart.Color = Color3.fromRGB(0, 0, 255)
        end
    end

    maid:Add2(BigBen.every(3, "Heartbeat", "time_", true):Connect(function()
        self.humanoid:MoveTo(targetPoint)
    end), "DirectWalk")

    local res = {
        promise = Promise.fromEvent(self.humanoid.MoveToFinished):andThen(function()
            -- print("MoveToFinished")
        end),
        maid = maid,
    }
    return res
end

function CollectableForFreeS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.RootModel, {
        events = {},
        functions = {},
    }))
end

function CollectableForFreeS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableForFreeS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local Devices = ReplicatedStorage.Devices
            self.collectableUtils = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CollectableUtils", inst = Devices.CollectableUtils})
            if not self.collectableUtils then return end

            self.id = self.RootModel:GetAttribute("CollectableId")
            if not self.id then return end

            self.Pp = self.RootModel.PrimaryPart
            if not self.Pp then return end

            self.hrp = self.RootModel:FindFirstChild("HumanoidRootPart")
            if not self.hrp then return end

            self.humanoid = self.RootModel:FindFirstChild("Humanoid")
            if not self.humanoid then return end

            self.attach = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="ProximityPromptAttach"})
            if not self.attach then return end

            self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            if not self.TycoonArea then return end

            self.SpawnPoint = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="SpawnPoint"})
            if not self.SpawnPoint then return end

            self.DespawnPoint = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="DespawnPoint"})
            if not self.DespawnPoint then return end

            self.BasesF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="Bases"})
            if not self.BasesF then return end
            self.BasesF = self.BasesF:FindFirstChild("Bases")
            if not self.BasesF then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            self.MutatorsF = ComposedKey.getFirstDescendant(self.RootModel, {"Attributes", "Mutators"})
            if not self.MutatorsF then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableForFreeS:Destroy()
    self._maid:Destroy()
end

return CollectableForFreeS