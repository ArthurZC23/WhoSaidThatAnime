local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerUtils = Mod:find({"PlayerUtils", "PlayerUtils"})

local function setAttributes()

end
setAttributes()

local CharTeleportAdmEventS = {}
CharTeleportAdmEventS.__index = CharTeleportAdmEventS
CharTeleportAdmEventS.className = "CharTeleportAdmEvent"
CharTeleportAdmEventS.TAG_NAME = CharTeleportAdmEventS.className

function CharTeleportAdmEventS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharTeleportAdmEventS)

    if not self:getFields() then return end
    self:teleportToRegion()

    return self
end

function CharTeleportAdmEventS:teleportToRegion()
    local BigBen = Mod:find({"Cronos", "BigBen"})
    self._maid:Add(BigBen.every(30, "Heartbeat", "time_", true):Connect(function()
        local regionState = self.charState:get(S.Session, "Regions")
        if regionState.regions[self.regionName] then return end
        self.char:PivotTo(self.SRefPlayerSpawn:PivotTo())
    end))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharTeleportAdmEventS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.player = PlayerUtils:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            local bindersData = {
                {"CharParts", self.char},
                {"CharProps", self.char},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            self.regionName = self.player:GetAttribute("EventRegionName")
            if not self.regionName then return end

            local admEventArenaName = workspace:GetAttribute("admEventArenaName")
            if not admEventArenaName then return end

            self.Arena = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName=admEventArenaName})
            if not self.Arena then return end

            self.SRefPlayerSpawn = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.Arena, refName="SRefPlayerSpawn"})
            if not self.SRefPlayerSpawn then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=nil
    })
end

function CharTeleportAdmEventS:Destroy()
    self._maid:Destroy()
end

return CharTeleportAdmEventS