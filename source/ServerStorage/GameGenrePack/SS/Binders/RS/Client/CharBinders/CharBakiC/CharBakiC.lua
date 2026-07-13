local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local CharUtils = Mod:find({"CharUtils", "CharUtils"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Promise = Mod:find({"Promise", "Promise"})

local CharBakiC = {}
CharBakiC.__index = CharBakiC
CharBakiC.className = "CharBaki"
CharBakiC.TAG_NAME = CharBakiC.className

function CharBakiC.new(char)
    local isLocalChar, player = CharUtils.isLocalChar(char)
    if not isLocalChar then return end

    local self = {
        player = player,
        char = char,
        _maid = Maid.new(),
        controllers = {},
        views = {},
    }
    setmetatable(self, CharBakiC)

    if not self:getFields() then return end
    self:handleRagdollFlinge()

    return self
end

function CharBakiC:handleRagdollFlinge()
    local function update(_, action)
        if self._maid.isDestroyed then return end
        if self.char:GetAttribute("iframes") then return end
        if action.iframes then
            self.char:SetAttribute("iframes", true)
            Promise.delay(action.iframes):andThen(function()
                self.char:SetAttribute("iframes", nil)
            end)
        end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateRagdollFlinge")
        self.charParts.hrp:ApplyImpulse(action.force)
        uMaid:Add2(Promise.delay(action.dur):andThen(function()
            self.charRagdoll:setRagdoll(false)
        end))
        self.charRagdoll:setRagdoll(true)

    end
    self._maid:Add2(self.charState:getEvent(S.Session, "Baki", "ragdollFlinge"):Connect(update))
end

function CharBakiC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
                {"CharState", self.char},
                {"CharParts", self.char},
                {"CharRagdoll", self.char},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=1
    })
    return ok
end

function CharBakiC:Destroy()
    self._maid:Destroy()
end

return CharBakiC