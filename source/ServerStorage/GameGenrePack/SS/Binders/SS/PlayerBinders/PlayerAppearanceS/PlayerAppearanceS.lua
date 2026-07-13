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

local PlayerAppearanceS = {}
PlayerAppearanceS.__index = PlayerAppearanceS
PlayerAppearanceS.className = "PlayerAppearance"
PlayerAppearanceS.TAG_NAME = PlayerAppearanceS.className

function PlayerAppearanceS.new(player)
    local self = {
        player = player,
        _maid = Maid.new(),
    }
    setmetatable(self, PlayerAppearanceS)

    if not self:getFields() then return end
    self:createRemotes()
    self:setPlayerNetwork()
    self:handleMorph()
    self:purchaseMorph()

    return self
end

function PlayerAppearanceS:purchaseMorph()
    self.network:Connect(self.PurchaseMorphRE.OnServerEvent, function(player, morphId)
        local appState = self.playerState:get(S.Stores, "App")
        if appState.m.st[morphId] then return end

        local data = Data.Appearance.Morphs.Morphs.idData[morphId]
        if not data then return end

        local price = data.rewards.shop.price
        local moneyType = data.rewards.shop.moneyType

        local moneyState = self.playerState:get(S.Stores, moneyType)
        if moneyState.current < price then
            return
        end

        do
            local action = {
                name = "addMorph",
                id = morphId,
            }
            self.playerState:set(S.Stores, "App", action)
        end
        do
            local action = {
                name = "Decrement",
                value = price,
                ux = true,
            }
            self.playerState:set(S.Stores, moneyType, action)
        end
    end)
end

function PlayerAppearanceS:handleMorph()
    local function update(state)
        local char = self.player.Character
        if not (char and char.Parent) then return end
        local charHades = SharedSherlock:find({"Binders", "getInstObj"}, {inst=char, tag="CharHades"})
        if not charHades then
            -- warn(("Hades was not found for %s."):format(self.player.Name))
            return
        end
        charHades.KillSignalSE:Fire("Morph")
    end
    self._maid:Add(self.playerState:getEvent(S.Session, "App", "setMorph"):Connect(update))

    self.network:Connect(self.ChangeMorphRE.OnServerEvent, function(player, morphId)
        if not self:hasMorph(morphId) then return end
        self:morph(morphId)
    end)
end

function PlayerAppearanceS:morph(morphId)
    local action = {
        name = "setMorph",
        value = morphId,
    }
    self.playerState:set(S.Session, "App", action)
end

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
function PlayerAppearanceS:hasMorph(morphId)
    if morphId == "0" then return true end

    local morphData = Data.Appearance.Morphs.Morphs.idData[morphId]
    if not morphData then return end
    if morphData.rewards.shop._type == "free" then return true end

    if morphData.rewards.shop._type == "Group" then
        local isInGroup = self.player:GetAttribute("isInGroup")
        if isInGroup then
            return true
        else
            NotificationStreamRE:FireClient(self.player, {
                Text = ("Like game & join group to get Morph! Need to rejoin."),
            })
            return
        end
    end

    local appState = self.playerState:get(S.Stores, "App")
    if not appState.m.st[morphId] then
        return
    end

    return true
end

function PlayerAppearanceS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {
            "ChangeMorph", "PurchaseMorph",
        },
        functions = {},
    }))
end

function PlayerAppearanceS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

function PlayerAppearanceS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
                {"PlayerCharacterSpawner", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
    })
    return ok
end

function PlayerAppearanceS:Destroy()
    self._maid:Destroy()
end

return PlayerAppearanceS