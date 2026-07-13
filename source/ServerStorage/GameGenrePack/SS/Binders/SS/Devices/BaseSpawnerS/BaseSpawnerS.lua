local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Cronos = Mod:find({"Cronos", "Cronos"})
local JobScheduler = Mod:find({"DataStructures", "JobScheduler"})
local Queue = Mod:find({"DataStructures", "Queue"})
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
local Bach = Mod:find({"Bach", "Bach"})
local Promise = Mod:find({"Promise", "Promise"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local function setAttributes()

    if RunService:IsStudio() then

    end
end
setAttributes()

local BaseSpawnerS = {}
BaseSpawnerS.__index = BaseSpawnerS
BaseSpawnerS.className = "BaseSpawner"
BaseSpawnerS.TAG_NAME = BaseSpawnerS.className

function BaseSpawnerS.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
        baseIds = {},
    }
    setmetatable(self, BaseSpawnerS)

    if not self:getFields() then return end
    self:handleBaseSpawns()
    for baseId in pairs(gameState:get(S.Session, "Bases").empty) do
        self:spawnNewBase(baseId)
    end

    return self
end

function BaseSpawnerS:spawnNewBase(baseId)
    local maid = self._maid:Add2(Maid.new(), ("Base_%s"):format(baseId))

    local BaseF = self.BasesF[baseId]

    maid:Add2(function()
        local PreviousBase = ComposedKey.getFirstDescendant(BaseF, {"Base"})
        if PreviousBase then PreviousBase:Destroy() end
    end)

    local MapSRef = BaseF.Skeleton.MapSRef
    local Base = maid:Add2(ReplicatedStorage.Assets.Models.Bases.Base:Clone())
    local children = {"Floor_2", "Floor_3"}
    for i, child in ipairs(children) do
        for _, desc in ipairs(Base.Model[child]:GetDescendants()) do
            if not desc:IsA("BasePart") then continue end
            desc.Transparency = 1
            desc.CanCollide = false
        end
    end
    Base:PivotTo(MapSRef:GetPivot())
    Base.Name = "Base"
    Base.Parent = BaseF

    return maid
end

function BaseSpawnerS:handleBaseSpawns()
    local function update(state, action)
        if self._maid.isDestroyed then return end
        local baseId = action.id
        if state.empty[baseId] then
            self:spawnNewBase(baseId)
        end
    end
    self._maid:Add2(gameState:getEvent(S.Session, "Bases", "removePlayerBase"):Connect(update))
end

function BaseSpawnerS:getEmptyBaseId()
    local baseGameState = gameState:get(S.Session, "Bases")
    for i = 1, Data.Game.Game.maxPlayers do
        local baseId = tostring(i)
        local emptyBase = baseGameState.empty[baseId]
        if emptyBase then return baseId end
    end
    return
end

function BaseSpawnerS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()

            self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            if not self.TycoonArea then return end

            self.BasesF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="Bases"})
            if not self.BasesF then return end
            self.BasesF = self.BasesF:FindFirstChild("Bases")
            if not self.BasesF then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
    })
    return ok
end

function BaseSpawnerS:Destroy()
    self._maid:Destroy()
end

return BaseSpawnerS