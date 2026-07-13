local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local GaiaServer = Mod:find({"Gaia", "Server"})
local Cronos = Mod:find({"Cronos", "Cronos"})
local Promise = Mod:find({"Promise", "Promise"})

local PlayerProductOffersS = {}
PlayerProductOffersS.__index = PlayerProductOffersS
PlayerProductOffersS.className = "PlayerProductOffers"
PlayerProductOffersS.TAG_NAME = PlayerProductOffersS.className

function PlayerProductOffersS.new(player)
    local self = {
        _maid = Maid.new(),
        player = player,
    }
    setmetatable(self, PlayerProductOffersS)

    if not self:getFields() then return end
    if RunService:IsStudio() then
        do
            local action = {
                name = "resetOffers",
            }
            self.playerState:set(S.Stores, "ProdOffers", action)
        end
    end
    self:createRemotes()
    self:handleShowOffers()
    self:updateTimers()
    self:runTimers()
    self:handleStarterPack()
    -- self:handleAutoOffers()

    return self
end

local TableUtils = Mod:find({"Table", "Utils"})
function PlayerProductOffersS:handlerGiveCollectables(rData)
    for _, aData in ipairs(rData.aIds) do
        if aData.posIds == "all" then
            for idx= 1, TableUtils.len(Data.Collectables.Collectables.HeadPiecesEncoder) do
                do
                    local action = {
                        name = "add",
                        aId = aData.aId,
                        posId = tostring(idx),
                        mu = {},
                    }
                    self.playerState:set(S.Stores, "Collectables", action)
                end
            end
        end
    end

end

function PlayerProductOffersS:handlerGiveMoney(rData)
    do
        local action = {
            name = "Increment",
            value = rData.value,
        }
        self.playerState:set(S.Stores, rData.moneyType, action)
    end
end

function PlayerProductOffersS:handlerGiveTool(rData)
    local toolType = Data.Tools.ToolsTypes.nameData[rData.toolType].id
    local toolData = Data.Tools[rData.toolType][rData.toolType].nameData[rData.toolName]
    do
        local action = {
            name = "add",
            data = {
                _t = toolType,
                tId = toolData.id,
            },
        }
        TableUtils.complementRestrained(action.data, rData.actionData)
        self.playerState:set(S.Stores, "Backpack", action)
    end
end

function PlayerProductOffersS:handlerGiveTroll(rData)
    for i, trollData in ipairs(rData.trolls) do
        do
            local action = {
                name = "add",
                id = trollData.id,
                value = trollData.qty,
            }
            self.playerState:set(S.Stores, "Troll", action)
        end
    end
end


local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})
function PlayerProductOffersS:handlerGiveCollectableLuck(rData)
    local collGameState = gameState:get(S.Session, "Collectables")
    local t0 = collGameState.t1 or Cronos:getTime()
    local luck = collGameState.luck
    if tonumber(luck) < tonumber(rData.luck) then
        luck = rData.luck
    end
    do
        local action = {
            name = "setLuck",
            luck = luck,
            t1 = t0 + rData.duration,
            ux = true,
        }
        gameState:set(S.Session, "Collectables", action)
    end
end

function PlayerProductOffersS:updateTimers()
    -- Update timers that only count while in game
end

function PlayerProductOffersS:runTimers()
    local offerIdWithSmallerTimer
    local t1

    local function update(state)
        offerIdWithSmallerTimer = nil
        t1 = nil
        for offerId, offerStateData in pairs(state.run) do
            if offerIdWithSmallerTimer == nil then
                offerIdWithSmallerTimer = offerId
                t1 =  offerStateData.t1
                continue
            end
            if offerStateData.t1 < t1 then
                t1 = offerStateData.t1
                offerIdWithSmallerTimer = offerId
            end
        end
    end
    self._maid:Add(self.playerState:getEvent(S.Stores, "ProdOffers", "finishOffer"):Connect(update))
    self._maid:Add(self.playerState:getEvent(S.Stores, "ProdOffers", "startOffer"):Connect(update))
    local state = self.playerState:get(S.Stores, "ProdOffers")
    update(state)

    self._maid:Add(Promise.try(function()
        while self.player.Parent do
            if t1 then
                local timeLeft = t1 - Cronos:getTime()
                if timeLeft < 0 then
                    do
                        local action = {
                            name = "finishOffer",
                            id = offerIdWithSmallerTimer,
                            reason = "e",
                        }
                        self.playerState:set(S.Stores, "ProdOffers", action)
                    end
                end
                Cronos.wait(1)
            else
                Cronos.wait(5)
            end
        end
    end))
end

function PlayerProductOffersS:handleStarterPack()
    if Data.Engine.Engine.gameConfig.blockStarterPack then return end
    local prodOfferState = self.playerState:get(S.Stores, "ProdOffers")
    local offerData = Data.ProdOffers.ProdOffers.nameData[S.StarterPack]
    local offerId = offerData.id

    if prodOfferState.run[offerId] then return end
    if prodOfferState.f[offerId] then return end
    local t1 = Cronos:getTime() + offerData.duration
    do
        local action = {
            id = offerId,
            name = "startOffer",
            t1 = t1,
        }
        self.playerState:set(S.Stores, "ProdOffers", action)
    end
end

function PlayerProductOffersS:handleAutoOffers()

end

function PlayerProductOffersS:handleShowOffers()
    self._maid:Add2(self.ShowOfferRE.OnServerEvent:Connect(function(plr)
        if plr ~= self.player then return end
        do
            local action = {
                name = "showOffers",
            }
            self.playerState:set(S.Stores, "ProdOffers", action)
        end
    end))
end

function PlayerProductOffersS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {"ShowOffer"},
        functions = {},
    }))
end

local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PlayerProductOffersS:getFields()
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

function PlayerProductOffersS:Destroy()
    self._maid:Destroy()
end

return PlayerProductOffersS