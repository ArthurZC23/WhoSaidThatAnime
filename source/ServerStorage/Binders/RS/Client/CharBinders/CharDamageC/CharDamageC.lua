local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local CharUtils = Mod:find({"CharUtils", "CharUtils"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local BigBen = Mod:find({"Cronos", "BigBen"})

local localPlayer = Players.LocalPlayer
local binderCharParts = SharedSherlock:find({"Binders", "getBinder"}, {tag="CharParts"})

local CharDamageC = {}
CharDamageC.__index = CharDamageC
CharDamageC.className = "CharDamage"
CharDamageC.TAG_NAME = CharDamageC.className

function CharDamageC.new(char)
    local isLocalChar = CharUtils.isLocalChar(char)

    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharDamageC)

    if not self:getFields() then return end

    return self
end

function CharDamageC:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            local bindersData = {
                {"CharParts", self.char},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
    })
    return ok
end

function CharDamageC:Destroy()
    self._maid:Destroy()
end

return CharDamageC