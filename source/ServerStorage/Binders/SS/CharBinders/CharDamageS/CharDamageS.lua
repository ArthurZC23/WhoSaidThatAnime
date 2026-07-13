local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local TableUtils = Mod:find({"Table", "Utils"})
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local Promise = Mod:find({"Promise", "Promise"})

local BarsData = Data.Bars.Bars

local CharDamageS = {}
CharDamageS.__index = CharDamageS
CharDamageS.className = "CharDamage"
CharDamageS.TAG_NAME = CharDamageS.className

function CharDamageS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharDamageS)

    if not self:getFields() then return end
    self:createSignals()
    self:createRemotes()
    self:setPlayerNetwork()

    self.charParts.humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
    -- self:handleDamageRawHealth()
    self:setMaxAndCurrentHealth()
    self:handleDamageStateHealth()
    self:recoverHealthIdle()
    self:handleDamageRegion()

    self:handleDamageWave()

    return self
end

function CharDamageS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

function CharDamageS:handleDamageWave()
    self.network:Connect(self.CharDamageWaveRE.OnServerEvent, function(player, damage, dir)
        if Data.Engine.Engine.gameConfig.disableKillerBlockDamage then return end

        -- do
        --     local action = {
        --         name = "setCheckpoint",
        --         pos = char:GetPivot().Position,
        --     }
        --     playerState:set(S.Session, "Checkpoint", action)
        -- end

        self.char:SetAttribute("Pushed", true)
        self.charRagdoll:setRagdoll(true, {
            Impulse = {
                dir = dir,
                mag = script:GetAttribute("PushForceMag")
            },
        })
        self:giveDamage(damage)

        Promise.delay(2.5)
        :andThen(function()
            self.char:SetAttribute("Pushed", nil)

            local state = self.charState:get(S.Session, "Bars")
            local current = state["health"].current
            if current > 0 then
                self:setRagdoll(false)
            end

        end)

        -- if not Data.Engine.Engine.gameConfig.muteScream then
        --     local screamIdx = Random.new():NextInteger(1, 3)
        --     do
        --         local action = {
        --             name = "playSfx",
        --             sfx = ("Scream_%s"):format(screamIdx)
        --         }
        --         playerState:set(S.Session, "Ux", action)
        --     end
        -- end
    end)
end

function CharDamageS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.char, {
        events = {"CharDamageWave"},
        functions = {},
    }))
end

function CharDamageS:setMaxAndCurrentHealth()
    local maxHealth = 100
    do
        local action = {
            name = "setMaxHealth",
            value = maxHealth,
        }
        self.charState:set(S.Session, "Bars", action)
    end
    do
        local action = {
            name = "setHealth",
            value = maxHealth,
        }
        self.charState:set(S.Session, "Bars", action)
    end
end



local BigBen = Mod:find({"Cronos", "BigBen"})
function CharDamageS:startDamage(action)
    local maid = Maid.new()
    self._maid:Add(BigBen.every(action.step or 2, "Heartbeat", "time_", true):Connect(function()
        self:giveDamage(action.damage)
    end))
    return maid
end

function CharDamageS:handleDamageRegion()
    local function update(regionState, action, regionName)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), ("UpdateDamageRegion_%s"):format(regionName))
        if not action.damage then return end
        uMaid:Add2(self:startDamage(action))
    end
    self._maid:Add2(self.charState:getEvent(S.Session, "Regions", "CheckDamage"):Connect(update))
end

