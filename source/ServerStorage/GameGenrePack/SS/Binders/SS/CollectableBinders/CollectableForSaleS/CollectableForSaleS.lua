local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local TableUtils = Mod:find({"Table", "Utils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local CFrameUtils = Mod:find({"Mosby", "CFrameUtils"})
local Promise = Mod:find({"Promise", "Promise"})
local BigBen = Mod:find({"Cronos", "BigBen"})

local function setAttributes()

end
setAttributes()

local CollectableForSaleS = {}
CollectableForSaleS.__index = CollectableForSaleS
CollectableForSaleS.className = "CollectableForSale"
CollectableForSaleS.TAG_NAME = CollectableForSaleS.className

local Cronos = Mod:find({"Cronos", "Cronos"})
function CollectableForSaleS.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableForSaleS)

    if not self:getFields() then return end
    self:createRemotes()
    self:handleSaleRequest()

    local t0 = Cronos:getTime()
    -- self._maid:Add2(Promise.delay(self.t1 - t0):andThen(function()
    --     self.RootModel:Destroy()
    -- end))
    Debris:AddItem(self.RootModel, self.t1 - t0)

    return self
end

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
function CollectableForSaleS:handleSaleRequest()
    self._maid:Add2(self.BuyCollectableRE.OnServerEvent:Connect(
        function(player)
            if self.sold then return end

            local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = player})
            if not playerState then return end

            local char = player.Character
            if not (char and char.Parent) then return end
            local charState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharState", inst = char})
            if not charState then return end

            local hasSpace = self.collectableUtils:playerHasCollectableSpaceInTycoon(playerState)
            if not hasSpace then return end

            local collectableData = Data.Collectables.Collectables.idData[self.id]
            local priceData = collectableData.price
            local moneyState = playerState:get(S.Stores, priceData.moneyType)
            local current = moneyState.current
            if current < priceData.value then
                NotificationStreamRE:FireClient(player, {
                    Text = ("Not enough money!"),
                })
                return
            end

            self.sold = true

            do
                local action = {
                    name = "Decrement",
                    value = priceData.value,
                    -- ux = true,
                }
                playerState:set(S.Stores, priceData.moneyType, action)
            end

            local MutatorsF = GaiaShared.getAttributeScope(self.RootModel, "Mutators")
            local mutators = {}
            for mutator in pairs(MutatorsF:GetAttributes()) do
                mutators[mutator] = true
            end
            do
                local action = {
                    name = "startGrab",
                    aId = self.id,
                    mutators = mutators,
                }
                charState:set(S.Session, "Collectables", action)
            end

            do
                local action = {
                    name = "playSfx",
                    sfx = "PickUp",
                }
                playerState:set(S.Session, "Ux", action)
            end

            self.RootModel:Destroy()
        end
    ), "BuyRequest")
end

function CollectableForSaleS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.RootModel, {
        events = {"BuyCollectable"},
        functions = {},
    }))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableForSaleS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local Devices = ReplicatedStorage.Devices
            self.collectableUtils = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CollectableUtils", inst = Devices.CollectableUtils})
            if not self.collectableUtils then return end

            self.id = self.RootModel:GetAttribute("CollectableId")
            if not self.id then return end

            self.Pp = self.RootModel.PrimaryPart
            if not self.Pp then return end

            self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            if not self.TycoonArea then return end

            self.BasesF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="Bases"})
            if not self.BasesF then return end
            self.BasesF = self.BasesF:FindFirstChild("Bases")
            if not self.BasesF then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            self.MutatorsF = ComposedKey.getFirstDescendant(self.RootModel, {"Attributes", "Mutators"})
            if not self.MutatorsF then return end

            self.t1 = self.RootModel:GetAttribute("lifespawnT1")
            if not self.t1 then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableForSaleS:Destroy()
    self._maid:Destroy()
end

return CollectableForSaleS