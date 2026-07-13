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

local PlayerTeamS = {}
PlayerTeamS.__index = PlayerTeamS
PlayerTeamS.className = "PlayerTeam"
PlayerTeamS.TAG_NAME = PlayerTeamS.className

function PlayerTeamS.new(player)
    local self = {
        _maid = Maid.new(),
        player = player,
    }
    setmetatable(self, PlayerTeamS)

    if not self:getFields() then return end

    self:createRemotes()
    self:setPlayerNetwork()
    self:handleTeamChange()
    self:setInitialTeam()
    -- self:updateTeam()

    return self
end

function PlayerTeamS:updateTeam()
    -- local function update(state)
    --     if Data.Engine.Engine.isTeamFixed then return end
    --     if state.matchState == S.Match then
    --         local pickedPlayers = state.pickedPlayers
    --         local idx = table.find(pickedPlayers, self.player.Name)
    --         if idx then
    --             self.player:SetAttribute("team", S.MatchCatcher)
    --         else
    --             self.player:SetAttribute("team", S.MatchEscaper)
    --         end
    --     else
    --         if not (self.player:GetAttribute("team") == S.Lobby) then
    --             self.player:SetAttribute("team", S.Lobby)
    --         end
    --     end
    -- end
    -- self._maid:Add(gameState:getEvent(S.Session, "MatchManager", "setMatchState"):Connect(update))
    -- local state = gameState:get(S.Session, "MatchManager")
    -- update(state)
end

function PlayerTeamS:setInitialTeam()
    if Data.Engine.Engine.initialTeam then
        self.player:SetAttribute("team", Data.Engine.Engine.initialTeam)
    else
        self.player:SetAttribute("team", S.HumanTeam)
    end
end

function PlayerTeamS:addTeamTags()
    local team = self.player:GetAttribute("team")
    local maid = self._maid:Add2(Maid.new(), "TeamTags")
    maid:Add2(function()
        for _, tagData in ipairs(Data.Teams.TeamTags.playerTags[team]) do
            self.player:RemoveTag(tagData)
        end
    end)
    for _, tagData in ipairs(Data.Teams.TeamTags.playerTags[team]) do
        self.player:AddTag(tagData)
    end
end

function PlayerTeamS:handleTeamChange()
    local function update()
        self:addTeamTags()
    end
    self._maid:Add2(self.player:GetAttributeChangedSignal("team"):Connect(update))
    local team = self.player:GetAttribute("team")
    if team then
        self:addTeamTags()
    end
end

function PlayerTeamS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {},
        functions = {},
    }))
end

function PlayerTeamS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

function PlayerTeamS:getFields()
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

function PlayerTeamS:Destroy()
    self._maid:Destroy()
end

return PlayerTeamS