local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local TableUtils = Mod:find({"Table", "Utils"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Cronos = Mod:find({"Cronos", "Cronos"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local PlayerTeamV2S = {}
PlayerTeamV2S.__index = PlayerTeamV2S
PlayerTeamV2S.className = "PlayerTeamV2"
PlayerTeamV2S.TAG_NAME = PlayerTeamV2S.className

function PlayerTeamV2S.new(player)
    local self = {
        _maid = Maid.new(),
        player = player,
    }
    setmetatable(self, PlayerTeamV2S)

    if not self:getFields() then return end

    self:createRemotes()
    self:setPlayerNetwork()
    self:handleTeamChange()
    -- self:setInitialTeam()

    return self
end

function PlayerTeamV2S:setInitialTeam()
    -- local matchManagerState = gameState:get(S.Session, "MatchManager")
    -- if Data.Engine.Engine.initialTeam then
    --     self.player:SetAttribute("team", Data.Engine.Engine.initialTeam)
    -- elseif matchManagerState.matchState == S.Match then
    --     self.player:SetAttribute("team", S.MatchEscaper)
    -- else
    --     self.player:SetAttribute("team", S.Lobby)
    -- end
end

function PlayerTeamV2S:addTeamTags(teamScope)
    local team = self.player:GetAttribute(teamScope)
    local maid = self._maid:Add2(Maid.new(), ("%s_TeamTags"):format(teamScope))
    if not team then return end
    local tags = Data.TeamsV2[teamScope].TeamTags.playerTags[team]
    maid:Add2(function()
        for _, tagData in ipairs(tags) do
            self.player:RemoveTag(tagData)
        end
    end)
    for _, tagData in ipairs(tags) do
        self.player:AddTag(tagData)
    end
end

function PlayerTeamV2S:handleTeamChange()
    for teamScope, data in pairs(Data.TeamsV2.Teams.scopes) do
        local function update()
            self:addTeamTags(teamScope)
        end
        self._maid:Add2(self.player:GetAttributeChangedSignal(teamScope):Connect(update))
        local team = self.player:GetAttribute(teamScope)
        if team then
            self:addTeamTags(teamScope)
        end
    end
end

function PlayerTeamV2S:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {
            -- "BecomeMonster",
        },
        functions = {},
    }))
end

function PlayerTeamV2S:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

function PlayerTeamV2S:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
    })
    return ok
end

function PlayerTeamV2S:Destroy()
    self._maid:Destroy()
end

return PlayerTeamV2S