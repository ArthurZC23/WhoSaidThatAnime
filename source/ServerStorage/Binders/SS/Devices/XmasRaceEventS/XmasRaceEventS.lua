local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local Promise = Mod:find({"Promise", "Promise"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local Cronos = Mod:find({"Cronos", "Cronos"})
local GaiaServer = Mod:find({"Gaia", "Server"})

local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local function setAttributes()

    if RunService:IsStudio() then

    end
end
setAttributes()

local XmasRaceEventS = {}
XmasRaceEventS.__index = XmasRaceEventS
XmasRaceEventS.className = "XmasRaceEvent"
XmasRaceEventS.TAG_NAME = XmasRaceEventS.className

function XmasRaceEventS.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
        scores = {},
    }
    setmetatable(self, XmasRaceEventS)

    if not self:getFields() then return end
    self:createRemotes()
    self:setConfig()
    self:handleRaceScore()
    self:handleAcceptRaceInvite()
    self._maid:Add2(Promise.try(function()
        self:handleEvent()
    end))
    self:startInvite()
    self:handleFinish()

    return self
end


function XmasRaceEventS:handleFinish()
    local p1 = Promise.delay(Data.Engine.Engine.gameEvents.gameEventDuartion or self.gEvData.eventData.duration)
    local p2 = Promise.fromEvent(CollectionService:GetInstanceRemovedSignal("CharRace"), function()
        return #CollectionService:GetTagged("CharRace") == 0
    end)
    self._maid:Add2(Promise.race({p1, p2})
    :andThen(function()
        self.GameEventManager.SequenceOfEventsFinishedSE:Fire()
    end))
end

function XmasRaceEventS:startInvite()
    local maid = self._maid:Add2(Maid.new(), "Invite")
    maid:Add2(function()
        for _, plr in ipairs(Players:GetPlayers()) do
            plr:RemoveTag("PlayerRaceInviteGui")
        end
    end)
    local function update(plr)
        plr:AddTag("PlayerRaceInviteGui")
    end
    maid:Add2(Players.PlayerAdded:Connect(update))
    for _, plr in ipairs(Players:GetPlayers()) do
        update(plr)
    end
end

function XmasRaceEventS:handleRaceScore()
    self._maid:Add2(self.SetRaceScoreRE.OnServerEvent:Connect(function(player)
        self.scores[player] = self.scores[player] or {}
        self.scores[player].client = {
            t1 = self.t1,
        }
    end))
end

function XmasRaceEventS:handleAcceptRaceInvite()
    self._maid:Add2(self.AcceptRaceInviteRE.OnServerEvent:Connect(function(player)
        local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = player})
        if not playerState then return end
        local char = player.Character
        if not (char and char.Parent) then return end
        char:AddTag("CharRace")
    end))
end

function XmasRaceEventS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, ReplicatedStorage, {
        events = {"SetRaceScore", "AcceptRaceInvite"},
        functions = {},
    }))
end

function XmasRaceEventS:setConfig()
    self._maid:Add2(function()
        workspace:SetAttribute("raceWorldName", nil)
    end)
    workspace:SetAttribute("raceWorldName", self.gEvData.name)
end

function XmasRaceEventS:handleEvent()
    self:waitToOpenWall()
    :andThen(function()
        if #CollectionService:GetTagged("CharRace") == 0 then
            self.GameEventManager.SequenceOfEventsFinishedSE:Fire()
            return
        end

        self._maid:Remove("Invite")
        self:handleFinishLine()
        self:spawnChaser()
    end)
end

function XmasRaceEventS:score(player, char)
    self.scores[player] = self.scores[player] or {}
    self.scores[player].server = {
        t1 = self.t1,
    }
    -- self.scores[#self.scores+1] = {
    --     player = player,
    --     t1 = self.t1,
    -- }
end

local Giver = Mod:find({"Hamilton", "Giver", "Giver"})
function XmasRaceEventS:giveRewards(player)
    local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = player})
    if not playerState then return end

    local baseValueMoney_1 = playerState:get(S.Stores, "Upgrades").ups.MapRewardMoney_1
    local money_1 = Giver.give(playerState, S.Money_1, baseValueMoney_1, S.MapReward, {
        ux = true
    }).value

    local baseValueMoney_2 = 2
    local money_2 = Giver.give(playerState, S.Money_2, baseValueMoney_2, S.MapReward, {
        ux = false
    }).value

    NotificationStreamRE:FireClient(player,
        {
            Text = ("You earned %s %s"):format(money_1, Data.Money.Money[S.Money_1].prettyName),
            TextColor3 = Color3.fromRGB(0, 200, 0),
        },
        {
            Root = "Center",
            lifetime = 6,
        }
    )
end

local InstanceDebounce = Mod:find({"Debounce", "InstanceDebounce"})
function XmasRaceEventS:handleFinishLine()
    self._maid:Add2(self.ToucherFinishLine.Touched:Connect(InstanceDebounce.playerHrpCooldownPerPlayer(
        function(player, char)
            self:giveRewards(player)
            self:score(player, char)
            char:RemoveTag("CharRace")
        end,
        0.5
    )))
