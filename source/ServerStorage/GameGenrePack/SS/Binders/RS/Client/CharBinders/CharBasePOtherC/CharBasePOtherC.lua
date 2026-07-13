local Players = game:GetService("Players")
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
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})

local localPlayer = Players.LocalPlayer

local CharBasePOtherC = {}
CharBasePOtherC.__index = CharBasePOtherC
CharBasePOtherC.className = "CharBasePOther"
CharBasePOtherC.TAG_NAME = CharBasePOtherC.className

function CharBasePOtherC.new(char)
    local isLocalChar, player = CharUtils.isLocalChar(char)
    if isLocalChar then return end

    local self = {
        player = player,
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharBasePOtherC)

    if not self:getFields() then return end
    self:handleOpenBase()

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function CharBasePOtherC:handleOpenBase()
    self._maid:Add2(self.OpenBaseProximityPrompt.Triggered:Connect(function()
        local RequestBuyRobuxUnlockBaseRE = ComposedKey.getEvent(localPlayer, "RequestBuyRobuxUnlockBase")
        if not RequestBuyRobuxUnlockBaseRE then return end
        RequestBuyRobuxUnlockBaseRE:FireServer(self.player)
        -- RequestBuyRobuxUnlockBaseRE:FireServer()
    end))
    self.OpenBaseProximityPrompt.Enabled = true
end

function CharBasePOtherC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            self.baseId = self.player:GetAttribute("baseId")
            if not self.baseId then return end

            self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            if not self.TycoonArea then return end

            self.BasesF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="Bases"})
            if not self.BasesF then return end
            self.BasesF = self.BasesF:FindFirstChild("Bases")
            if not self.BasesF then return end

            self.Base = ComposedKey.getFirstDescendant(self.BasesF, {self.baseId, "Base"})
            if not self.Base then return end

            self.OpenBaseProximityPrompt = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.Base, refName="OpenBaseProximityPrompt"})
            if not self.OpenBaseProximityPrompt then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=1
    })
    return ok
end

function CharBasePOtherC:Destroy()
    self._maid:Destroy()
end

return CharBasePOtherC