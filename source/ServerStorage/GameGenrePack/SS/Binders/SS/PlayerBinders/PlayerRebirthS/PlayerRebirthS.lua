warn("When I eq the tool I went to air. Weld problem")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Cronos = Mod:find({"Cronos", "Cronos"})
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local TableUtils = Mod:find({"Table", "Utils"})

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local function setAttributes()

end
setAttributes()

local PlayerRebirthS = {}
PlayerRebirthS.__index = PlayerRebirthS
PlayerRebirthS.className = "PlayerRebirth"
PlayerRebirthS.TAG_NAME = PlayerRebirthS.className

function PlayerRebirthS.new(player)
    local self = {
        player = player,
        _maid = Maid.new(),
    }
    setmetatable(self, PlayerRebirthS)

    if not self:getFields() then return end
    self:setPlayerNetwork()
    self:createRemotes()
    self:handleRequestRebirth()
    self:handleRebirthUpgrade()

    return self
end

function PlayerRebirthS:handleRebirthUpgrade()
    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateRebirthUpgrade")
        local currentRebirth = state.cur
        if currentRebirth == 0 then return end

        local petStorage = Data.Pets.PetDefaultsValues.limits.st
        for i = 1, currentRebirth do
            local rebirthData = Data.Rebirth.Rebirth.idData[tostring(i)]
            petStorage += rebirthData.cumulativeRewards.petStorage
            do
                local action = {
                    name = "setStashLimit",
                    value = petStorage,
                }
                self.playerState:set(S.Session, "Pets", action)
            end
        end

        --local rebData = Data.Rebirth.Rebirth.idData[tostring(currentRebirth)]
        -- local totalMultiplier = rebData.rewards.multiplier

        -- local MultipliersData = Data.Hamilton.Multipliers
        -- local action = {
        --     name = "updateMultiplier",
        --     value = totalMultiplier,
        --     multiplier = MultipliersData.names[S.Rebirth]
        -- }
        -- self.playerState:set("Session", "Multipliers", action)

    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Rebirth", "add"):Connect(update))
    local state = self.playerState:get(S.Stores, "Rebirth")
    update(state)
end

function PlayerRebirthS:_playerHasCollectables(collectablesState, rebirthCollectablePrice)
    local playerCollectables = {}
    for _, data  in pairs(collectablesState.st) do
        playerCollectables[data.assetId] = true
    end
    for _, collectableId in ipairs(rebirthCollectablePrice) do
        if not playerCollectables[collectableId] then
            return false
        end
    end
    return true
end

function PlayerRebirthS:handleRequestRebirth()
    self.network:Connect(self.RequestRebirthRE.OnServerEvent, function(player)
        local rebirthState = self.playerState:get("Stores", "Rebirth")
        local currentRebirth = rebirthState.cur
        local nextRebirth = tostring(currentRebirth + 1)
        local rebirthData = Data.Rebirth.Rebirth.idData[nextRebirth]
        local moneyType = S.Money_1
        local rebirthMoneyPrice = rebirthData.price[moneyType].value
        local moneyState = self.playerState:get("Stores", moneyType)
        local currentMoney = moneyState.current
        local moneyData = Data.Money.Money[S.Money_1]

        if currentMoney < rebirthMoneyPrice then
            NotificationStreamRE:FireClient(player, {
                Text = ("Not enough %s for rebirth!"):format(moneyData.prettyName),
            })
            return
        end

        for _, _moneyType in ipairs({"Money_1", "Money_2"}) do
            do
                local action = {
                    name = "Decrement",
                    value = self.playerState:get(S.Stores, _moneyType).current,
                }
                self.playerState:set(S.Stores, _moneyType, action)
            end
        end

        for _, upgrade in ipairs({"Speed", "Health", "MapRewardMoney_1"}) do
            do
                local action = {
                    name = ("set%s"):format(upgrade),
                    value = Data.Upgrades.Upgrades.upgrades[upgrade].baseValue,
                }
                self.playerState:set(S.Stores, "Upgrades", action)
            end
        end

        do
            local action = {
                name = "add",
                value = 1,
            }
            self.playerState:set(S.Stores, S.Rebirth, action)
        end

        do
            local ScoresData = Data.Scores.Scores
            local action = {
                name = "increment",
                scoreType = ScoresData.scoreTypes.Rebirth,
                timeType = ScoresData.timeTypes.allTime,
                value = 1
            }
            self.playerState:set(S.Stores, "Scores", action)
        end

        do
            local action = {
                name = "playSfx",
                sfx = "ChaChing",
            }
            self.playerState:set(S.Session, "Ux", action)
        end
    end)
end

function PlayerRebirthS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {"RequestRebirth"},
        functions = {},
    }))
end

function PlayerRebirthS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PlayerRebirthS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=nil
    })
end

function PlayerRebirthS:Destroy()
    self._maid:Destroy()
end

return PlayerRebirthS