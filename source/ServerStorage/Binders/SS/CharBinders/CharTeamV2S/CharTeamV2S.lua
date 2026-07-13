local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerUtils = Mod:find({"PlayerUtils", "PlayerUtils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local function setAttributes()

end
setAttributes()

local CharTeamV2S = {}
CharTeamV2S.__index = CharTeamV2S
CharTeamV2S.className = "CharTeamV2"
CharTeamV2S.TAG_NAME = CharTeamV2S.className

function CharTeamV2S.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharTeamV2S)

    if not self:getFields() then return end
    self:handleTeamChange()

    return self
end

function CharTeamV2S:addTeamTags(teamScope)
    local team = self.player:GetAttribute(teamScope)
    local maid = self._maid:Add2(Maid.new(), ("%s_TeamTags"):format(teamScope))
    if not team then return end
    local tags = Data.TeamsV2[teamScope].TeamTags.charTags[team]
    maid:Add2(function()
        for _, tagData in ipairs(tags) do
            self.char:RemoveTag(tagData)
        end
    end)
    -- print("[CharTeamV2S:addTeamTags] ", teamScope)
    for _, tagData in ipairs(tags) do
        -- print("[CharTeamV2S:addTeamTags] ", tagData)
        self.char:AddTag(tagData)
    end
end

function CharTeamV2S:handleTeamChange()
    for teamScope, data in pairs(Data.TeamsV2.Teams.scopes) do
        local function update()
            if data.killOnTeamChange then
                if self.char:GetAttribute("Dead") then return end
                local team = self.player:GetAttribute(teamScope)
                WaitFor.BObj(self.char, "CharHades"):andThen(function(charHades)
                    charHades.KillSignalSE:Fire("ChangeTeam", {teamScope = teamScope, team = team})
                end)
            else
                self:addTeamTags(teamScope)
            end
        end
        self._maid:Add2(self.player:GetAttributeChangedSignal(teamScope):Connect(update))
        local team = self.player:GetAttribute(teamScope)
        if team then
            self:addTeamTags(teamScope)
        end
    end
end

function CharTeamV2S:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.player = PlayerUtils:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            local bindersData = {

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

function CharTeamV2S:Destroy()
    self._maid:Destroy()
end

return CharTeamV2S