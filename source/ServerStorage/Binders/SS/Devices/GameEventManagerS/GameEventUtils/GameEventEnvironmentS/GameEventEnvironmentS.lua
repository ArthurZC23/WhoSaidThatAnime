local Lighting = game:GetService("Lighting")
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

local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local function setAttributes()

    if RunService:IsStudio() then

    end
end
setAttributes()

local GameEventEnvironmentS = {}
GameEventEnvironmentS.__index = GameEventEnvironmentS
GameEventEnvironmentS.className = "GameEventEnvironment"
GameEventEnvironmentS.TAG_NAME = GameEventEnvironmentS.className

function GameEventEnvironmentS.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, GameEventEnvironmentS)

    if not self:getFields() then return end
    self:setLighting()
    self:setVfx()

    return self
end

local ServerStorage = game:GetService("ServerStorage")
function GameEventEnvironmentS:setVfx()
    local Vfx = self._maid:Add2(ServerStorage.Assets.GameEvents[self.gameEventData.name].Vfx:Clone())
    local SRefGameEvent = workspace.Map.TycoonArea.Skeleton.SRefGameEvent
    Vfx:PivotTo(SRefGameEvent:GetPivot())
    Vfx.Parent = workspace.Tmp
end

function GameEventEnvironmentS:setLighting()
    self._maid:Add2(function()
        local LightingData = Data.Lighting.Lighting.nameData["default"]
        TableUtils.setInstance(Lighting, LightingData.props.Lighting)
        for _, inst in ipairs(Lighting:GetChildren()) do
            if not LightingData.props[inst.Name] then continue end
            TableUtils.setInstance(inst, LightingData.props[inst.Name])
        end

        local skyName = LightingData.props.Sky
        if skyName then
            local OldSky = Lighting:FindFirstChildOfClass("Sky")
            if OldSky then OldSky:Destroy() end
            local Sky = ServerStorage.Assets.Lighting.Skys[skyName]:Clone()
            Sky.Parent = Lighting
        end
    end)

    local LightingData = Data.Lighting.Lighting.idData[self.gameEventData.environement.lightingId]
    TableUtils.setInstance(Lighting, LightingData.props.Lighting)
    for _, inst in ipairs(Lighting:GetChildren()) do
        if not LightingData.props[inst.Name] then continue end
        TableUtils.setInstance(inst, LightingData.props[inst.Name])
    end

    local skyName = LightingData.props.Sky
    if skyName then
        local OldSky = Lighting:FindFirstChildOfClass("Sky")
        if OldSky then OldSky:Destroy() end
        local Sky = ServerStorage.Assets.Lighting.Skys[skyName]:Clone()
        Sky.Parent = Lighting
    end
end

function GameEventEnvironmentS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            self.gameEventId = self.RootModel:GetAttribute("gameEventId")
            if not self.gameEventId then return end

            self.gameEventData = Data.GameEvents.GameEvents.idData[self.gameEventId]
            if not self.gameEventData then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent and self.RootModel:HasTag(GameEventEnvironmentS.TAG_NAME)
        end,
    })
    return ok
end

function GameEventEnvironmentS:Destroy()
    self._maid:Destroy()
end

return GameEventEnvironmentS