local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local LocalDebounce = Mod:find({"Debounce", "Local"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local GaiaShared = Mod:find({"Gaia", "Shared"})

local FreeMorphTimerC = {}
FreeMorphTimerC.__index = FreeMorphTimerC
FreeMorphTimerC.className = "FreeMorphTimer"
FreeMorphTimerC.TAG_NAME = FreeMorphTimerC.className

function FreeMorphTimerC.new(TextLabel)
    local self = {
        _maid = Maid.new(),
        TextLabel = TextLabel,
    }
    setmetatable(self, FreeMorphTimerC)
    if not self:getFields() then return end
    self:setTimer()

    return self
end

local BigBen = Mod:find({"Cronos", "BigBen"})
local TimeFormatter = Mod:find({"Formatters", "TimeFormatter"})
function FreeMorphTimerC:setTimer()
    local timePlayed = self.playerState:get(S.Stores, "Scores")["TimePlayed"]["allTime"]
    local duration = 10 * 60
    if RunService:IsStudio() then
        duration = 7
    end
    local timeLeft = math.max(duration - timePlayed, 0)
    self._maid:Add(BigBen.every(1, "Heartbeat", "time_", false):Connect(function(_, timeStep)
        timeLeft = math.max(timeLeft - timeStep, 0)
        self.TextLabel.Text = ("Free Morphs in: %s"):format(TimeFormatter.formatSecondsToMMSS(timeLeft))
        if timeLeft <= 0 then
            self.TextLabel:RemoveTag(FreeMorphTimerC.TAG_NAME)
        end
    end))
end

local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local localPlayer = Players.LocalPlayer

function FreeMorphTimerC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.TextLabel.Parent
        end,
        cooldown=1
    })
end

function FreeMorphTimerC:Destroy()
    self.TextLabel.Text = "Free Morphs"
    localPlayer:SetAttribute("FreeMorphs", true)
    self._maid:Destroy()
end

return FreeMorphTimerC