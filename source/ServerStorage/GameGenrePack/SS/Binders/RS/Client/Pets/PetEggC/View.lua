local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})
local TableUtils = Mod:find({"Table", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local ClientSherlock = Mod:find({"Sherlocks", "Client"})
local Platforms = Mod:find({"Platforms", "Platforms"})
local Data = Mod:find({"Data", "Data"})
local PetsData = Data.Pets.Pets

local BoosterView = require(script.Parent.BoosterView)

local Assets = ReplicatedStorage.Assets
local Guis = Assets.Guis
local HeaderGui = Guis.Pets.PetEgg.Proto.Header
local PriceSurfaceGui = Guis.Pets.PetEgg.Proto.PriceSurface
local UIGui = Guis.Pets.PetEgg.Proto.UI

local player = Players.LocalPlayer
local binder = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerState"})
local playerState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binder, inst=player})
local PlayerGui  = player.PlayerGui

local View = {}
View.__index = View
View.className = "View"
View.TAG_NAME = View.className

function View.new(entity)
    local self = {
        _maid = Maid.new(),
        entity = entity,
        currencyType = entity.eggData.Price.CurrencyType,
    }
    setmetatable(self, View)

    if not self:getFields1() then return end
    self:setGuis(entity)
    if not self:getFields2() then return end
    self:setColors(entity)
    --self:setEggHeader(entity)
    self:setPrice(entity)
    self:setPets(entity)
    self:setButtons()
    self:handleChangeOfLuck(entity)
    self.boosterView = BoosterView.new(self)

    return self
end

function View:handleChangeOfLuck(entity)
    local currencyType = entity.eggData.Price.CurrencyType
    if currencyType == "Robux" then return end

    local function update(state)
        if state.LuckyPlayer then
            for petId, petOdds in pairs(entity.eggData.Pets.oddsStrLucky) do
                local petGui = self.petGrid[petId]
                local Odds = petGui:FindFirstChild("Odds", true)
                Odds.Text = petOdds
             end
        else
            for petId, petOdds in pairs(entity.eggData.Pets.oddsStr) do
                local petGui = self.petGrid[petId]
                local Odds = petGui:FindFirstChild("Odds", true)
                Odds.Text = petOdds
             end
        end
    end
    playerState:getEvent("Stores", "Boosts", "removeBoost"):Connect(function(state, action)
        update(state)
    end)
    playerState:getEvent("Stores", "Boosts", "addBoost"):Connect(function(state, action)
        update(state)
    end)
    update(playerState:get("Stores", "Boosts"))
end

function View:setButtons()
    local buttonKeys = {
        [Platforms.Desktop] = "PcThumb",
        [Platforms.Mobile] = "MobileThumb",
        [Platforms.Console] = "ConsoleThumb",
    }
    local platform = Platforms.getPlatform()
    for _, desc in ipairs(self.buttons:GetDescendants()) do
        if not desc:IsA("GuiButton") then continue end
        local btn = desc
        for _, child in ipairs(btn:GetChildren()) do
            if child:IsA("GuiObject") then
                child.Visible = false
            end
        end
        btn[buttonKeys[platform]].Visible = true
    end

    self.open1Gui.Visible = self.currencyType ~= "Event"
    self.open3Gui.Visible = (self.currencyType ~= "Robux" and self.currencyType ~= "Event")
    self.openAutoGui.Visible = (self.currencyType ~= "Robux" and self.currencyType ~= "Event")
end

function View:setGuis(entity)
    -- do
    --     local adornee = SharedSherlock:find({"EzRef", "Get"}, {refName="Egg", inst=entity.RootModel})
    --     self.headerGui = HeaderGui:Clone()
    --     self.headerGui.Adornee = adornee
    --     self.headerGui.Enabled = true
    --     self.headerGui.Parent = entity.GuisF
    -- end
    do
        self.priceSurfaceGui = PriceSurfaceGui:Clone()
        self.priceSurfaceGui.Adornee = self.PricePart
        self.priceSurfaceGui.Enabled = true
        self.priceSurfaceGui.Parent = entity.GuisF
    end

    do
        self.uiGui = UIGui:Clone()
        self.uiGui.Name = ("%sUI"):format(entity.RootModel.Name)
        self.uiGui.Adornee = self.PromptAttachment
        self.uiGui.Enabled = true
        self.uiGui.Root.Visible = false
        self.uiGui.Parent = PlayerGui
    end
end

