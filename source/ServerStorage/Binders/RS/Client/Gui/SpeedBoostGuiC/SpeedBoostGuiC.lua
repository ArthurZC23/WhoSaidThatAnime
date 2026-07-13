local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local MathFunctionals = Mod:find({"Math", "Functionals"})

local localPlayer = Players.LocalPlayer

local function setAttributes()

end
setAttributes()

local SpeedBoostGuiC = {}
SpeedBoostGuiC.__index = SpeedBoostGuiC
SpeedBoostGuiC.className = "SpeedBoostGui"
SpeedBoostGuiC.TAG_NAME = SpeedBoostGuiC.className

function SpeedBoostGuiC.new(RootGui)
    local self = {
        RootGui = RootGui,
        _maid = Maid.new(),
    }
    setmetatable(self, SpeedBoostGuiC)

    if not self:getFields() then return end
    self:handleBoostOffer()

    return self
end

local S = Data.Strings.Strings
function SpeedBoostGuiC:startOffer()
    local maid = Maid.new()

    self.RootGui:SetAttribute("devProductName", "SpeedBoost_1")

    maid:Add(function()
        self.RootGui.Visible = false
        CollectionService:RemoveTag(self.RootGui, "DeveloperProductButton")
    end)
    CollectionService:AddTag(self.RootGui, "DeveloperProductButton")
    self.RootGui.Visible = true

    return maid
end

local Cronos = Mod:find({"Cronos", "Cronos"})
local Promise = Mod:find({"Promise", "Promise"})
local TimeFormatter = Mod:find({"Formatters", "TimeFormatter"})

function SpeedBoostGuiC:setTimer()
    local maid = Maid.new()
    local res = {
        maid = maid,
    }

    res.promise = Promise.try(function()
        local ButtonText = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootGui, refName="ButtonText"})
        local duration = 10
        local t1 = Cronos:getTime() + duration
        local timeLeft = t1 - Cronos:getTime()
        ButtonText.Text = ("Speed Boost! (%s)"):format(TimeFormatter.formatToHHMMSS(math.max(timeLeft, 0)))
        while timeLeft > 0 do
            Cronos.wait(1)
            timeLeft = math.max(t1 - Cronos:getTime(), 0)
            ButtonText.Text = ("Speed Boost! (%s)"):format(TimeFormatter.formatToHHMMSS(math.max(timeLeft, 0)))
        end
        ButtonText.Text = ("Speed Boost! (%s)"):format(TimeFormatter.formatToHHMMSS(math.max(timeLeft, 0)))
    end)

    return res
end

local BigBen = Mod:find({"Cronos", "BigBen"})
function SpeedBoostGuiC:handleBoostOffer()
    local initWait = Data.Engine.Engine.gameConfig.initSpeedOfferDelay or 0.5 * Data.Date.TimeUnits.minute
    Promise.delay(initWait)
    :andThen(function()
        self._maid:Add(BigBen.every(Data.Engine.Engine.gameConfig.speedOfferDelay or 60, "Heartbeat", "time_", true):Connect(function()
        local maid = self._maid:Add2(Maid.new(), "StartOffer")
        maid:Add2(Promise.resolve():andThen(function()
            local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = localPlayer})
            if not playerState then return end

            local resTimer = self:setTimer()
            local resHandlePurchase = self:handlePurchase()
            maid:Add2(self:startOffer())

            return Promise.race({
                resTimer.promise,
                resHandlePurchase.promise,
            })
        end)
        :andThen(function()
            self._maid:Remove("StartOffer")
        end))
        :catchAndPrint()
        end))
    end)


end

function SpeedBoostGuiC:handlePurchase()
    local res = {}
    res.promise = Promise.fromEvent(
        self.playerState:getEvent(S.Session, "Boosts", "setSpeedBoost"),
        function(state, action)
            return action.purchased == true
        end
    )
    return res
end

function SpeedBoostGuiC:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            local bindersData = {
                {"PlayerState", localPlayer},

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            self.CharSpawnedRE = ComposedKey.getEvent(localPlayer, "CharSpawned")
            if not self.CharSpawnedRE then return end

            return true
        end,
        keepTrying=function()
            return self.RootGui.Parent
        end,
    })
    return ok
end

function SpeedBoostGuiC:Destroy()
    self._maid:Destroy()
end

return SpeedBoostGuiC