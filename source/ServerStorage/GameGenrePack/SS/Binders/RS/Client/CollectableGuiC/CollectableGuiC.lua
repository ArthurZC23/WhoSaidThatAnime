local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})

local localPlayer = Players.LocalPlayer

local function setAttributes()

end
setAttributes()

local CollectableForSaleGuiC = {}
CollectableForSaleGuiC.__index = CollectableForSaleGuiC
CollectableForSaleGuiC.className = "CollectableForSaleGui"
CollectableForSaleGuiC.TAG_NAME = CollectableForSaleGuiC.className

function CollectableForSaleGuiC.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableForSaleGuiC)

    if not self:getFields() then return end
    self:addGuiBillboard()
    self:updateMutators()
    self:handleLifespawnTimer()

    return self
end

local BigBen = Mod:find({"Cronos", "BigBen"})
local TimeFormatter = Mod:find({"Formatters", "TimeFormatter"})
local Cronos = Mod:find({"Cronos", "Cronos"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
function CollectableForSaleGuiC:handleLifespawnTimer()
    local t1 = self.t1
    local Timer = self.billboard.Timer

    self.proxPrompt = self._maid:Add2(GaiaShared.create("ProximityPrompt", {
        Parent = self.Pp,
        ClickablePrompt = true,
        Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
        GamepadKeyCode = Enum.KeyCode.ButtonX,
        KeyboardKeyCode = Enum.KeyCode.E,
        MaxActivationDistance = 20,
        ActionText = "Buy!",
        HoldDuration = 0.25,
        RequiresLineOfSight = false,
    }))

    self._maid:Add2(self.proxPrompt.Triggered:Connect(function()
        local BuyCollectableRE = ComposedKey.getEvent(self.RootModel, "BuyCollectable")
        if not BuyCollectableRE then return end
        BuyCollectableRE:FireServer()
    end))

    self._maid:Add2(self.proxPrompt.PromptHidden:Connect(function()
        self._maid:Remove("PromptShown")
    end))

    self._maid:Add2(self.proxPrompt.PromptShown:Connect(function()
        local maid = self._maid:Add2(Maid.new(), "PromptShown")
        self.billboard.Enabled = true
        maid:Add2(function()
            self.billboard.Enabled = false
        end)
        maid:Add(BigBen.every(1, "Heartbeat", "time_", true):Connect(function()
            local timeLeft = math.max(t1 - Cronos:getTime(), 0)
            Timer.Text = ("%s"):format(TimeFormatter.formatSecondsToMMSS(timeLeft))
        end))
    end))
end

function CollectableForSaleGuiC:updateMutators()
    local function update()
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateMutators")
        local mName = ""
        local mutators = self.MutatorsF:GetAttributes()
        local collectableUiData = Data.Collectables.CollectablesUi.idData[self.id]
        for mutator in pairs(mutators) do
            local MutatorData = Data.Collectables.Mutators.nameData[mutator]
            local newMName = MutatorData.viewName
            if mName == "" then
                mName = newMName
            else
                mName = ("%s %s"):format(mName, newMName)
            end
            mName = ("%s %s"):format(collectableUiData.viewName, newMName)
        end
        local value = self.collectableUtils:getFinalMoneySourceRate(self.playerState, self.id, mutators)
        -- self.billboard.MoneyRate.Text = ("$%s/s (When Adult)"):format(NumberFormatter.numberToEng(value))
        -- self.MutatorsText.Text = mName
        self.billboard.CollectableName.Text = mName
    end
    self._maid:Add(self.RootModel.AttributeChanged:Connect(update))
    update()
end

function CollectableForSaleGuiC:addGuiBillboard()
    local collectableData = Data.Collectables.Collectables.idData[self.id]
    local collectableUiData = Data.Collectables.CollectablesUi.idData[self.id]
    self.billboard = ReplicatedStorage.Assets.Guis.CollectableData:Clone()
    self.billboard.MaxDistance = 160
    self.billboard.Enabled = false
    self.billboard.CollectableName.Text = collectableUiData.viewName
    -- TableUtils.setInstance(self.billboard.Rarity, CollectablesData.rarityOddsUi[collectableData.rarity])
    -- self.billboard.MoneyRate.Text = ("$%s/s"):format(collectableData.moneySource.minRate)
    self.billboard.Price.Text = ("$%s"):format(NumberFormatter.numberToEng(collectableData.price.value))
    self.billboard.Adornee = self.Pp
    self.billboard.Parent = self.Pp
    self.MutatorsText = self.billboard.Mutators
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableForSaleGuiC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local Devices = ReplicatedStorage.Devices
            self.collectableUtils = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CollectableUtils", inst = Devices.CollectableUtils})
            if not self.collectableUtils then return end

            self.id = self.RootModel:GetAttribute("CollectableId")
            if not self.id then return end

            self.t1 = self.RootModel:GetAttribute("lifespawnT1")
            if not self.t1 then return end

            local bindersData = {
                {"PlayerState", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            self.MutatorsF = ComposedKey.getFirstDescendant(self.RootModel, {"Attributes", "Mutators"})
            if not self.MutatorsF then return end

            self.Pp = self.RootModel.PrimaryPart
            if not self.Pp then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableForSaleGuiC:Destroy()
    self._maid:Destroy()
end

return CollectableForSaleGuiC