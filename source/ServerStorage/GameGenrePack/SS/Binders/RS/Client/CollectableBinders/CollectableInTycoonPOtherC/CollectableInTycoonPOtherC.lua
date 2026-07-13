local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local CFrameUtils = Mod:find({"Mosby", "CFrameUtils"})
local Promise = Mod:find({"Promise", "Promise"})
local BigBen = Mod:find({"Cronos", "BigBen"})

local localPlayer = Players.LocalPlayer

local function setAttributes()

end
setAttributes()

local CollectableInTycoonPOtherC = {}
CollectableInTycoonPOtherC.__index = CollectableInTycoonPOtherC
CollectableInTycoonPOtherC.className = "CollectableInTycoonPOther"
CollectableInTycoonPOtherC.TAG_NAME = CollectableInTycoonPOtherC.className

function CollectableInTycoonPOtherC.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableInTycoonPOtherC)

    if not self:getFields() then return end
    local isOwnedByLocalPlayer = self.player == localPlayer
    if isOwnedByLocalPlayer then return end
    if not self:getFields2() then return end

    self:handleStealInterface()

    return self
end

function CollectableInTycoonPOtherC:handleStealInterface()
    self.StealProximityPrompt.Enabled = true
end


local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableInTycoonPOtherC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local playerId =  self.RootModel:GetAttribute("playerId")
            if not playerId then return end

            self.player = Players:GetPlayerByUserId(playerId)
            if not self.player then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableInTycoonPOtherC:getFields2()
    return WaitFor.GetAsync({
        getter=function()
            self.id = self.RootModel:GetAttribute("CollectableId")
            if not self.id then return end

            self.posId = self.RootModel:GetAttribute("TycoonPosId")
            if not self.posId then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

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

            local CollectableF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.Base, refName=("Collectable_%s"):format(tostring(self.posId))})
            if not CollectableF then return end

            local CollectableRootModel = ComposedKey.getFirstDescendant(CollectableF, {"Model"})
			if not CollectableRootModel then return end

            self.FrontBlockAttach = SharedSherlock:find({"EzRef", "GetSync"}, {inst=CollectableRootModel, refName="FrontBlockAttach"})
            if not self.FrontBlockAttach then return end

            self.StealProximityPrompt = ComposedKey.getFirstDescendant(self.FrontBlockAttach, {"StealProximityPrompt"})
            if not self.StealProximityPrompt then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableInTycoonPOtherC:Destroy()
    self._maid:Destroy()
end

return CollectableInTycoonPOtherC