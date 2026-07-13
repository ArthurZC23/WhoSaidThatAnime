
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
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
local Cronos = Mod:find({"Cronos", "Cronos"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local function setAttributes()

end
setAttributes()

local CollectableInTycoonS = {}
CollectableInTycoonS.__index = CollectableInTycoonS
CollectableInTycoonS.className = "CollectableInTycoon"
CollectableInTycoonS.TAG_NAME = CollectableInTycoonS.className

function CollectableInTycoonS.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableInTycoonS)

    if not self:getFields() then return end
    self:giveOfflineMoney()
    self:handleMoneySource()
    self:handleSellInterface()
    self:handleFeedInterface()
    self:handleStealInterface()
    -- self.RootModel:AddTag("CollectableTyconGui")

    return self
end

function CollectableInTycoonS:giveOfflineMoney()
    if not self.RootModel:GetAttribute("wasOffline") then return end
    local timeLeftGame = self.player:GetAttribute("tExit") -- wait for playerTime
    if not timeLeftGame then return end
    local timeJoinedGame = os.time()
    local timePassed = math.min(timeJoinedGame - timeLeftGame, 400)
    -- local mutators = self.collectableUtils:getMutators(self.MutatorsF)
    local mutators = {}
    -- print("timePassed", timePassed)
    -- print("getFinalMoneySourceRate", self.collectableUtils:getFinalMoneySourceRate(self.id, mutators, age))
    local value = math.floor(timePassed * self.collectableUtils:getFinalMoneySourceRate(self.playerState, self.id, mutators))
    do
        local action = {
            name = "addMoneyToOfflinePool",
            posId = self.posId,
            value = value,
        }
        self.playerState:set(S.Stores, "Bases", action)
    end
end

function CollectableInTycoonS:handleMoneySource()
    local conn = self._maid:Add(BigBen.every(1, "Heartbeat", "time_", false):Connect(function()
        -- local mutators = self.collectableUtils:getMutators(self.MutatorsF)
        local mutators = {}
        local value = self.collectableUtils:getFinalMoneySourceRate(self.playerState, self.id, mutators, age)
        do
            local action = {
                name = "addMoneyToPool",
                posId = self.posId,
                value = value,
            }
            self.playerState:set(S.Stores, "Bases", action)
        end
    end))
    conn.awaitDisconnectPromise():andThen(function()
        if self.playerState.isDestroyed then return end
        do
            local action = {
                name = "resetMoneyPool",
                posId = self.posId,
            }
            self.playerState:set(S.Stores, "Bases", action)
        end
    end)
end

local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})
function CollectableInTycoonS:createSellProximityPrompt()
    self.sellProxPrompt = self._maid:Add2(GaiaShared.create("ProximityPrompt", {
        Parent = self.FrontBlockAttach,
        ClickablePrompt = true,
        Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
        GamepadKeyCode = Enum.KeyCode.ButtonX,
        KeyboardKeyCode = Enum.KeyCode.E,
        MaxActivationDistance = 5,
        ObjectText = ("%s"):format(self.collectableData.viewName),
        ActionText = ("Sell: $ %s"):format(NumberFormatter.numberToEng(self.sellPrice)),
        RequiresLineOfSight = false,
        Enabled = false,
        HoldDuration = 2,
        Name = "SellProximityPrompt",
        UIOffset = Vector2.new(0, 50),
    }))
end

function CollectableInTycoonS:createFeedProximityPrompt()
    self.feedProxPrompt = self._maid:Add2(GaiaShared.create("ProximityPrompt", {
        Parent = self.FrontBlockAttach,
        ClickablePrompt = true,
        Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
        GamepadKeyCode = Enum.KeyCode.ButtonX,
        KeyboardKeyCode = Enum.KeyCode.E,
        MaxActivationDistance = 5,
        ObjectText = ("%s"):format(self.collectableData.viewName),
        ActionText = ("Feed"):format(),
        RequiresLineOfSight = false,
        Enabled = false,
        HoldDuration = 1,
        Name = "FeedProximityPrompt",
        UIOffset = Vector2.new(0, 50),
    }))
end

function CollectableInTycoonS:tryMutation()
    warn("tryMutation")
end

function CollectableInTycoonS:handleFeedRequest()
    self._maid:Add2(self.feedProxPrompt.Triggered:Connect(function(player)
        if player ~= self.player then return end
        local char = player.Character
        if not (char and char.Parent) then return end
        local Tool = char:FindFirstChildOfClass("Tool")
        if not Tool then return end
        if not Tool:HasTag("Food") then return end
        local foodBackpackUid = Tool:GetAttribute("backpackUid")
        if not foodBackpackUid then return end
        local foodId = Tool:GetAttribute("foodId")
        if not foodId then return end
        local foodData = Data.Tools.Food.Food.idData[foodId]
        local foodRarity = foodData.rarity
        local collectableRarity = self.collectableData.rarity
        local foodRarityIdx = Data.Rarity.Rarity.rarity[foodRarity].tier
        local collectableRarityIdx = Data.Rarity.Rarity.rarity[collectableRarity].tier
        local allCollectableData = Data.Collectables.Collectables
        if foodRarityIdx < collectableRarityIdx then
            do
                local action = {
                    name = "playSfx",
                    sfx = "NoEat",
                }
                self.playerState:set(S.Session, "Ux", action)
            end
            NotificationStreamRE:FireClient(self.player, {
                Text = ("Cannot feed %s %s with %s food!"):format(collectableRarity, allCollectableData.viewName, foodRarity),
            })
            return
        end

        do
            local action = {
                uid = foodBackpackUid,
                name = "remove",
            }
            self.playerState:set(S.Stores, "Backpack", action)
        end

        local age = self.RootModel:GetAttribute("Age")
        local ageStep = allCollectableData.maxAges[foodRarity]
        local totalAge = self.collectableData.age.total
        local newAge = math.min(age + ageStep, totalAge)
        if newAge ~= age then
            do
                local action = {
                    name = "setAge",
                    posId = self.posId,
                    age = newAge,
                }
                self.playerState:set(S.Stores, "Collectables", action)
            end
            self.RootModel:SetAttribute("Age", newAge)
        end
        self:tryMutation()
        do
            local action = {
                name = "playSfx",
                sfx = "Eat",
            }
            self.playerState:set(S.Session, "Ux", action)
        end
    end))
