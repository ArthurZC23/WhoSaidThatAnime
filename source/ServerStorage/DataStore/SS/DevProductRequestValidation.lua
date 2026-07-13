local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Data = Mod:find({"Data", "Data"})
local MoneyLimit = Data.Money.MoneyLimit
local S = Data.Strings.Strings
local Cronos = Mod:find({"Cronos", "Cronos"})
local SuperUsers = Data.Players.Roles.HiddenRoles.HiddenRoles.SuperUsers
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
local Promise = Mod:find({"Promise", "Promise"})
local BigTable = Mod:find({"BigTable", "BigTable"})


-- This halts the program because of ordering
-- local binderPlayerState = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerState"})
-- local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})


local module = {}


local validations = {

}

local function validationGuard()
    -- if not production cannot buy
    -- cannot purchase anything except for donations during alpha
end

local function validateTarget(playerState, productData)
    local targets = BigTable.get(("DevProductTargets_%s"):format(playerState.player.UserId), productData.target)

    if not next(targets) then
        NotificationStreamRE:FireClient(playerState.player, {
            Text = ("No target for product!"),
        })
        return
    end

    return true
end

local function validateMutatorItem(playerState, productData)
    if playerState.isDestroyed then return end

    if not validateTarget(playerState, productData) then return end

    return true
end

local function validateUnlockBase(playerState, productData)
    if playerState.isDestroyed then return end

    if not validateTarget(playerState, productData) then return end

    return true
end

local function validateSpeedUpgrade(playerState, productData)
    local upgradeState = playerState:get(S.Stores, "Upgrades")
    local speed = upgradeState.ups.Speed
    local firstIdx
    for i, pData in ipairs(Data.Upgrades.Upgrades.upgrades.Speed.robuxPriceData) do
        if speed < pData.speed then
            firstIdx = i
            break
        end
    end

    return firstIdx == productData.idx
end

local function validateProductOffer(playerState, productData)
    if playerState.isDestroyed then return end
    local prodOffersState = playerState:get(S.Stores, "ProdOffers")
    local offerData = Data.ProdOffers.ProdOffers.nameData[productData.name]
    local finishedOffer = prodOffersState.f[offerData.id]
    if finishedOffer then
        local message
        if finishedOffer.re == "p" then
            message = (("Already purchased"):format(offerData.viewName))
        elseif finishedOffer.re == "e" then
            message = (("Offer expired"):format(offerData.viewName))
        end
        NotificationStreamRE:FireClient(playerState.player, {
            Text = message,
        })
        return false
    end
    return true
end


local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})
local Calculators = Mod:find({"Hamilton", "Calculators", "Calculators"})
local PrettyNames = Data.Strings.PrettyNames
local function validateMoneyPurchase(playerState, productData)
    if playerState.isDestroyed then return end

    local baseValue = productData.baseValue
    local moneyType = productData.moneyType
    local sourceType = productData.sourceType
    local value = Calculators.calculate(playerState, moneyType, baseValue, sourceType)

    local moneyState = playerState:get(S.Stores, moneyType)
    local currentMoney = moneyState.current

    local moneyLimit = MoneyLimit[moneyType]
    if currentMoney >= moneyLimit then
        NotificationStreamRE:FireClient(playerState.player, {
            Text = ("Max %s is %s!"):format(PrettyNames[moneyType], NumberFormatter.numberToEng(moneyLimit)),
        })
        return false
    end
    return true
end

local function validateSpinsPurchase(playerState, productData)
    if playerState.isDestroyed then return end

    local policyState = playerState:get(S.Session, "PolicyService")
    if policyState.current.ArePaidRandomItemsRestricted then
        NotificationStreamRE:FireClient(playerState.player, {
            Text = "Paid random items are restricted in your region.",
        })
        return false
    end

    return true
end

for name, productData in pairs(Data.DataStore.DeveloperProducts.nameData) do
    if productData._type == "MoneyPurchase" then
        validations[name] = function(playerState)
            return validateMoneyPurchase(playerState, productData)
        end
    elseif productData._type == "MutatorItem" then
        validations[name] = function(playerState)
            return validateMutatorItem(playerState, productData)
        end
    elseif productData._type == "UnlockBase" then
        validations[name] = function(playerState)
            return validateUnlockBase(playerState, productData)
        end
    elseif productData._type == "SpeedUpgrade" then
        validations[name] = function(playerState)
            return validateSpeedUpgrade(playerState, productData)
        end
    end
    if productData._type == "ProductOffer" then
        validations[name] = function(playerState)
            return validateProductOffer(playerState, productData)
        end
    end
    if productData._type == "SpinWheel" then
        validations[name] = function(playerState)
            return validateSpinsPurchase(playerState, productData)
        end
    end
end

local function defaultValidation()
    return true
end

function module.validateRequest(func)
    return function(player, productId)
        --print(typeof(productId), productId)
        local binderPlayerState = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerState"})
        local playerState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binderPlayerState, inst=player})
        if not playerState then return false end

        local productName = Data.DataStore.DeveloperProducts.productIdData[productId].name
        local validator = validations[productName] or defaultValidation
        local isRequestValid = validator(playerState, productId)
        if playerState.isDestroyed then return end
        -- Could add a message
        if not isRequestValid then return end

        local cd = 60
        -- if RunService:IsStudio() then
        --     cd = 5
        -- end
        Promise.fromEvent(
            MarketplaceService.PromptProductPurchaseFinished
        )
        :timeout(cd)
        :catch(function()
            error(("Product %s timeout during validation."):format(productId))
        end)
        :finally(function()
            -- print("Finish Purchase")
            local action = {
                name = "setPurchaseState",
                value = false,
            }
            playerState:set(S.Session, "Gui", action)
        end)
        do
            local action = {
                name = "setPurchaseState",
                value = true,
            }
            playerState:set(S.Session, "Gui", action)
        end
        func(player, productId)
    end
end

return module