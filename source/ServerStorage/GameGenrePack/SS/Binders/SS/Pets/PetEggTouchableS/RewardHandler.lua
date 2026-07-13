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
    local self = {
        petEgg = entity.petEgg,
    }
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

function RewardHandler:handleEmote(player, emoteData)
    local maid = Maid.new()
    local char = player.Character
    if not (char and char.Parent) then return maid end
    local animator = ComposedKey.getFirstDescendant(char, {"HumanoidRootPart", "Animator"})
    if not animator then return maid end
    local charProps = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharProps", inst = char})
    if not charProps then return maid end
    local prop = charProps.props.humanoid
    if not prop then return maid end
    local cause = "GameEvent"

    local track = animator:LoadAnimation(Data.Animations.Animations.R15.Emotes[emoteData.id])

    Promise.delay(emoteData.dur):andThen(function()
        prop:removeCause("WalkSpeed", cause)
        track:Stop()
        track:Destroy()
    end)

    prop:set("WalkSpeed", cause, 0)
    track:Play()

    return maid
end

function RewardHandler:isCharNearEgg(player)
    local char = player.Character
    if not (char and char.Parent) then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end

    local playerEggDistance = (self.entity.Egg.Position - hrp.Position).Magnitude
    return playerEggDistance < 32
end

local PetEggsAggr = require(ReplicatedStorage.Aggregations.PetEggs)
function RewardHandler:handle(playerState, requestType, kwargs)
    local player = playerState.player
    if not self:isCharNearEgg(player) then return end

    -- local dbsState = playerState:get("Session", "Debounces")
    -- if dbsState["PetEggHatch"] then return end

    -- do
    --     local action = {
    --         name="addDb",
    --         dbName="PetEggHatch",
    --     }
    --     playerState:set("Session", "Debounces", action)
    -- end

    local t0 = Cronos:getTime()
    local maid = self._maid:Add2(Maid.new(), "Handler")
    if kwargs.emote then
        maid:Add2(self:handleEmote(player, kwargs.emote))
    end

    local petEggObj = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            return PetEggsAggr.id[self.entity.eggId]
        end,
        keepTrying=function()
            return player.Parent
        end,
    })

    task.defer(function()
        self.petEgg:Destroy()
    end)
    petEggObj.rewardHandler:handle(player, "open1Free", {
        validators = {
            nearEgg = false,
        },
    })
    self._maid:Remove("Handler")
    -- Promise.try(function ()
    --     local handler = self[requestType]


    --     -- if handler then
    --     --     DisableGuisRE:FireClient(player, "Disable", "ignore", {
    --     --         ["Chat"]=true,
    --     --         ["PetsEggsHatch"]=true,
    --     --     })
    --     --     handler(self, player, playerState, kwargs)
    --     -- else
    --     --     ErrorReport.report(
    --     --         player.UserId,
    --     --         ("Player %s tried to access invalid handler in pet egg."):format(player.UserId),
    --     --         "warning"
    --     --     )
    --     -- end
    -- end)
    --     :catch(function (err)
    --         ErrorReport.report(
    --             player.UserId,
    --             tostring(err),
    --             "warning"
    --         )
    --     end)
    --     :finally(function()
    --         local boostsState = playerState:get("Stores", "Boosts")
    --         waitForEggCooldown(t0, boostsState)
    --         do
    --             local action = {
    --                 name="removeDb",
    --                 dbName="PetEggHatch",
    --             }
    --             playerState:set("Session", "Debounces", action)
    --         end
    --         DisableGuisRE:FireClient(player, "Enable")

    --     end)
    --     :await()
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

function RewardHandler:open1(player, playerState, kwargs)
    -- Cannot prompt dev purchase if there is no capacity.
    local quantity = 1
    if not PetsSafetyCheck.canPlayerAcquireNewPets(playerState, quantity) then return end

    self:_openX(playerState, quantity, kwargs)
end

function RewardHandler:Destroy()
    self._maid:Destroy()
end

return RewardHandler