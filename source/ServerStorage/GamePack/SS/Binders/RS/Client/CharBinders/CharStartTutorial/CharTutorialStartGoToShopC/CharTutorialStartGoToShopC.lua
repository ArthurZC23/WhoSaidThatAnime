local CollectionService = game:GetService("CollectionService")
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
local BigBen = Mod:find({"Cronos", "BigBen"})
local TableUtils = Mod:find({"Table", "Utils"})

local localPlayer = Players.LocalPlayer

local function setAttributes()

end
setAttributes()

local CharTutorialStartGoToShopC = {}
CharTutorialStartGoToShopC.__index = CharTutorialStartGoToShopC
CharTutorialStartGoToShopC.className = "CharTutorialStartGoToShop"
CharTutorialStartGoToShopC.TAG_NAME = CharTutorialStartGoToShopC.className

function CharTutorialStartGoToShopC.new(char)
    local isLocalChar, player = CharUtils.isLocalChar(char)
    if not isLocalChar then return end

    local self = {
        player = player,
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharTutorialStartGoToShopC)

    if not self:getFields() then return end
    self:setBeam()
    self:setGui()
    self:handleOpenShop()

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function CharTutorialStartGoToShopC:setBeam()

    self.Beam = self._maid:Add2(GaiaShared.clone(ReplicatedStorage.Assets.Beams.DirectionBeam, {
        Attachment0 = self.SRefAttachShopUpgradesTutorial,
        Attachment1 = self.rootAttach,
        Parent = self.charParts.hrp,
    }))
end

function CharTutorialStartGoToShopC:setGui()
    self._maid:Add2(function()
        self.view:close()
    end)
    self.view:open({
        textBottom = "Go to Upgrade Shop!",
    })
end

function CharTutorialStartGoToShopC:handleOpenShop()
    local function update(state)
        local RequestTutorialNextStepRE = ComposedKey.getEvent(localPlayer, "RequestTutorialNextStep")
        if not RequestTutorialNextStepRE then return end
        local tutorialId = "1"
        local tutorialStep = "1"
        RequestTutorialNextStepRE:FireServer(tutorialId, tutorialStep)
    end
    self._maid:Add2(self.viewShopMoney_1.OpenShopMoney_1SE:Connect(update))
end

function CharTutorialStartGoToShopC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()

            self.rootAttach = ComposedKey.getFirstDescendant(self.char, {"HumanoidRootPart", "RootAttachment"})
            if not self.rootAttach then return end

            self.SRefAttachShopUpgradesTutorial = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace.Map.Worlds["1"], refName="SRefAttachShopUpgradesTutorial"})
            if not self.SRefAttachShopUpgradesTutorial then return end

            local bindersData = {
                {"PlayerState", self.player},
                {"CharState", self.char},
                {"CharParts", self.char},
                {"PlayerGuis", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            self.controller = self.playerGuis.controllers["TutorialsController"]
            if not self.controller then return end
            self.view = self.controller.view
            if not self.view then return end

            self.controllerShopMoney_1 = self.playerGuis.controllers["ShopMoney_1Controller"]
            if not self.controllerShopMoney_1 then return end
            self.viewShopMoney_1 = self.controllerShopMoney_1.view
            if not self.viewShopMoney_1 then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=1
    })
    return ok
end

function CharTutorialStartGoToShopC:Destroy()
    self._maid:Destroy()
end

return CharTutorialStartGoToShopC