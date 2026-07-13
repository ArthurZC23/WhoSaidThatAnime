local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local CharUtils = Mod:find({"CharUtils", "CharUtils"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Promise = Mod:find({"Promise", "Promise"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local TableUtils = Mod:find({"Table", "Utils"})

local localPlayer = Players.LocalPlayer

local function setAttributes()

end
setAttributes()

local CharRaceC = {}
CharRaceC.__index = CharRaceC
CharRaceC.className = "CharRace"
CharRaceC.TAG_NAME = CharRaceC.className

function CharRaceC.new(char)
    local isLocalChar, player = CharUtils.isLocalChar(char)
    if not isLocalChar then return end

    local self = {
        player = player,
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharRaceC)

    if not self:getFields() then return end
    self:handleRaceCountdown()
    self:handleFinishLine()

    return self
end

local LocalDebounce = Mod:find({"Debounce", "Local"})
function CharRaceC:handleFinishLine()
    -- if RunService:IsStudio() then
    --     task.wait(1)
    --     self.char:PivotTo(self.ToucherFinishLine.CFrame + 90 * self.ToucherFinishLine.CFrame.LookVector)
    -- end
    self._maid:Add2(self.ToucherFinishLine.Touched:Connect(LocalDebounce.playerHrpCooldown(
        function(player, char)
            local timePassed = self.viewRaceTimer:close()
            local SetRaceScoreRE = ComposedKey.getEvent(ReplicatedStorage, "SetRaceScore")
            if not SetRaceScoreRE then return end
            SetRaceScoreRE:FireServer(timePassed)
        end,
        0.5
    )))
end

function CharRaceC:handleRaceCountdown()
    self._maid:Add2(function()
        self.BlockStartLine.CanCollide = true
        self.RaceLineBeamStartLine.Enabled = true
    end)
    local function update()
        if self._maid.isDestroyed then return end
        local raceCountdown = self.char:GetAttribute("raceCountdown")
        if not raceCountdown then return end
        self.view:open()
        :andThen(function()
            self.BlockStartLine.CanCollide = false
            self.RaceLineBeamStartLine.Enabled = false
            self.viewRaceTimer:open()
        end)
    end
    self._maid:Add(self.char:GetAttributeChangedSignal("raceCountdown"):Connect(update))
    update()
end

local binderPlayerGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerGameState"})
local playerGameState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binderPlayerGameState, inst=localPlayer})
function CharRaceC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
                {"CharState", self.char},
                {"CharParts", self.char},
                {"PlayerGuis", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            self.controller = self.playerGuis.controllers["RaceCountdownController"]
            if not self.controller then return end
            self.view = self.controller.view
            if not self.view then return end

            self.controllerRaceTimer = self.playerGuis.controllers["RaceTimerController"]
            if not self.controllerRaceTimer then return end
            self.viewRaceTimer = self.controllerRaceTimer.view
            if not self.viewRaceTimer then return end

            local gEvId = playerGameState:get(S.Session, "GameEvents").gEvId
            if not gEvId then return end
            self.gEvData = Data.GameEvents.GameEvents.idData[gEvId]
            local World = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName=("RaceWorld%s"):format(self.gEvData.name)})
            if not World then return end

            self.StartLine = SharedSherlock:find({"EzRef", "GetSync"}, {inst=World, refName="StartLine"})
            if not self.StartLine then return end
            self.BlockStartLine = ComposedKey.getFirstDescendant(self.StartLine, {"Skeleton", "Block"})
            if not self.BlockStartLine then return end
            self.RaceLineBeamStartLine = ComposedKey.getFirstDescendant(self.StartLine, {"Skeleton", "RaceLine", "Beam"})
            if not self.RaceLineBeamStartLine then return end

            self.FinishLine = SharedSherlock:find({"EzRef", "GetSync"}, {inst=World, refName="FinishLine"})
            if not self.FinishLine then return end
            self.ToucherFinishLine = ComposedKey.getFirstDescendant(self.FinishLine, {"Skeleton", "Toucher"})
            if not self.ToucherFinishLine then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=1
    })
    return ok
end

function CharRaceC:Destroy()
    self.viewRaceTimer:close()
    self._maid:Destroy()
end

return CharRaceC