local Promise = Mod:find({"Promise", "Promise"})
function CharDamageS:recoverHealthIdle(damage, kwargs)
    local function startIdleRecovery()
        self._maid:Add2(BigBen.every(1, "Heartbeat", "time_", false):Connect(function()
            local state = self.charState:get(S.Session, "Bars")
            local current = state["health"].current
            local max = state["health"].max
            local recovery = 1e-2 * max
            local health = math.min(current + recovery, max)
            do
                local action = {
                    name = "setHealth",
                    setType = BarsData.setType.recovery,
                    value = health,
                }
                self.charState:set(S.Session, "Bars", action)
            end
            if health >= max then
                self._maid:Remove("IdleRecovery")
            end
        end), "IdleRecovery")
    end

    local function update(state, action)
        if self._maid.isDestroyed then return end
        if action.setType ~= BarsData.setType.damage then return end

        local uMaid = self._maid:Add2(Maid.new(), "Update")
        self._maid:Remove("IdleRecovery")
        uMaid:Add2(Promise.delay(3):andThen(function()
            startIdleRecovery()
        end))
    end
    self._maid:Add(self.charState:getEvent(S.Session, "Bars", "setHealth"):Connect(update))

    startIdleRecovery()
end

function CharDamageS:giveDamage(damage, kwargs)
    kwargs = kwargs or {}
    local health = self.charState:get(S.Session, "Bars").health.current
    if health <= 0 then return end
    local newHealth = math.max(0, health - damage)
    do
        local action = {
            name = "setHealth",
            setType = BarsData.setType.damage,
            value = newHealth,
            dmg = true,
        }
        if kwargs.actionParams then
            TableUtils.complementRestrained(action, kwargs.actionParams)
        end
        self.charState:set(S.Session, "Bars", action)
    end
end

function CharDamageS:isInvencible()
    return false
end

function CharDamageS:handleDamageStateHealth()
    self._maid:Add(self.charState:getEvent(S.Session, "Bars", "setHealth"):Connect(function(state, action)
        local kwargs  = action.hadesKwargs or {}
        if self:isInvencible() then return end
        if state.health.current <= 0 then
            if not self.char:GetAttribute("isRagdoll") then
                self.charRagdoll:setRagdoll(true, {})
            end
            self._maid:Add2(Promise.delay(3)
            :andThen(function()
                self.charHades.KillSignalSE:Fire(action.deathCause or "Default", kwargs)
            end))
        end
    end))

    self._maid:Add(self.DamageKillSE:Connect(function(kwargs)
        kwargs  = kwargs or {}
        if self:isInvencible() then return end
        if not self.char:GetAttribute("isRagdoll") then
            self.charRagdoll:setRagdoll(true, {})
        end
        self._maid:Add2(Promise.delay(3)
        :andThen(function()
            self.charHades.KillSignalSE:Fire(kwargs.deathCause or "Default", kwargs)
        end))
    end))
end

function CharDamageS:handleDamageRawHealth()
    self._maid:Add(self.DamageSE:Connect(function(damage, kwargs)
        kwargs  = kwargs or {}
        if self:isInvencible() then return end
        local health = self.charParts.humanoid.Health - damage
        if health <= 0 and  kwargs.deathCause then
            self.charHades.KillSignalSE:Fire(kwargs.deathCause, kwargs)
        else
            self.charParts.humanoid.Health = self.charParts.humanoid.Health - damage
        end
    end))

    self._maid:Add(self.DamageKillSE:Connect(function(kwargs)
        kwargs  = kwargs or {}
        if self:isInvencible() then return end

        if kwargs.deathCause then
            self.charHades.KillSignalSE:Fire(kwargs.deathCause, kwargs)
        else
            self.charParts.humanoid.Health = 0
        end
    end))
end

function CharDamageS:createSignals()
    return self._maid:Add(GaiaShared.createBinderSignals(self, self.char, {
        events = {"Damage", "DamageKill"},
    }))
end

local Players = game:GetService("Players")
function CharDamageS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            self.player = Players:GetPlayerFromCharacter(self.char)
            if not self.player then return end
            local bindersData = {
                {"PlayerState", self.player},
                {"CharParts", self.char},
                {"CharState", self.char},
                {"CharHades", self.char},
                {"CharRagdoll", self.char},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
    })
    return ok
end

function CharDamageS:Destroy()
    self._maid:Destroy()
end

return CharDamageS