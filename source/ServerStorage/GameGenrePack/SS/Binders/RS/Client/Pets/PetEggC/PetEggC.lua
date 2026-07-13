local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local GpData = Data.GamePasses.GamePasses
local S = Data.Strings.Strings
local Shop = require(ReplicatedStorage.Shop.Shop)
local NotificationStreamSE = SharedSherlock:find({"Bindable", "async"}, {root=ReplicatedStorage, signal="NotificationStream"})

local RootF = script.Parent
local Hatcher = require(ComposedKey.getAsync(RootF, {"Hatcher"}))
local Proximity = require(ComposedKey.getAsync(RootF, {"Proximity"}))
local View = require(ComposedKey.getAsync(RootF, {"View"}))

local localPlayer = Players.LocalPlayer

local PetEggC = {}
PetEggC.__index = PetEggC
PetEggC.TAG_NAME = "PetEgg"
PetEggC.className = PetEggC.TAG_NAME

function PetEggC.new(RootModel)
    if not (RootModel:IsDescendantOf(workspace) or RootModel:GetAttribute("ForceBind")) then return end

	local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
	setmetatable(self, PetEggC)

    if not self:getFields() then return end

    self:preloadPets()

    self.view = View.new(self)
    self.proximity = Proximity.new(self)
    self.hatcher = Hatcher.new(self)

	return self
end

function PetEggC:preloadPets()
    local pets = {}
    for petCId in pairs(self.eggData.Pets.odds) do
        local Pet = Data.Pets.Pets.idData[petCId].Model
        table.insert(pets, Pet)
    end
    ContentProvider:PreloadAsync(pets)
end

function PetEggC:open1()
    local currencyType = self.eggData.Price.CurrencyType
    local quantity = 1
    if currencyType == "Event" then return end
    if currencyType ~= "Robux" then
        local price = self.eggData.Price.Price
        local totalPrice = quantity * price
        if not Shop.isRequestValid(localPlayer, currencyType, totalPrice) then
            --warn("Not enough currency to purchase egg.")
            return
        end
    end

    local sessionState = self.playerState:get("Session", "Pets")
    local current = sessionState.currents.st
    local total = current + quantity
    local limit = sessionState.limits.st
    local hasRoomForMorePets = total <= limit
    -- if RunService:IsStudio() then
    --     hasRoomForMorePets = true
    -- end
    if hasRoomForMorePets then
        if currencyType == "Robux" then
            local TryDeveloperPurchaseRE = ComposedKey.getEvent(ReplicatedStorage, "TryDeveloperPurchase")
            if not TryDeveloperPurchaseRE then return end
            TryDeveloperPurchaseRE:FireServer(self.eggData.DevProductId)
        else
            self.HatchEggRequestRE:FireServer("open1")
        end
    else
        local openBtnLikeEvent = SharedSherlock:find({"Bindable", "sync"}, {root=ReplicatedStorage, signal="PetStIsFull"})
        if not openBtnLikeEvent then
            NotificationStreamSE:Fire({
                Text = ("Pet Storage is Full!"),
            })
            return
        end
        openBtnLikeEvent:Fire(true)
    end
end

function PetEggC:open3()
    local currencyType = self.eggData.Price.CurrencyType
    if currencyType == "Event" then return end
    if currencyType == "Robux" then return end

    local gpState = self.playerState:get("Stores", "GamePasses")
    if not gpState.st[GpData.nameToData["Hatch3Eggs"]["id"]] then
        local PurchaseGpRE = ComposedKey.getEvent(ReplicatedStorage, "PurchaseGp")
        if not PurchaseGpRE then return end
        PurchaseGpRE:FireServer(GpData.nameToData["Hatch3Eggs"]["id"])
        return
    end

    local price = self.eggData.Price.Price
    local quantity = 3
    local totalPrice = quantity * price
    if not Shop.isRequestValid(localPlayer, currencyType, totalPrice) then
        --warn("Not enough currency to purchase egg.")
        return
    end

    local sessionState = self.playerState:get("Session", "Pets")
    local current = sessionState.currents.st
    local total = current + quantity
    local limit = sessionState.limits.st
    if total <= limit then
        self.HatchEggRequestRE:FireServer("open3")
    else
        local openBtnLikeEvent = SharedSherlock:find({"Bindable", "sync"}, {root=ReplicatedStorage, signal="PetStIsFull"})
        if not openBtnLikeEvent then
            NotificationStreamSE:Fire({
                Text = ("Pet Storage is Full!"),
            })
            return
        end
        openBtnLikeEvent:Fire(true)
    end
