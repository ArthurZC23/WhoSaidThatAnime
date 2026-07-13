local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local TableUtils = Mod:find({"Table", "Utils"})
local Promise = Mod:find({"Promise", "Promise"})

local PlayerCharacterSpawner = {}
PlayerCharacterSpawner.__index = PlayerCharacterSpawner
PlayerCharacterSpawner.className = "PlayerCharacterSpawner"
PlayerCharacterSpawner.TAG_NAME = PlayerCharacterSpawner.className

PlayerCharacterSpawner.spawnAreaId = 1

local Sampler = Mod:find({"Math", "Sampler"})
PlayerCharacterSpawner.spawnSampler = Sampler.new()

function PlayerCharacterSpawner.new(player)
    local self = {
        player = player,
        _maid = Maid.new(),
        firstSpawn = true,
    }
    setmetatable(self, PlayerCharacterSpawner)

    if not self:getFields(player) then return end

    self:createRemotes()
    self:createSignals()
    -- self:handleSpawnUpdate() -- Need to be local, but spawns doesn't follow local configs
    self:handleCharSpawn(player)

    return self
end

-- function PlayerCharacterSpawner:handleSpawnUpdate()
--     for i, Spawn in ipairs(CollectionService:GetTagged("SpawnLocation")) do
--         Spawn.Enabled = false
--     end

--     local function update(state, action)
--         do
--             local worldId = state.current
--             local World = SharedSherlock:find({"EzRef", "Get"}, {inst=workspace, refName=("World%s"):format(worldId)})
--             local Spawns = SharedSherlock:find({"EzRef", "Get"}, {inst=World, refName=("Spawns"):format(worldId)})
--             for _, Spawn in ipairs(Spawns.Model:GetChildren()) do
--                 Spawn.Enabled = true
--             end
--         end
--         if action.previous then
--             local worldId = action.previous
--             local World = SharedSherlock:find({"EzRef", "Get"}, {inst=workspace, refName=("World%s"):format(worldId)})
--             local Spawns = SharedSherlock:find({"EzRef", "Get"}, {inst=World, refName=("Spawns"):format(worldId)})
--             for _, Spawn in ipairs(Spawns.Model:GetChildren()) do
--                 Spawn.Enabled = false
--             end
--         end
--     end
--     self._maid:Add(self.playerState:getEvent(S.Session, "Worlds", "setCurrentWorld"):Connect(update))
--     local state = self.playerState:get(S.Session, "Worlds")
--     update(state, {})

-- end

function PlayerCharacterSpawner:spawn(playerState)
    local player = playerState.player
    local team = player:GetAttribute("team")
    -- print("Team: ", team)
    local char
    if team == S.HumanTeam then
        local appSessionState = self.playerState:get(S.Session, "App")
        local morphId = appSessionState.morph.id
        local userId = appSessionState.morph.userId
        local rigType
        if morphId == "0" then
            player:LoadCharacter()
            rigType = "R15"
        else
            local morphData = Data.Appearance.Morphs.Morphs.idData[morphId]
            local rig = morphData.model:Clone()
            rig.Name = self.player.Name
            self.player.Character = rig
            -- rig.Humanoid.HipHeight = petData.hipHeight
            -- rig:SetAttribute("HipHeight", petData.hipHeight)
            rig:SetAttribute("MorphId", morphId)
            rigType = morphData.rigType
            rig.Parent = workspace.PlayersCharacters
        end
        char = player.Character
        if userId then
            local humanoidDescription = Players:GetHumanoidDescriptionFromUserIdAsync(userId)
            local humanoid = char:WaitForChild("Humanoid")
            humanoid:ApplyDescription(humanoidDescription)
        end
        char:SetAttribute("rigType", rigType)
    elseif team == S.EngineTeam then
        player:LoadCharacter()
        char = player.Character
        char:SetAttribute("rigType", "R15")
    else
        local appSessionState = self.playerState:get(S.Session, "App")
        local morphId = appSessionState.morph.id
        local userId = appSessionState.morph.userId
        local rigType
        if morphId == "0" then
            player:LoadCharacter()
            rigType = "R15"
        else
            local morphData = Data.Appearance.Morphs.Morphs.idData[morphId]
            local rig = morphData.model:Clone()
            rig.Name = self.player.Name
            self.player.Character = rig
            -- rig.Humanoid.HipHeight = petData.hipHeight
            -- rig:SetAttribute("HipHeight", petData.hipHeight)
            rig:SetAttribute("MorphId", morphId)
            rigType = morphData.rigType
            rig.Parent = workspace.PlayersCharacters
        end
        char = player.Character
        if userId then
            local humanoidDescription = Players:GetHumanoidDescriptionFromUserIdAsync(userId)
            local humanoid = char:WaitForChild("Humanoid")
            humanoid:ApplyDescription(humanoidDescription)
        end
        char:SetAttribute("rigType", rigType)
        char = player.Character
    end
    return char
end

function PlayerCharacterSpawner:handleCharSpawn(player)
    local function spawnChar()
        if not player.Parent then return end
        if self.playerState.isDestroyed then return end

        local ok, char = pcall(function()
            return self:spawn(self.playerState)
        end)
        if ok then
            self:setPivot(char)
            self.CharSpawnedSE:Fire(char)
            self.CharSpawnedRE:FireClient(player)
        else
            local err = char
            warn(tostring(err))
        end
    end
    self.playerHades.CharRespawnSE:Connect(spawnChar)
    spawnChar()
end

function PlayerCharacterSpawner:createRemotes()
    local eventsNames = {"CharSpawned"}
    GaiaServer.createRemotes(self.player, {
        events = eventsNames,
    })
    for _, eventName in ipairs(eventsNames) do
        self[("%sRE"):format(eventName)] = self.player.Remotes.Events[eventName]
    end
end

function PlayerCharacterSpawner:setPivot(char)
    if Data.Engine.Engine.testSpawnAllTime and RunService:IsStudio() then
        local firstSpawnCf = workspace:GetAttribute("firstSpawnCf")
        char:PivotTo(CFrame.new(firstSpawnCf.Position))
        return
    end
    if Data.Engine.Engine.testSpawnOneTime and RunService:IsStudio() then
        local firstSpawnCf = workspace:GetAttribute("firstSpawnCf")
        if firstSpawnCf then
            workspace:SetAttribute("firstSpawnCf", nil)
            char:PivotTo(CFrame.new(firstSpawnCf.Position))
            return
        end
    end
    local cf = self.player:GetAttribute("morphCf0")
    self.player:SetAttribute("morphCf0", nil)
    if cf then
        char:PivotTo(cf)
        return
    end
end

function PlayerCharacterSpawner:createSignals()
    local eventsNames = {"CharSpawned"}
    return self._maid:Add(GaiaShared.createBinderSignals(self, self.player, {
        events = eventsNames,
    }))
end

function PlayerCharacterSpawner:getFields(player)
    local ok = WaitFor.GetAsync({
        getter=function()
            local BinderUtils = Mod:find({"Binder", "Utils"})
            local bindersData = {
                {"PlayerState", player},
                {"PlayerHades", player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end
            return true
        end,
        keepTrying=function()
            return player
        end,
        cooldown=1
    })
    return ok
end

function PlayerCharacterSpawner:Destroy()
    self._maid:Destroy()
end

return PlayerCharacterSpawner