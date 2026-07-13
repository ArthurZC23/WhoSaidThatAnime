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
local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})

local function setAttributes()

end
setAttributes()

local CollectableTyconGuiS = {}
CollectableTyconGuiS.__index = CollectableTyconGuiS
CollectableTyconGuiS.className = "CollectableTyconGui"
CollectableTyconGuiS.TAG_NAME = CollectableTyconGuiS.className

function CollectableTyconGuiS.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableTyconGuiS)

    if not self:getFields() then return end
    self:addGuiSurface()
    self:updateMutators()

    return self
end

function CollectableTyconGuiS:updateMutators()
    local function update()
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateMutators")
        local mName = ""
        local mutators = self.MutatorsF:GetAttributes()
        for mutator in pairs(mutators) do
            local MutatorData = Data.Collectables.Collectables.mutatorsUi[mutator]
            local newMName = MutatorData.Text
            if mName == "" then
                mName = newMName
            else
                mName = ("%s %s"):format(mName, newMName)
            end
        end
        local age = self.playerState:get(S.Stores, "Collectables").st[self.posId].age
        local value = self.collectableUtils:getFinalMoneySourceRate(self.playerState, self.id, mutators, age)
        self.CollectableDataGui.MoneyRate.Text = ("$%s/s"):format(NumberFormatter.numberToEng(value))
        self.MutatorsText.Text = mName
    end
    self._maid:Add(self.MutatorsF.AttributeChanged:Connect(update))
    update()
end

function CollectableTyconGuiS:addGuiSurface()
    local collectablesData = Data.Collectables.Collectables
    local collectableData = collectablesData.idData[self.id]
    TableUtils.setInstance(self.CollectableDataGui.Rarity, collectablesData.rarityOddsUi[collectableData.rarity])
    self.CollectableDataGui.Price.Text = ("$%s"):format(collectableData.price.value)
    self.CollectableDataGui.Price.Visible = false
    self.MutatorsText = self.CollectableDataGui.Mutators
    self.CollectableDataGui.AlwaysOnTop = true
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableTyconGuiS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local Devices = ReplicatedStorage.Devices
            self.collectableUtils = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CollectableUtils", inst = Devices.CollectableUtils})
            if not self.collectableUtils then return end

            self.id = self.RootModel:GetAttribute("CollectableId")
            if not self.id then return end

            self.posId = self.RootModel:GetAttribute("TycoonPosId")
            if not self.posId then return end

            local playerId =  self.RootModel:GetAttribute("playerId")
            if not playerId then return end

            self.player = Players:GetPlayerByUserId(playerId)
            if not self.player then return end

            local bindersData = {
                {"PlayerState", self.player},
                {"PlayerTime", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            local baseState = self.playerState:get(S.Session, "Bases")
            self.baseId = baseState.base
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

            -- self.CollectableDataGui = SharedSherlock:find({"EzRef", "GetSync"}, {inst=CollectableF, refName="CollectableDataGui"})
            -- if not self.CollectableDataGui then return end

            self.MutatorsF = ComposedKey.getFirstDescendant(self.RootModel, {"Attributes", "Mutators"})
            if not self.MutatorsF then return end

            self.hrp = ComposedKey.getFirstDescendant(self.RootModel, {"HumanoidRootPart"})
            if not self.hrp then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableTyconGuiS:Destroy()
    self._maid:Destroy()
end

return CollectableTyconGuiS