end

local Bach = Mod:find({"Bach", "Bach"})
function PetEggC:openAuto()
    if not RunService:IsStudio() then
        -- local isPlayerInGroup = self.playerState:get("Session", "Group").isInGroup
        -- if not isPlayerInGroup then
        --     Bach:play("Denied", Bach.SoundTypes.SfxGui)
        --     local openBtnLikeEvent = SharedSherlock:find({"Bindable", "sync"}, {root=ReplicatedStorage, signal="AutoHatchBtn"})
        --     if not openBtnLikeEvent then return end
        --     openBtnLikeEvent:Fire(true)
        --     return
        -- end
        local gpState = self.playerState:get("Stores", "GamePasses")

        if not gpState.st[GpData.nameToData["AutoHatchPegEgg"]["id"]] then
            local PurchaseGpRE = ComposedKey.getEvent(ReplicatedStorage, "PurchaseGp")
            if not PurchaseGpRE then return end
            PurchaseGpRE:FireServer(Data.GamePasses.GamePasses.nameToData[S.AutoHatchPegEgg].id)
            return
        end
    end

    local currencyType = self.eggData.Price.CurrencyType
    if currencyType == "Event" then return end
    if currencyType == "Robux" then return end
    local price = self.eggData.Price.Price
    local gpState = self.playerState:get("Stores", "GamePasses")
    local quantity = 1

    if gpState.st[GpData.nameToData["Hatch3Eggs"]["id"]] then
        quantity = 3
    end

    local totalPrice = quantity * price
    if not Shop.isRequestValid(localPlayer, currencyType, totalPrice) then
        --warn("Not enough currency to purchase egg.")
        return
    end

    local sessionState = self.playerState:get("Session", "Pets")
    local current = sessionState.currents.st
    local total = current + quantity
    local limit = sessionState.limits.st
    -- qty is 1 or 3. The problem is sessionState.currents.st or sessionState.limits.st
    if total <= limit then
        self.HatchEggRequestRE:FireServer("auto")
    else
        local openBtnLikeEvent = SharedSherlock:find({"Bindable", "sync"}, {root=ReplicatedStorage, signal="PetStIsFull"})
        if not openBtnLikeEvent then
            NotificationStreamSE:Fire({
                Text = ("Pet Storage is Full!"),
            })
            return
        end
        openBtnLikeEvent:Fire(true)

    end
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PetEggC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.Model = ComposedKey.getFirstDescendant(self.RootModel, {"Model"})
            if not self.Model then return end

            self.Egg = ComposedKey.getFirstDescendant(self.Model, {"Egg"})
            if not self.Egg then return end

            self.References = ComposedKey.getFirstDescendant(self.RootModel, {"References"})
            if not self.References then return end

            self.eggId = self.RootModel:GetAttribute("eggId")
            if not self.eggId then return end

            self.eggData = Data.Pets.PetsEggs[self.eggId]

            self.GuisF = ComposedKey.getFirstDescendant(self.RootModel, {"PetEgg", "Guis"})
            if not self.GuisF then return end

            local bindersData = {
                {"PlayerState", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end
            local remotes = {
                "HatchEggRequest",
            }
            local root = self.RootModel
            if not BinderUtils.addRemotesToTable(self, root, remotes) then return end
            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent and self.RootModel:HasTag(PetEggC.TAG_NAME)
        end,
        cooldown=nil
    })
end

function PetEggC:Destroy()
    self._maid:Destroy()
end

return PetEggC