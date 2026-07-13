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

local ReviveGuiC = {}
ReviveGuiC.__index = ReviveGuiC
ReviveGuiC.className = "ReviveGui"
ReviveGuiC.TAG_NAME = ReviveGuiC.className

function ReviveGuiC.new(RootGui)
    local self = {
        RootGui = RootGui,
        _maid = Maid.new(),
    }
    setmetatable(self, ReviveGuiC)

    if not self:getFields() then return end
    self:handleRevive()

    return self
end

local S = Data.Strings.Strings
function ReviveGuiC:startOffer()
    local maid = Maid.new()

    -- local Header = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootGui, refName="Header"})
    -- if Header then
    --     local pointsData = Data.Money.Money[S.Points]
    --     local prettyName = pointsData.prettyNameShort or pointsData.prettyName
    --     Header.Text = ("Previous %s: %s"):format(prettyName, NumberFormatter.numberToEng(previousPoints))
    -- end
    self.RootGui:SetAttribute("devProductName", "Revive")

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

function ReviveGuiC:setTimer()
    local maid = Maid.new()
    local res = {
        maid = maid,
    }

    res.promise = Promise.try(function()
        local ButtonText = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootGui, refName="ButtonText"})
        local duration = 10
        local t1 = Cronos:getTime() + duration
        local timeLeft = t1 - Cronos:getTime()
        ButtonText.Text = ("Revive (%s)"):format(TimeFormatter.formatToHHMMSS(math.max(timeLeft, 0)))
        while timeLeft > 0 do
            Cronos.wait(1)
            timeLeft = math.max(t1 - Cronos:getTime(), 0)
            ButtonText.Text = ("Revive (%s)"):format(TimeFormatter.formatToHHMMSS(math.max(timeLeft, 0)))
        end
        ButtonText.Text = ("Revive (%s)"):format(TimeFormatter.formatToHHMMSS(math.max(timeLeft, 0)))
    end)

    return res
end

function ReviveGuiC:handlePurchase()
    local res = {}
    res.promise = Promise.fromEvent(
        self.playerState:getEvent(S.Session, "Checkpoint", "resetCheckpoint"),
        function(state, action)
            return action.purchasedCheckpoint == true
        end
    )
    return res
end

function ReviveGuiC:handleRevive()
    self._maid:Add2(self.CharSpawnedRE.OnClientEvent:Connect(function()
        if localPlayer:GetAttribute("CannotRevive") then return end
        local maid = self._maid:Add2(Maid.new(), "StartOffer")
        maid:Add2(Promise.delay(3):andThen(function()
            local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = localPlayer})
            if not playerState then return end

            local checkState = playerState:get(S.Session, "Checkpoint")
            local checkPos = checkState.pos
            if not checkPos then return end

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
end

function ReviveGuiC:getFields()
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

function ReviveGuiC:Destroy()
    self._maid:Destroy()
end

return ReviveGuiC