function View:setColors(entity)
    local primaryColor = entity.eggData.ModelColors.PrimaryColor
    local secondaryColor = entity.eggData.ModelColors.SecondaryColor

    for _, desc in ipairs(entity.Model:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        if desc.Color == Color3.fromRGB(17, 17, 17) then
            desc.Color = primaryColor
        elseif desc.Color ==  Color3.fromRGB(248, 248, 248) then
            desc.Color = secondaryColor
        end
    end
end

function View:setEggHeader(entity)
    TableUtils.setInstance(self.headerGui.TextLabel, entity.eggData.prettyName)
end

function View:setPrice(entity)
    self.price = entity.eggData.Price.Price

    do
        if self.currencyType == "Robux" then
            self.priceSurfaceGui.Price.Text = self.price
            self.priceSurfaceGui.CurrencyImage.Visible = false
            self.priceSurfaceGui.Robux.Visible = true
        elseif self.currencyType == "Event" then
            self.priceSurfaceGui.CurrencyImage.Visible = false
            self.priceSurfaceGui.Robux.Visible = false
            self.priceSurfaceGui.Price.Text = self.price
        else
            self.priceSurfaceGui.Price.Text = NumberFormatter.numberToEng(self.price)
            self.priceSurfaceGui.Robux.Visible = false
            self.priceSurfaceGui.CurrencyImage.Visible = true
            self.priceSurfaceGui.CurrencyImage.Image = entity.eggData.Price.thumbnail
        end
    end

    do
        if self.currencyType == "Robux" then
            self.priceGui.Price.Text = self.price
            self.priceGui.CurrencyImage.Visible = false
            self.priceGui.Robux.Visible = true
            self.priceGui.Visible = true
        elseif self.currencyType == "Event" then
            self.priceGui.Price.Text = self.price
            self.priceGui.CurrencyImage.Visible = false
            self.priceGui.Robux.Visible = false
            self.priceGui.Parent.Parent.Visible = false
        else
            self.priceGui.Price.Text = NumberFormatter.numberToEng(self.price)
            self.priceGui.Robux.Visible = false
            self.priceGui.CurrencyImage.Visible = true
            self.priceGui.CurrencyImage.Image = entity.eggData.Price.thumbnail
            self.priceGui.Visible = true
        end
    end
end

function View:setPets(entity)
    self.petGrid = self.petGuiTemplate.Parent
    for petCId, petOdds in pairs(entity.eggData.Pets.oddsStr) do
        local petGui = self.petGuiTemplate:Clone()
        local petCData = PetsData.idData[petCId]
        petGui.Name = petCId

        petGui.PetImage.Image = petCData.thumbnail.Image

        petGui.Data.Odds.Text = petOdds
        petGui.Data.Rarity.Visible = false
        petGui.Data.Rarity.Text = ""
        -- petGui.Data.Rarity.Text = Data.Rarity.Rarity.ui[petCData.rarity].Text
        -- petGui.Data.Rarity.TextColor3 = Data.Rarity.Rarity.ui[petCData.rarity].color1

        -- This could use the sort layout algorithm
        petGui.LayoutOrder = entity.eggData.Pets.layoutOrder[petCId]


        petGui.Visible = true
        petGui.Parent = self.petGrid
    end
    self.petGuiTemplate:Destroy()
    -- Required to have loading on proximity
    ContentProvider:PreloadAsync(self.petGrid:GetChildren())
end

function View:handlePetDiscovery()
    local function update(state)
        for cId, _ in pairs(self.entity.eggData.Pets.odds) do
            if not state.Pets[cId] then continue end
            local petGui = self.petGrid:FindFirstChild(cId)
            petGui.PetImage.ImageColor3 = Color3.fromRGB(255, 255, 255)
        end
    end
    local conn = playerState:getEvent("Stores", "CIndex", "addToPetCIndex"):Connect(function(state, action)
        update(state)
    end)
    update(playerState:get("Stores", "CIndex"))
    return conn
end

local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function View:getFields1()
    return WaitFor.GetAsync({
        getter=function()
            self.Egg = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.entity.RootModel, refName="Egg"})
            if not self.Egg then return end

            self.PricePart = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.entity.RootModel, refName="PricePart"})
            if not self.PricePart then return end

            self.PromptAttachment = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.entity.RootModel, refName="PromptAttachment"})
            if not self.PromptAttachment then return end

            return true
        end,
        keepTrying=function()
            return self.entity.RootModel.Parent and self.entity.RootModel:HasTag(self.entity.TAG_NAME)
        end,
        cooldown=nil
    })
end

function View:getFields2()
    return WaitFor.GetAsync({
        getter=function()
            self.buttons = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.uiGui, refName="Buttons"})
            if not self.buttons then return end

            self.open1Gui = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.uiGui, refName="Open1Gui"})
            if not self.open1Gui then return end

            self.open3Gui = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.uiGui, refName="Open3Gui"})
            if not self.open3Gui then return end

            self.openAutoGui = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.uiGui, refName="OpenAutoGui"})
            if not self.openAutoGui then return end

            self.priceGui = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.uiGui, refName="Price"})
            if not self.priceGui then return end

            self.petGuiTemplate = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.uiGui, refName="PetTemplate"})
            if not self.petGuiTemplate then return end

            return true
        end,
        keepTrying=function()
            return self.entity.RootModel.Parent and self.entity.RootModel:HasTag(self.entity.TAG_NAME)
        end,
        cooldown=nil
    })
end

function View:Destroy()
    self._maid:Destroy()
end

return View