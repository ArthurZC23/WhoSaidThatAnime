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

local function setAttributes()

    if RunService:IsStudio() then

    end
end
setAttributes()

local GameTrailerEngineS = {}
GameTrailerEngineS.__index = GameTrailerEngineS
GameTrailerEngineS.className = "GameTrailerEngine"
GameTrailerEngineS.TAG_NAME = GameTrailerEngineS.className

function GameTrailerEngineS.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
        numChars = 1,
    }
    setmetatable(self, GameTrailerEngineS)

    if true then return end
    if not RunService:IsStudio() then return end

    print("[GameTrailerEngineS.new] 1")
    if not self:getFields() then return end
    print("[GameTrailerEngineS.new] 2")
    self:handleTrailer()
    print("[GameTrailerEngineS.new] 3")

    return self
end

function GameTrailerEngineS:spawnAndAnimate()
    for _, char in ipairs(workspace.PlayersCharacters:GetChildren()) do
        char:PivotTo(self.SRefSpawns[char.Name]:GetPivot())
        local animator = self.chars[char.Name].charParts.animator
        local Animation = ReplicatedStorage.Assets.Animations.Emotes.POCOYO_DANCE_1
        local track = animator:LoadAnimation(Animation)
        track:Play()
        self.chars[char.Name].track = track
    end
end

function GameTrailerEngineS:spawnMonster()
    self.MonsterSpawn:spawnMonster("1", {msg = ""})
end

function GameTrailerEngineS:handleTrailer()
    self:spawnAndAnimate()
    task.wait(12)
    self:spawnMonster()
    self:sideCharsRun()
end

function GameTrailerEngineS:sideCharsRun()
    for i = 1, self.numChars do
        local charName = ("Player%s"):format(i)
        local track = self.chars[charName].track
        track:Stop()
        local humanoid = self.chars[charName].humanoid
        humanoid.WalkSpeed = 64
        humanoid:Move(Vector3.new(0, 0, -1), false) -- 'false' means don't stop after one move
    end
end



local Devices = ReplicatedStorage.Devices
function GameTrailerEngineS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            self.MonsterSpawnInst = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace.Map.Worlds["1"], refName="MonsterSpawn"})
            if not self.MonsterSpawnInst then return end
            self.MonsterSpawn = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "MonsterSpawn", inst = self.MonsterSpawnInst})
            if not self.MonsterSpawn then return end

            self.SRefSpawns = {}
            for i = 1, self.numChars do
                self.SRefSpawns[("Player%s"):format(i)] = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace.Studio.GameTrailer, refName=("Spawn_%s"):format(i)})
            end
            if TableUtils.len(self.SRefSpawns) ~= self.numChars then return end

            self.chars = {}
            for _, char in ipairs(workspace.PlayersCharacters:GetChildren()) do
                local charParts = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharParts", inst = char})
                if not charParts then return end
                self.chars[char.Name] = {charParts = charParts}
            end
            if TableUtils.len(self.chars) ~= self.numChars then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
    })
    return ok
end

function GameTrailerEngineS:Destroy()
    self._maid:Destroy()
end

return GameTrailerEngineS