end

function CollectableInTycoonS:handleSellRequest()
    self._maid:Add2(self.sellProxPrompt.Triggered:Connect(function(player)
        if player ~= self.player then return end
        do
            local action = {
                name = "remove",
                posId = self.posId,
            }
            self.playerState:set(S.Stores, "Collectables", action)
        end
        do
            local value = self.sellPrice
            local action = {
                name = "Increment",
                value = value,
                ux = true,
            }
            self.playerState:set(S.Stores, "Money_1", action)
        end
    end))
end

function CollectableInTycoonS:createStealProximityPrompt()
    self.stealProxPrompt = self._maid:Add2(GaiaShared.create("ProximityPrompt", {
        Parent = self.FrontBlockAttach,
        ClickablePrompt = true,
        Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
        GamepadKeyCode = Enum.KeyCode.ButtonX,
        KeyboardKeyCode = Enum.KeyCode.E,
        MaxActivationDistance = 5,
        ActionText = "Steal",
        RequiresLineOfSight = false,
        Enabled = false,
        HoldDuration = 2,
        Name = "StealProximityPrompt",
        UIOffset = Vector2.new(0, 50),
    }))
end

function CollectableInTycoonS:handleStealRequest()
    self._maid:Add2(self.stealProxPrompt.Triggered:Connect(function(agentPlayer)
        if agentPlayer == self.player then return end

        local collectableSessionState = self.playerState:get(S.Session, "Collectables")
        if collectableSessionState.stolen[self.posId] then return end

        local collectableStoreState = self.playerState:get(S.Stores, "Collectables")

        local agentPlayerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = agentPlayer})
        if not agentPlayerState then return end

        local agentCollectablesSessionState = agentPlayerState:get(S.Session, "Collectables")
        if agentCollectablesSessionState.stealing then
            NotificationStreamRE:FireClient(agentPlayerState.player, {
                Text = ("Already stealing!"),
            })
            return
        end

        local agentChar = agentPlayer.Character
        if not (agentChar and agentChar.Parent) then return end

        local agentCharState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharState", inst = agentChar})
        if not agentCharState then return end

        local agentCharBase = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharBase", inst = agentChar})
        if not agentCharBase then return end

        local hasSpace = self.collectableUtils:playerHasCollectableSpaceInTycoon(agentPlayerState)
        if not hasSpace then return end

        local collState = collectableStoreState.st[self.posId]

        agentCharBase:startSteal(self.playerState, agentCharState, self.id, self.posId, collState)
    end))
end

function CollectableInTycoonS:handleFeedInterface()
    self:createFeedProximityPrompt()
    self:handleFeedRequest()
end

function CollectableInTycoonS:handleSellInterface()
    self:createSellProximityPrompt()
    self:handleSellRequest()
end

function CollectableInTycoonS:handleStealInterface()
    self:createStealProximityPrompt()
    self:handleStealRequest()
end


function CollectableInTycoonS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.RootModel, {
        events = {},
        functions = {},
    }))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableInTycoonS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local Devices = ReplicatedStorage.Devices
            self.collectableUtils = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CollectableUtils", inst = Devices.CollectableUtils})
            if not self.collectableUtils then return end

            self.id = self.RootModel:GetAttribute("CollectableId")
            if not self.id then return end

            self.posId = self.RootModel:GetAttribute("TycoonPosId")
            if not self.posId then return end

            local playerId =  self.RootModel:GetAttribute("playerId")
            if not playerId then return end

            self.player = Players:GetPlayerByUserId(playerId)
            if not self.player then return end

            local bindersData = {
                {"PlayerState", self.player},
                {"PlayerTime", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            local baseState = self.playerState:get(S.Session, "Bases")
            self.baseId = baseState.base
            if not self.baseId then return end

            self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            if not self.TycoonArea then return end

            self.BasesF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="Bases"})
            if not self.BasesF then return end
            self.BasesF = self.BasesF:FindFirstChild("Bases")
            if not self.BasesF then return end

            self.Base = ComposedKey.getFirstDescendant(self.BasesF, {self.baseId, "Base"})
            if not self.Base then return end
            
            local CollectableF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.Base, refName=("Collectable_%s"):format(tostring(self.posId))})
            if not CollectableF then return end

            local CollectableRootModel = ComposedKey.getFirstDescendant(CollectableF, {"Model"})
			if not CollectableRootModel then return end

            self.FrontBlockAttach = SharedSherlock:find({"EzRef", "GetSync"}, {inst=CollectableRootModel, refName="FrontBlockAttach"})
            if not self.FrontBlockAttach then return end

            self.collectableData = Data.Collectables.Collectables.idData[self.id]
            self.sellPrice = self.collectableData.money.sellPrice

            -- self.MutatorsF = ComposedKey.getFirstDescendant(self.RootModel, {"Attributes", "Mutators"})
            -- if not self.MutatorsF then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableInTycoonS:Destroy()
    self._maid:Destroy()
end

return CollectableInTycoonS