end

function XmasRaceEventS:waitToOpenWall()
    local duration = Data.GameEvents.GameEvents.eventInviteDuration
    return self._maid:Add2(Promise.delay(duration)
    :andThen(function()
        for _, char in ipairs(CollectionService:GetTagged("CharRace")) do
            char:SetAttribute("raceCountdown", true)
        end
        return Promise.delay(4)
    end)
    :andThen(function()
        self.t0 = Cronos:getTime()
        self.t1 = self.t0
        self._maid:Add(BigBen.every(1, "Heartbeat", "frame", true):Connect(function(_, timeStep)
            self.t1 += timeStep
        end))
    end))
end

function XmasRaceEventS:spawnChaser()
    warn("spawnChaser")
end

function XmasRaceEventS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()

            local Devices = ReplicatedStorage.Devices
            self.GameEventManager = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "GameEventManager", inst = Devices.GameEventManager})
            if not self.GameEventManager then return end
            local gEvId = gameState:get(S.Session, "GameEvents").gEvId
            if not gEvId then return end
            self.gEvData = Data.GameEvents.GameEvents.idData[gEvId]

            local raceWorldName = self.gEvData.name
            local RaceWorld = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName=("RaceWorld%s"):format(raceWorldName)})
            if not RaceWorld then return end
            self.FinishLine = SharedSherlock:find({"EzRef", "GetSync"}, {inst=RaceWorld, refName="FinishLine"})
            if not self.FinishLine then return end
            self.ToucherFinishLine = ComposedKey.getFirstDescendant(self.FinishLine, {"Skeleton", "Toucher"})
            if not self.ToucherFinishLine then return end

            self.StartLine = SharedSherlock:find({"EzRef", "GetSync"}, {inst=RaceWorld, refName="StartLine"})
            if not self.StartLine then return end
            self.BlockStartLine = ComposedKey.getFirstDescendant(self.StartLine, {"Skeleton", "Block"})
            if not self.BlockStartLine then return end
            self.RaceLineBeamStartLine = ComposedKey.getFirstDescendant(self.StartLine, {"Skeleton", "RaceLine", "Beam"})
            if not self.RaceLineBeamStartLine then return end

            local World1 = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName=("World1"):format()})
            if not World1 then return end
            self.Podium = SharedSherlock:find({"EzRef", "GetSync"}, {inst=World1, refName="Podium"})
            if not self.Podium then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
    })
    return ok
end

function XmasRaceEventS:handleScores()
    self.realScores = {}
    for player, scoreNetSide in pairs(self.scores) do
        if not scoreNetSide.server then continue end
        if not scoreNetSide.client then
            table.insert(self.realScores, {
                player = player,
                t1 = scoreNetSide.server.t1,
            })
            continue
        end
        local clientT1 = scoreNetSide.client.t1
        local serverT1 = scoreNetSide.server.t1
        local t1
        if math.abs(serverT1 - clientT1) < 1 then
            t1 = clientT1
        else
            t1 = serverT1
        end
        table.insert(self.realScores, {
            player = player,
            t1 = t1,
        })
    end
    table.sort(self.realScores, function(dataA, dataB)
        return dataA.t1 < dataB.t1
    end)

    -- 3 first go to podium
    -- Gain rank and chat tag
    -- show rank to the side to players in game
end

function XmasRaceEventS:setPodium()
    local data = {
        [1] = {
            scale = 10,
        },
        [2] = {
            scale = 8,
        },
        [3] = {
            scale = 6,
        },
    }
    for i = 1, 3 do
        local scoreData = self.realScores[i]
        if not scoreData then continue end
        local Place = self.Podium.Model[("Place_%s"):format(i)]
        local Morph = Place.Morph
        if not i then continue end
        local player = scoreData.player
        task.spawn(function()
            local char = player.Character
            if not (char and char.Parent) then return end
            local humanoid = char:FindFirstChild("Humanoid")
            local humanoidDescription
            if humanoid then
                humanoidDescription = humanoid:GetAppliedDescription()
            else
                humanoidDescription = Players:GetHumanoidDescriptionFromUserIdAsync(player.UserId)
            end
            local morphHumanoid = Morph.Humanoid
            humanoidDescription.HeightScale = data[i].scale
            humanoidDescription.DepthScale = data[i].scale
            humanoidDescription.WidthScale = data[i].scale
            humanoidDescription.HeadScale = data[i].scale
            morphHumanoid:ApplyDescription(humanoidDescription)
        end)
    end
end

function XmasRaceEventS:giveWinnerRewards()
    warn("giveWinnerRewards")
end

function XmasRaceEventS:showLeaderboard()
    warn("showLeaderboard")
end

function XmasRaceEventS:Destroy()
    for _, char in ipairs(CollectionService:GetTagged("CharRace")) do
        char:RemoveTag("CharRace")
    end
    self:handleScores()
    self:setPodium()
    self:giveWinnerRewards()
    self:showLeaderboard()
    self._maid:Destroy()
end

return XmasRaceEventS