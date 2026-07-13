local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local TableUtils = Mod:find({"Table", "Utils"})
local PlayerUtils = Mod:find({"PlayerUtils", "PlayerUtils"})

local function setAttributes()

end
setAttributes()

local CharWalkSpeedManagerS = {}
CharWalkSpeedManagerS.__index = CharWalkSpeedManagerS
CharWalkSpeedManagerS.className = "CharWalkSpeedManager"
CharWalkSpeedManagerS.TAG_NAME = CharWalkSpeedManagerS.className

function CharWalkSpeedManagerS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharWalkSpeedManagerS)

    if not self:getFields() then return end
    self:setPlayerNetwork()
    self:createRemotes()
    self:handleWalkSpeedSet()
    self:handleSpeedUpgrade()
    -- self:handleSpeedBoost()

    return self
end

local Promise = Mod:find({"Promise", "Promise"})
function CharWalkSpeedManagerS:handleSpeedBoost()
    local function update(state)
        local speedBoost = state.boosts.speed.value
        local prop = self.charProps.props[self.charParts.humanoid]
        local cause = "Boost"

        if not speedBoost then
            prop:removeCause("WalkSpeed", cause)
            return
        end

        local uMaid = self._maid:Add2(Maid.new(), "UpdateSpeedBoost")
        uMaid:Add2(Promise.delay(15):andThen(function()
            do
                local action = {
                    name="setSpeedBoost",
                }
                self.playerState:set(S.Session, "Boosts", action)
            end
        end))

        local isPercentage = state.boosts.speed.isPercentage
        local speed = self.charParts.humanoid.WalkSpeed
        local text
        if isPercentage then
            speed = (1 + speedBoost) * speed
            text = ("Speed boost of %s %%"):format(100 * speedBoost)
        else
            speed += speedBoost
            text = ("Speed boost of %s"):format(speedBoost)
        end
        local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})


        NotificationStreamRE:FireClient(self.player,
            {
                Text = text,
            },
            {
                RootGui = "TopCenter",
            }
        )
        prop:set("WalkSpeed", cause, speed)
    end
    self._maid:Add2(self.playerState:getEvent(S.Session, "Boosts", "setSpeedBoost"):Connect(update))
    local state = self.playerState:get(S.Session, "Boosts")
    update(state)
end

function CharWalkSpeedManagerS:handleSpeedUpgrade()
    local function update(state)
        if self.player:GetAttribute("isPlayerCustomSpeed") then return end
        local prop = self.charProps.props[self.charParts.humanoid]
        local cause = "Default"
        local speed = state.ups.Speed
        prop:set("WalkSpeed", cause, speed)
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Upgrades", "setSpeed"):Connect(update))
    local state = self.playerState:get(S.Stores, "Upgrades")
    update(state)
end

function CharWalkSpeedManagerS:handleWalkSpeedSet()
    self.network:Connect(self.SetWalkSpeedRE.OnServerEvent, function(player, kwargs)
        if kwargs.reset then
            self:setDefaultSpeed()
            return
        end
        local softMinWalkSpeed = 8
        local upgradeState = self.playerState:get(S.Stores, "Upgrades")
        local maxSpeed = upgradeState.ups.Speed + 0.1
        local walkSpeed = math.clamp(kwargs.walkSpeed, softMinWalkSpeed, maxSpeed)
        local prop = self.charProps.props[self.charParts.humanoid]
        local cause = "Default"
        prop:set("WalkSpeed", cause, walkSpeed)
        self.player:SetAttribute("isPlayerCustomSpeed", true)
        self.player:SetAttribute("playerCustomSpeed", walkSpeed)
    end)
end

function CharWalkSpeedManagerS:setDefaultSpeed()
    local upgradeState = self.playerState:get(S.Stores, "Upgrades")
    local prop = self.charProps.props[self.charParts.humanoid]
    local cause = "Default"
    local speed = upgradeState.ups.Speed + 0.1
    prop:set("WalkSpeed", cause, speed)
    self.player:SetAttribute("isPlayerCustomSpeed", nil)
    self.player:SetAttribute("playerCustomSpeed", nil)
end

function CharWalkSpeedManagerS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.char, {
        events = {"SetWalkSpeed"},
        functions = {},
    }))
end

function CharWalkSpeedManagerS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharWalkSpeedManagerS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.player = PlayerUtils:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            local bindersData = {
                {"CharParts", self.char},
                {"CharState", self.char},
                {"CharProps", self.char},
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=nil
    })
end

function CharWalkSpeedManagerS:Destroy()
    self._maid:Destroy()
end

return CharWalkSpeedManagerS