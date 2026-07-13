local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local SharedSherlock = require(ReplicatedStorage.Sherlocks.Shared.SharedSherlock)
local GaiaShared = Mod:find({"Gaia", "Shared"})
local Maid = Mod:find({"Maid"})

local PlayerLeaderstats = {}
PlayerLeaderstats.__index = PlayerLeaderstats
PlayerLeaderstats.className = "PlayerLeaderstats"
PlayerLeaderstats.TAG_NAME = PlayerLeaderstats.className


function PlayerLeaderstats.new(player)
    local self = {
        player = player,
        stats = {},
        _maid = Maid.new(),
    }
    setmetatable(self, PlayerLeaderstats)
    if not self:getFields() then return end
    self:createSignals()
    self:handleSignal()
    self:createLeaderstatsFolder()
    self:initializeLeaderstats()
    self:handleLeaderstatsEvents()

    return self
end

function PlayerLeaderstats:createLeaderstatsFolder()
    self.leaderstats = GaiaShared.create("Folder", {
        Name = "leaderstats",
        Parent = self.player,
    })
end

function PlayerLeaderstats:initializeLeaderstats()
    local PlayerLeaderstatsData = Data.Scores.Leaderstats.PlayerLeaderstats

    for _, statData in ipairs(PlayerLeaderstatsData.leaderstats) do
        self.stats[statData.name] = GaiaShared.create(statData._type, {
            Name = statData.viewName,
            Parent = self.leaderstats,
        })
    end
end

function PlayerLeaderstats:handleLeaderstatsEvents()
    local PlayerLeaderstatsData = Data.Scores.Leaderstats.PlayerLeaderstats
    for _, data in ipairs(PlayerLeaderstatsData.events) do
        self._maid:Add2(self.playerState:getEvent(data.stateType, data.scope, data.eventName):Connect(function(state, action)
            if self.playerState.isDestroyed then return end
            data.update(self.stats[data.name], state, action, self.playerState)
        end))
        data.update(self.stats[data.name], self.playerState:get(data.stateType, data.scope), self.playerState)
    end
end

function PlayerLeaderstats:handleSignal()
    self._maid:Add2(self.UpdateLeaderstatsSE:Connect(function(statName, value)
        self.stats[statName].Value = value
    end))
end

function PlayerLeaderstats:createSignals()
    return self._maid:Add(GaiaShared.createBinderSignals(self, self.player, {
        events = {"UpdateLeaderstats"},
    }))
end

local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PlayerLeaderstats:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent and self.player:HasTag(PlayerLeaderstats.TAG_NAME)
        end,
        cooldown=nil
    })
end

function PlayerLeaderstats:Destroy()
    self._maid:Destroy()
end

return PlayerLeaderstats