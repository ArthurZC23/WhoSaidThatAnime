local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Promise = Mod:find({"Promise", "Promise"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local ButtonsUx = require(ReplicatedStorage.Ux.Buttons)
local GuiClasses = Mod:find({"Gui", "GuiClasses"})
local GridLayout = require(GuiClasses.Layout.Grid.Grid)
local AssetsUtils = Mod:find({"Assets", "Shared", "Utils"})

local localPlayer = Players.LocalPlayer
local ClientSherlock = Mod:find({"Sherlocks", "Client"})
local pageManager = ClientSherlock:find({"PageManager", "FrontPage"})

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")
local GuiFrame = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="GuiFrame"})
local WarningText = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="WarningText"})
local RewardProto = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="RewardProto"})
local RewardsContainer = RewardProto.Parent
RewardProto.Parent = nil
local CurrentMoneyProgressionBar = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="CurrentMoneyProgressionBar"})
local CurrentMoneyProgressionText = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="CurrentMoneyProgressionText"})
local CollectableProto = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="CollectableProto"})
local CollectablesContainer = CollectableProto.Parent
CollectableProto.Parent = nil
local RebirthButton = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="RebirthButton"})
local RebirthFrame = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="RebirthFrame"})
local NoMoreRebirthFrame = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="NoMoreRebirthFrame"})

local View = {}
View.__index = View
View.className = "RebirthView"
View.TAG_NAME = View.className

local function setAttributes()
    script:SetAttribute("VipColor", Color3.fromRGB(170, 170, 0))
end
setAttributes()

function View.new(controller)
    local self = {
        _maid = Maid.new(),
        controller = controller,
    }
    setmetatable(self, View)
    if not self:getFields() then return end

    return self
end

function View:setWarningText()
    local maid = Maid.new()
    WarningText.Text = ("Rebirth makes you lose all Money, Tools and %s in exchange for prizes!"):format(Data.Collectables.Collectables.viewName)
    return maid
end

function View:setPrizes(rebirthData)
    local maid = Maid.new()

    for i, rData in ipairs(rebirthData.rewardsUi) do
        local _gui = maid:Add2(RewardProto:Clone())
        _gui.Name = tostring(i)
        _gui.TextLabel_1.Text = rData.text1
        _gui.TextLabel_2.Text = rData.text2
        _gui.Visible = true
        _gui.LayoutOrder = i
        _gui.Parent = RewardsContainer
    end

    return maid
end

local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})
function View:setMoneyRequirement(rebirthData)
    local maid = Maid.new()

    local playerState = self.controller.playerState

    local function update(state)
        if self._maid.isDestroyed then return end
        local price = rebirthData.price.Money_1.value
        local cur = math.min(state.current, price)
        local percentage = cur / price
        CurrentMoneyProgressionText.Text = ("$ %s / $ %s"):format(NumberFormatter.numberToEng(cur), NumberFormatter.numberToEng(price))
        CurrentMoneyProgressionBar.Size = UDim2.fromScale(percentage, 1)
    end
    self._maid:Add2(playerState:getEvent(S.Stores, "Money_1", "Update"):Connect(update))
    local state = playerState:get(S.Stores, "Money_1")
    update(state)

    return maid
end


function View:setCollectablesRequirement(rebirthData)
    local maid = Maid.new()

    for _, collectableId in ipairs(rebirthData.price.collectables) do
        local _gui = maid:Add2(CollectableProto:Clone())
        local collectableData = Data.Collectables.Collectables.idData[collectableId]
        local Vpf = _gui.Vpf
        Vpf.CollectableName.Text = collectableData.viewName
        AssetsUtils.setModel(Vpf, "Collectable", {
            id = collectableId,
            cameraProps = collectableData.ui.vpf,
        })
        _gui.Name = collectableId
        _gui.Visible = true
        _gui.Parent = CollectablesContainer
    end

    return maid
end

function View:setRebirthButton()
    local maid = Maid.new()

    maid:Add2(RebirthButton.Activated:Connect(function()
        local RequestRebirthRE = ComposedKey.getEvent(localPlayer, "RequestRebirth")
        if not RequestRebirthRE then return end
        RequestRebirthRE:FireServer()
    end))

    return maid
end

local ViewUtils = Mod:find({"Gui", "ViewUtils"})
function View:open()
    local maid = self._maid:Add2(Maid.new(), "Open")
    maid:Add2(function()
        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true)
        pageManager:close(GuiFrame, false)
    end)
    local playerState = self.controller.playerState

    local currentRebirth = playerState:get(S.Stores, "Rebirth").cur
    local nextRebirth = tostring(currentRebirth + 1)
    local rebirthData = Data.Rebirth.Rebirth.idData[nextRebirth]
    if rebirthData then
        RebirthFrame.Visible = true
        NoMoreRebirthFrame.Visible = false
        -- maid:Add(self:setWarningText())
        maid:Add(self:setPrizes(rebirthData))
        maid:Add(self:setMoneyRequirement(rebirthData))
        -- maid:Add(self:setCollectablesRequirement(rebirthData))
        maid:Add(self:setRebirthButton())
    else
        RebirthFrame.Visible = false
        NoMoreRebirthFrame.Visible = true
    end

    local function update()
        if maid.isDestroyed then return end
        self:close()
    end
    maid:Add2(playerState:getEvent(S.Stores, "Rebirth", "add"):Connect(update))

    StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
    maid:Add2(ViewUtils.open(self, GuiFrame, pageManager))
end

function View:close()
    ViewUtils.close(self)
end

function View:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            return true
        end,
        keepTrying=function()
            return gui.Parent
        end,
        cooldown=1
    })
    return ok
end

function View:Destroy()
    self._maid:Destroy()
end

return View