local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Cronos = Mod:find({"Cronos", "Cronos"})
local FastSpawn = Mod:find({"FastSpawn"})
local Maid = Mod:find({"Maid"})
local Promise = Mod:find({"Promise", "Promise"})
local Data = Mod:find({"Data", "Data"})
local GpData = Data.GamePasses.GamePasses
local PetsData = Data.Pets.Pets
local PetsEvolution = Data.Pets.Evolution
local TableUtils = Mod:find({"Table", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local ErrorReport = Mod:find({"ErrorReport", "ErrorReport"})
local PetsSafetyCheck = Mod:find({"Pets", "PetsSafetyCheck"})
local Shop = require(ServerStorage.Shop.Shop)
local PetsUtils = ServerStorage.Server.GameGenre.Pets.PetsUtils
local EvolutionUtils = require(PetsUtils.Evolution)
local DiscoveryUtils = require(PetsUtils.Discovery)
local S = Data.Strings.Strings

local TryDeveloperPurchaseBE = ServerStorage.Bindables.Events:WaitForChild("TryDeveloperPurchase")
local DisableGuisRE = ReplicatedStorage.Remotes.Events:WaitForChild("DisableGuis")

local RewardHandler = {}
RewardHandler.__index = RewardHandler
RewardHandler.className = "RewardHandler"
RewardHandler.TAG_NAME = RewardHandler.className

local function _addPetToPlayer(playerState, cId)
    local newData = {
        cId = cId,
        xp = 0,
    }
    do
        local action = {
            name="addPet",
            petData=newData,
        }
        playerState:set("Stores", "Pets", action)
    end
end

local function _payPrice(playerState, currencyType, totalPrice)
    do
        local action = {
            name="Decrement",
            value=totalPrice,
        }
        playerState:set("Stores", currencyType, action)
    end
end

local function updateEggHatchScore(playerState, quantity)
    local action = {
        name = "IncrementHatchedEggs",
        value = quantity
    }
    playerState:set("Session", "Pets", action)
end

local function waitForEggCooldown(t0, boostsState)
    local t1 = Cronos:getTime()

    local minDuration = 9
    if boostsState.FastHatch then
        minDuration = minDuration/2
    end
    local timePassed = t1 - t0
    if timePassed < minDuration then
        Cronos.wait(minDuration - timePassed)
    end
end

local function _announcePets(player, cIds, eggData)
    for _, cId in ipairs(cIds) do
        local petCData = PetsData.idData[cId]
        local petEvol = petCData.evolType
        if petEvol == PetsEvolution.evolutions.Normal then
            if eggData.odds[cId] < .01 then
                local petName = PetsData.idData[cId].viewName.Text
                local message = ("Wow! %s just hatched %s (%s chance!)"):format(player.Name, petName, eggData.oddsStr[cId])
                -- JohnShoutSE:Fire(message)
            end
        else
            local petName = PetsData.idData[cId].viewName.Text
            local message = ("Wow! %s just hatched %s %s!"):format(player.Name, petEvol, petName)
            -- JohnShoutSE:Fire(message)
        end
    end
end

function RewardHandler.new(entity)
    local self = {}
    setmetatable(self, RewardHandler)
    self.entity = entity
    self._maid = Maid.new()

    self.price = self.entity.eggData.Price.Price
    self.currencyType = self.entity.eggData.Price.CurrencyType

    return self
end

function RewardHandler:samplePet(petOdds)
    local CIdArray, oddsArray = TableUtils.breakKeyValInSyncedArrays(petOdds)

    -- Sample works
    -- do
    --     if RunService:IsStudio() then
    --         local testTable = {}
    --         for i=1,1e6 do
    --             --local sampleIdx = Sample.SampleDiscrete(oddsArray)
    --             local sampleIdx = self.entity.sampler:sampleDiscrete(oddsArray)
    --             testTable[i] = sampleIdx
    --         end
    --         local results = {}
    --         for i, idx in ipairs(testTable) do
    --             results[CIdArray[idx]] = (results[CIdArray[idx]] or 0) + 1
    --         end
    --         for key, value in pairs(results) do
    --             print(key, ("%f %%"):format(100 * (value/#testTable)))
    --         end
    --     end
    -- end

    local sampleIdx = self.entity.sampler:sampleDiscrete(oddsArray)
    local cId = CIdArray[sampleIdx]
    return cId
end

function RewardHandler:isCharNearEgg(player)
    local char = player.Character
    if not (char and char.Parent) then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    local playerEggDistance = (self.entity.eggHrp.Position - hrp.Position).Magnitude
    return playerEggDistance < 20
end

function RewardHandler:handle(player, requestType, kwargs)
    if requestType ~= "open1Free" then
        if not self:isCharNearEgg(player) then return end
    end
    local binder = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerState"})
    local playerState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binder, inst=player})
    if not playerState then return end

    local dbsState = playerState:get("Session", "Debounces")
    if dbsState["PetEggHatch"] then return end

    do
        local action = {
            name="addDb",
            dbName="PetEggHatch",
        }
        playerState:set("Session", "Debounces", action)
    end

    local t0 = Cronos:getTime()
    Promise.try(function ()
        local handler = self[requestType]
        if handler then
            DisableGuisRE:FireClient(player, "Disable", "ignore", {
                ["Chat"]=true,
                ["PetsEggsHatch"]=true,
            })
            handler(self, player, playerState, kwargs)
        else
            ErrorReport.report(
                player.UserId,
                ("Player %s tried to access invalid handler in pet egg."):format(player.UserId),
                "warning"
            )
        end
    end)
        :catch(function (err)
            ErrorReport.report(
                player.UserId,
                tostring(err),
                "warning"
            )
        end)
        :finally(function()
            local boostsState = playerState:get("Stores", "Boosts")
            waitForEggCooldown(t0, boostsState)

            do
                local action = {
                    name="removeDb",
                    dbName="PetEggHatch",
                }
                playerState:set("Session", "Debounces", action)
            end
            DisableGuisRE:FireClient(player, "Enable")
        end)
        :await()
end

function RewardHandler:_openX(playerState, quantity, kwargs)
    local boostsState = playerState:get("Stores", "Boosts")
    local cIds, newDiscovery = self:_sampleX(playerState, quantity, boostsState)

    updateEggHatchScore(playerState, quantity)
    self.entity.HatchEggMovieRE:FireClient(playerState.player, cIds, newDiscovery)

    -- Player can leave and this will halt until timeout.
    -- This would be better handled by player pets to allow to cancel the promise in case the player leaves.
    -- What is the result of await for a cancelled promise?
    local ok, err = Promise.fromEvent(
        self.entity.HatchEggMovieRE.OnServerEvent,
        function (plr) return plr.UserId == playerState.player.UserId end
    )
        :timeout(20)
        :await()

    FastSpawn(function()
        _announcePets(playerState.player, cIds, self.entity.eggData.Pets)
    end)

    if not ok then
        warn(tostring(err))
        --ErrorReport.report(playerState.player.UserId, tostring(err), "warning")
        return false
    end

    return true
end

function RewardHandler:_requestToOpenX(player, playerState, quantity, kwargs)
    if kwargs.isFree == nil then
        local totalPrice = quantity * self.price
        if not Shop.isRequestValid(player, self.currencyType, totalPrice, kwargs) then return false end
        _payPrice(playerState, self.currencyType, totalPrice)
    end

    return self:_openX(playerState, quantity, kwargs)
end

function RewardHandler:_sampleX(playerState, quantity, boostsState)
    local petOdds = TableUtils.deepCopy(self.entity.eggData.Pets.odds)

    if boostsState.LuckyPlayer then
        for petId, odds in pairs(self.entity.eggData.Pets.oddsLucky) do
            petOdds[petId] = odds
        end
    end
    --TableUtils.print(petOdds) -- Test lucky player

    local cIds = {}
    local newDiscovery = {}
    for _=1, quantity do
        local baseCId = self:samplePet(petOdds)
        -- local cId = EvolutionUtils.chanceToEvolve(
        --     baseCId,
        --     playerState,
        --     self.entity.evolutionSampler
        -- )
        local cId = baseCId
        newDiscovery[baseCId] = newDiscovery[baseCId] or DiscoveryUtils.isPetNewDiscovery(playerState, baseCId)
        _addPetToPlayer(playerState, cId) -- This impacts the new discovery above
        table.insert(cIds, cId)
    end
    return cIds, newDiscovery
end

function RewardHandler:openRobuxEgg(player, playerState, kwargs)
    -- Pet was already given in purchase handler. Only need to handle the animation.
    local quantity = 1
    local petCId = kwargs.cId

    local cIds = {petCId}
    local newDiscovery = {}
    newDiscovery[petCId] = false

    updateEggHatchScore(playerState, quantity)

    self.entity.HatchEggMovieRE:FireClient(player, cIds, newDiscovery)

    local ok, err = Promise.fromEvent(
        self.entity.HatchEggMovieRE.OnServerEvent,
        function (plr) return plr.UserId == player.UserId end
    )
        :timeout(20)
        :await()
        if not ok then warn(tostring(err)) end
end

function RewardHandler:open1(player, playerState, kwargs)
    -- Cannot prompt dev purchase if there is no capacity.
    local quantity = 1
    if not PetsSafetyCheck.canPlayerAcquireNewPets(playerState, quantity) then return end

    if self.currencyType == Data.Money.Money[S.Robux].prettyName then
        -- TryDeveloperPurchaseBE:Fire(player, self.entity.eggData.DevProductId)
        return
    else
        self:_requestToOpenX(player, playerState, quantity, kwargs)
    end
end

function RewardHandler:open1Free(player, playerState, kwargs)
    -- Cannot prompt dev purchase if there is no capacity.
    local quantity = 1
    if not PetsSafetyCheck.canPlayerAcquireNewPets(playerState, quantity) then return end
    kwargs.isFree = true
    self:_requestToOpenX(player, playerState, quantity, kwargs)
end

function RewardHandler:open3(player, playerState, kwargs)
    -- If I'm in the following stash capacity 148/150 and I require 3 new eggs
    -- Doesn't execute. Player should delete one pet to keep going.
    if self.currencyType == Data.Money.Money[S.Robux].prettyName then return end

    local gpState = playerState:get("Stores", "GamePasses")
    if not gpState.st[GpData.nameToData["Hatch3Eggs"]["id"]] then
        return
    end

    local quantity = 3
    if not PetsSafetyCheck.canPlayerAcquireNewPets(playerState, quantity) then return end
    self:_requestToOpenX(player, playerState, quantity, kwargs)
end

function RewardHandler:auto(player, playerState, kwargs)
    if self.currencyType == Data.Money.Money[S.Robux].prettyName then return end

    -- if not RunService:IsStudio() then
    --     local isPlayerInGroup = playerState:get("Session", "Group").isInGroup
    --     if not isPlayerInGroup then return end
    -- end

    local gpState = playerState:get("Stores", "GamePasses")
    if not gpState.st[GpData.nameToData["AutoHatchPegEgg"]["id"]] then
        local PurchaseGpSE = SharedSherlock:find({"Bindable", "sync"}, {root = ReplicatedStorage, signal = "PurchaseGp"})
        if not PurchaseGpSE then return end
        PurchaseGpSE:Fire(Data.GamePasses.GamePasses.nameToData[S.AutoHatchPegEgg].id)
        return
    end

    if not self:isCharNearEgg(player) then return end

    local quantity = 1
    if gpState.st[GpData.nameToData["Hatch3Eggs"]["id"]] then
        quantity = 3
    end

    do
        local action = {
            name="startAutoHatch",
        }
        playerState:set("Session", "Pets", action)
    end

    local stopAutoHatch = playerState:get("Session", "Pets").stopAutoHatch
    local result = true
    -- local tradeDetails = playerState:get("Session", "Trade").tradeDetails
    -- local isOnTrade = next(tradeDetails) ~= nil
    while
        PetsSafetyCheck.canPlayerAcquireNewPets(playerState, quantity)
        and self:isCharNearEgg(player)
        and result
        and (not stopAutoHatch)
        -- and not isOnTrade
    do
        -- In case trade declined enable guis
        DisableGuisRE:FireClient(player, "Disable", "ignore", {
            ["Chat"]=true,
            ["PetsEggsHatch"]=true,
        })

        result = self:_requestToOpenX(player, playerState, quantity, kwargs)
        Cronos.wait(0.5) -- No need to scale this value
        stopAutoHatch = playerState:get("Session", "Pets").autoHatch.stopAutoHatch
        -- tradeDetails = playerState:get("Session", "Trade").tradeDetails
        -- isOnTrade = next(tradeDetails) ~= nil
    end

    do
        local action = {
            name="resetAutoHatch",
        }
        playerState:set("Session", "Pets", action)
    end
end

function RewardHandler:Destroy()
    self._maid:Destroy()
end

return RewardHandler