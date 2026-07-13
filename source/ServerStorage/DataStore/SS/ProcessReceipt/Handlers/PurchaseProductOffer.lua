local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local module = {}

function module.handler(_, _, playerState, productData)
    local offerData = Data.ProdOffers.ProdOffers.nameData[productData.name]
    local offerId = offerData.id
    local offerState = playerState:get(S.Stores, "ProdOffers")

    if offerState.f[offerId] and offerState.f[offerId].re == "p" then return true end

    WaitFor.BObj(playerState.player, "PlayerProductOffers")
    :andThen(function(playerProductOffersObj)
        for rewardId, rewardData in pairs(offerData.rewards) do
            playerProductOffersObj[rewardData.handler](playerProductOffersObj, rewardData)
        end
    end)
    do
        local action = {
            name="finishOffer",
            id = offerId,
            reason = "p",
            ux = true,
        }
        playerState:set(S.Stores, "ProdOffers", action)
    end
end

return module