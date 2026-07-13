local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Cronos = Mod:find({"Cronos", "Cronos"})
local Data = Mod:find({"Data", "Data"})
local TableUtils = Mod:find({"Table", "Utils"})
local Sampler = Mod:find({"Math", "Sampler"})
local S = Data.Strings.Strings
local Promise = Mod:find({"Promise", "Promise"})
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local function setAttributes()

    if RunService:IsStudio() then

    end
end
setAttributes()

local GameEventManagerS = {}
GameEventManagerS.__index = GameEventManagerS
GameEventManagerS.className = "GameEventManager"
GameEventManagerS.TAG_NAME = GameEventManagerS.className

function GameEventManagerS.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
        randoms = {},
        sampler = Sampler.new(),
    }
    setmetatable(self, GameEventManagerS)

    -- if not self:getFields() then return end
    -- self:createSignals()
    -- self:setSeeds()
    -- self:handleGlobalGameEvents()

    return self
end


function GameEventManagerS:createSignals()
    return self._maid:Add(GaiaShared.createBinderSignals(self, workspace, {
        events = {"SequenceOfEventsFinished"},
    }))
end

function GameEventManagerS:setSeeds()
    local duration = 8 * 60
    local t0 = Cronos:getTime()
    local delta = t0 - Data.Shop.Stocks.t00
    self.timeLoops = delta // duration
    local seedGameEvent = self.timeLoops * 0.123456789e10
    local seedIntermission = self.timeLoops * 0.987654321e10
    self.randoms.gameEvent = Random.new(seedGameEvent)
    self.randoms.intermission = Random.new(seedIntermission)
    for i = 1, 50 do
        self.randoms.gameEvent:NextInteger(1, 10)
        self.randoms.intermission:NextInteger(1, 10)
    end
end

function GameEventManagerS:getNextGameEventId()
    local gameEventGameState = gameState:get(S.Session, "GameEvents")
    local gEvId = gameEventGameState.lastGEvId
    local eventOrder = Data.GameEvents.GameEvents.eventOrder
    if gEvId then
        local idx = table.find(eventOrder, gEvId)
        if idx == #eventOrder then
            gEvId = eventOrder[1]
        else
            gEvId = eventOrder[idx + 1]
        end
    else
        gEvId = eventOrder[1]
    end
    return gEvId
end

function GameEventManagerS:waitWithNotification(intermissionT)
    local minutes = math.floor(intermissionT / 60)
    local _wait = Data.Engine.Engine.gameConfig.gameEventRealWait or 60
    for i = 1, minutes do
        -- print("Minutes: ", minutes + 1 - i)
        NotificationStreamRE:FireAllClients({
                Text = ("Admin - %s"):format(("Next Game Event starts in %s minutes"):format(minutes + 1 - i)),
                TextColor3 = Color3.fromRGB(255, 255, 0),
            },
            {
                Root = "TopCenter",
            }
        )
        task.wait(_wait)
    end
end

local BigBen = Mod:find({"Cronos", "BigBen"})
function GameEventManagerS:handleGlobalGameEvents()
    local intermissionT = Data.Engine.Engine.gameEvents.intermissionTime or 60 * 5
    task.spawn(function()
        while true do
            self:waitWithNotification(intermissionT)
            -- task.wait(intermissionT)
            local gEvId = self:getNextGameEventId()
            self:runGameEvent(gEvId)
        end
    end)
end

function GameEventManagerS:addGameEventTags(gEvId, gEvData)
    local maid = Maid.new()

    maid:Add2(function()
        for _, tag in ipairs(gEvData.tags.device) do
            self.RootModel:RemoveTag(tag)
        end
    end)

    for _, tag in ipairs(gEvData.tags.device) do
        self.RootModel:AddTag(tag)
    end

    return maid
end

