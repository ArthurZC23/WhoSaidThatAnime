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

local CollectableInTycoonC = {}
CollectableInTycoonC.__index = CollectableInTycoonC
CollectableInTycoonC.className = "CollectableInTycoon"
CollectableInTycoonC.TAG_NAME = CollectableInTycoonC.className

function CollectableInTycoonC.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableInTycoonC)

    if not self:getFields() then return end
    local isOwnedByLocalPlayer = self.player == localPlayer
    if not isOwnedByLocalPlayer then return end
    if not self:getFields2() then return end

    self:handleSellFeedInterfaces()

    return self
end

function CollectableInTycoonC:handleSellFeedInterfaces()
    local function update()
        local hasFood = localPlayer:GetAttribute("hasFood")
        if hasFood then
            self.FeedProximityPrompt.Enabled = true
            self.SellProximityPrompt.Enabled = false
        else
            self.FeedProximityPrompt.Enabled = false
            self.SellProximityPrompt.Enabled = true
        end
    end
    self._maid:Add(localPlayer:GetAttributeChangedSignal("hasFood"):Connect(update))
    update()
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableInTycoonC:getFields()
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

function CollectableInTycoonC:getFields2()
    return WaitFor.GetAsync({
        getter=function()
            self.id = self.RootModel:GetAttribute("CollectableId")
            if not self.id then return end

            self.posId = self.RootModel:GetAttribute("TycoonPosId")
            if not self.posId then return end

            local bindersData = {
                {"PlayerState", self.player},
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

            self.SellProximityPrompt = ComposedKey.getFirstDescendant(self.FrontBlockAttach, {"SellProximityPrompt"})
            if not self.SellProximityPrompt then return end

            self.FeedProximityPrompt = ComposedKey.getFirstDescendant(self.FrontBlockAttach, {"FeedProximityPrompt"})
            if not self.FeedProximityPrompt then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableInTycoonC:Destroy()
    self._maid:Destroy()
end

return CollectableInTycoonC