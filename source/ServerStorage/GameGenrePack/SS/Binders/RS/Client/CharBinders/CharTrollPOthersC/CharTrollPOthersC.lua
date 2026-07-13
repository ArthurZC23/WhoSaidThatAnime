local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local Promise = Mod:find({"Promise", "Promise"})
local Bach = Mod:find({"Bach", "Bach"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local CharUtils = Mod:find({"CharUtils", "CharUtils"})

local Blur = Lighting.Blur

local localPlayer = Players.LocalPlayer

local camera = workspace.CurrentCamera

local CharTrollPOthersC = {}
CharTrollPOthersC.__index = CharTrollPOthersC
CharTrollPOthersC.className = "CharTrollPOthers"
CharTrollPOthersC.TAG_NAME = CharTrollPOthersC.className

local function setAttributes()
    script:SetAttribute("PushForceMag", 1.5e3)
end
setAttributes()

function CharTrollPOthersC.new(char)
    local isLocalChar = CharUtils.isLocalChar(char)
    if isLocalChar then return end

    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharTrollPOthersC)

    if not self:getFields() then return end
    self.ProximityPrompt.Enabled = true

    return self
end

local Devices = ReplicatedStorage.Devices
function CharTrollPOthersC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            self.player = Players:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            local bindersData = {
                {"CharParts", self.char},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            self.ProximityPrompt = ComposedKey.getFirstDescendant(self.char, {"HumanoidRootPart", "RootRigAttachment", "PushPp"})
            if not self.ProximityPrompt then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent and self.char:HasTag(CharTrollPOthersC.TAG_NAME)
        end,
        cooldown=1
    })
    return ok
end

function CharTrollPOthersC:Destroy()
    self._maid:Destroy()
end

return CharTrollPOthersC