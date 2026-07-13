local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local RarityTimersViewC = {}
RarityTimersViewC.__index = RarityTimersViewC
RarityTimersViewC.className = "RarityTimersView"
RarityTimersViewC.TAG_NAME = RarityTimersViewC.className

RarityTimersViewC.bag = {}

function RarityTimersViewC.new(_gui)
    local self = {
        _gui = _gui,
        _maid = Maid.new(),
    }
    setmetatable(self, RarityTimersViewC)

    if not self:getFields() then return end
    self:handleView()

    return self
end

function RarityTimersViewC:setTimeLeft(rarityName, rData)
    local timeLeft = self._gui:GetAttribute(rarityName)
    rData.timeLeft = timeLeft
end

local TimeFormatter = Mod:find({"Formatters", "TimeFormatter"})
local BigBen = Mod:find({"Cronos", "BigBen"})
function RarityTimersViewC:handleView()
    local uiData = Data.Collectables.Collectables.rarityOddsUi
    local rarityData = {
        Legendary = {
            r = math.floor(255 * uiData[S.Legendary].TextColor3.R),
            g = math.floor(255 * uiData[S.Legendary].TextColor3.G),
            b = math.floor(255 * uiData[S.Legendary].TextColor3.B),
        },
        Cosmic = {
            r = math.floor(255 * uiData[S.Cosmic].TextColor3.R),
            g = math.floor(255 * uiData[S.Cosmic].TextColor3.G),
            b = math.floor(255 * uiData[S.Cosmic].TextColor3.B),
        },
    }
    for rarityName, rData in pairs(rarityData) do
        self:setTimeLeft(rarityName, rData)
    end

    self._maid:Add2(BigBen.every(1, "Heartbeat", "time_", false):Connect(function(_, timeStep)
        for rarityName, rData in pairs(rarityData) do
            rData.timeLeft = math.max(rData.timeLeft - timeStep, 0)
            if rData.timeLeft <= 0 then
                self:setTimeLeft(rarityName, rData)
            end
            local RarityText = self._gui[rarityName]
            RarityText.RichText = true
            RarityText.Text = ("Guaranteed <font color=\"rgb(%s, %s, %s)\">%s</font> in %s"):format(rData.r, rData.g, rData.b, rarityName, TimeFormatter.formatSecondsToMMSS(rData.timeLeft))
        end
    end))
end

function RarityTimersViewC:getFields()
    return WaitFor.GetAsync({
        getter=function()

            if not self._gui:GetAttribute(S.Legendary) then return end
            if not self._gui:GetAttribute(S.Cosmic) then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

             return true
        end,
        keepTrying=function()
            return self._gui.Parent
        end,
        cooldown=1
    })
end

function RarityTimersViewC:Destroy()
    self._maid:Destroy()
end

return RarityTimersViewC