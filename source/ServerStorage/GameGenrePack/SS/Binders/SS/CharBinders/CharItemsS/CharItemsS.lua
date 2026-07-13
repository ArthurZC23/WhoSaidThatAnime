local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local TableUtils = Mod:find({"Table", "Utils"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local CharItemsS = {}
CharItemsS.__index = CharItemsS
CharItemsS.className = "CharItems"
CharItemsS.TAG_NAME = CharItemsS.className

function CharItemsS.new(char)
    local self = {
        _maid = Maid.new(),
        char = char,
        currentItems = {},
        Tools = {},
    }
    setmetatable(self, CharItemsS)

    if not self:getFields() then return end

    self:createRemotes()
    self:setPlayerNetwork()
    self:handleBackpack()
    self:handleBuyItem()

    return self
end

function CharItemsS:handleBackpack()
    local function removeItem(state, action)
        if self._maid.isDestroyed then return end
        local itemId = action.id
        if state.st[itemId] > 0 then return end
        self._maid:Remove(("Item%s"):format(itemId))
    end
    local function addItem(state, action)
        if self._maid.isDestroyed then return end
        local itemId = action.id
        if self.currentItems[itemId] then return end
        local maid = self._maid:Add2(Maid.new(), ("Item%s"):format(itemId))
        maid:Add2(function()
            self.currentItems[itemId] = nil
        end)
        self.currentItems[itemId] = true
        local itemData = Data.Items.Items.idData[itemId]
        local toolName = itemData.toolName
        local Tool = maid:Add2(itemData.Tool:Clone())
        local qty = state.st[itemId]
        if qty > 1 then
            Tool.Name = ("%s (x%s)"):format(toolName, qty)
        else
            Tool.Name = ("%s"):format(toolName, qty)
        end
        Tool:AddTag("Tool")
        Tool:AddTag("Item")
        for i, tag in ipairs(itemData.tags) do
            Tool:AddTag(tag)
        end
        Tool.Parent = self.Backpack
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Items", "remove"):Connect(removeItem))
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Items", "add"):Connect(addItem))
    local state = self.playerState:get(S.Stores, "Items")
    for id, count in pairs(state.st) do
        addItem(state, {id = id})
    end
end


function CharItemsS:handleBuyItem()
    self.network:Connect(self.BuyItemRE.OnServerEvent, function(player, itemId)
        local itemData = Data.Items.Items.idData[itemId]
        if not itemData then return end
        local rewardData = itemData.reward
        if rewardData._type == "Money" then
            local current = self.playerState:get(S.Stores, rewardData.moneyType).current
            if current < rewardData.price then
                local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
                NotificationStreamRE:FireClient(player, {
                    Text = ("Not enough money!"),
                })
                return
            end
            do
                local action = {
                    name = "Decrement",
                    value = rewardData.price,
                    ux = true,
                }
                self.playerState:set(S.Stores, rewardData.moneyType, action)
            end
            do
                local action = {
                    name = "add",
                    id = itemId,
                    value = 1,
                }
                self.playerState:set(S.Stores, "Items", action)
            end
        end
    end)
end

function CharItemsS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.char, {
        events = {"BuyItem",},
        functions = {},
    }))
end

function CharItemsS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

function CharItemsS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            self.player = Players:GetPlayerFromCharacter(self.char)
            if not self.player then return nil, "Player" end

            self.Backpack = ComposedKey.getFirstDescendant(self.player, {"Backpack"})
            if not self.Backpack then return nil, "Backpack" end

            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
    })
    return ok
end

function CharItemsS:Destroy()
    self._maid:Destroy()
end

return CharItemsS