function GameEventManagerS:addPlayerAndCharTags(gEvId, gEvData)
    local maid = Maid.new()

    maid:Add2(function()
        for i, plr in ipairs(Players:GetPlayers()) do
            for _, tag in ipairs(gEvData.tags.player) do
                plr:RemoveTag(tag)
            end
        end
    end)

    local function addTag(plr)
        for _, tag in ipairs(gEvData.tags.player) do
            plr:AddTag(tag)
        end

        maid:Add2(WaitFor.BObj(plr, "PlayerState")
        :andThen(function(playerState)
            maid:Add2(function()
                for _, tag in ipairs(gEvData.tags.char) do
                    local action = {
                        name = "removeTag",
                        tag = tag,
                    }
                    playerState:set(S.Session, "CharTags", action)
                end
            end)
            for _, tag in ipairs(gEvData.tags.char) do
                do
                    local action = {
                        name = "addTag",
                        tag = tag,
                    }
                    playerState:set(S.Session, "CharTags", action)
                end
            end
        end))
    end

    maid:Add2(Players.PlayerAdded:Connect(addTag))
    for _, plr in ipairs(Players:GetPlayers()) do
        addTag(plr)
    end

    return maid
end

function GameEventManagerS:addGameEventAttributes(gEvId, gEvData)
    local maid = Maid.new()

    maid:Add(function()
        self.RootModel:SetAttribute("gameEventId", nil)
        for _, attrData in ipairs(gEvData.attributes) do
            self.RootModel:SetAttribute(attrData.k, nil)
        end
    end)

    self.RootModel:SetAttribute("gameEventId", gEvId)
    for _, attrData in ipairs(gEvData.attributes) do
        self.RootModel:SetAttribute(attrData.k, attrData.v)
    end

    return maid
end

function GameEventManagerS:setGameEventGameState(gEvId)
    local maid = Maid.new()

    maid:Add2(function()
        do
            local action = {
                name="resetGameEvent",
                finishTimestamp=Cronos:getTime(),
            }
            gameState:set(S.Session, "GameEvents", action)
        end
    end)

    do
        local action = {
            name="setGameEvent",
            gEvId=gEvId,
        }
        gameState:set(S.Session, "GameEvents", action)
    end

    return maid
end

function GameEventManagerS:runGameEvent(gEvId)
    local maid = self._maid:Add2(Maid.new(), "GameEvent")

    workspace:SetAttribute("gameEventInviteT1", Cronos:getTime() + Data.GameEvents.GameEvents.eventInviteDuration)
    local gEvData = Data.GameEvents.GameEvents.idData[gEvId]
    maid:Add2(self:addGameEventTags(gEvId, gEvData))
    maid:Add2(self:addPlayerAndCharTags(gEvId, gEvData))
    maid:Add2(self:addGameEventAttributes(gEvId, gEvData))
    maid:Add2(self:setGameEventGameState(gEvId, gEvData))
    self:waitEventEnding(gEvId, gEvData)
    self._maid:Remove("GameEvent")
end

function GameEventManagerS:waitEventEnding(gEvId, gEvData)
    local durationType = gEvData.durationType
    local timeout = gEvData.timeout or 4 * 60
    if durationType == "SequenceOfEvents"  then
        if Data.Engine.Engine.gameEvents.gameEventDuartion then
            Promise.delay(Data.Engine.Engine.gameEvents.gameEventDuartion)
            :andThen(function()
                self.SequenceOfEventsFinishedSE:Fire()
            end)
        end
        local ok, err = Promise.fromEvent(self.SequenceOfEventsFinishedSE)
        :timeout(timeout)
        :await()
        if not ok then warn(tostring(err)) end
    elseif durationType == "Timer" then
        local eventDuration = Data.Engine.Engine.gameEvents.gameEventDuartion or gEvData.eventData.duration
        task.wait(eventDuration)
    else
        error("Invalid durationType: ", durationType)
    end
end


function GameEventManagerS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
    })
    return ok
end

function GameEventManagerS:Destroy()
    self._maid:Destroy()
end

return GameEventManagerS