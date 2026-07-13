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
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local function setAttributes()

end
setAttributes()

local CharTeamS = {}
CharTeamS.__index = CharTeamS
CharTeamS.className = "CharTeam"
CharTeamS.TAG_NAME = CharTeamS.className

function CharTeamS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharTeamS)

    if not self:getFields() then return end
    self:handleTeamChange()

    return self
end

function CharTeamS:addTeamTags()
    local team = self.player:GetAttribute("team")
    local maid = self._maid:Add2(Maid.new(), "TeamTags")
    maid:Add2(function()
        for _, tagData in ipairs(Data.Teams.TeamTags.charTags[team]) do
            self.char:RemoveTag(tagData)
        end
    end)
    for _, tagData in ipairs(Data.Teams.TeamTags.charTags[team]) do
        self.char:AddTag(tagData)
    end
end

function CharTeamS:handleTeamChange()
    local function update()
        if self.char:GetAttribute("Dead") then return end
        local team = self.player:GetAttribute("team")
        self.charHades.KillSignalSE:Fire("ChangeTeam", {team = team})
        -- self:addTeamTags()
    end
    self._maid:Add2(self.player:GetAttributeChangedSignal("team"):Connect(update))
    local team = self.player:GetAttribute("team")
    if team then
        self:addTeamTags()
    end
end

function CharTeamS:getFields()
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

function CharTeamS:Destroy()
    self._maid:Destroy()
end

return CharTeamS