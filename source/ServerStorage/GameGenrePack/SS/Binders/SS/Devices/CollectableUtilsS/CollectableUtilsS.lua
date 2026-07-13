local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})

local function setAttributes()

    if RunService:IsStudio() then

    end
end
setAttributes()

local CollectableUtilsS = {}
CollectableUtilsS.__index = CollectableUtilsS
CollectableUtilsS.className = "CollectableUtils"
CollectableUtilsS.TAG_NAME = CollectableUtilsS.className

function CollectableUtilsS.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, CollectableUtilsS)

    if not self:getFields() then return end

    return self
end

function CollectableUtilsS:playerHasCollectableSpaceInTycoon(playerState)
    local collectableStoreState = playerState:get(S.Stores, "Collectables")
    local collectableSessionState = playerState:get(S.Session, "Collectables")
    local numCollectablesStores = TableUtils.len(collectableStoreState.st)
    local numCollectablesSession = TableUtils.len(collectableSessionState.mv) + TableUtils.len(collectableSessionState.stolen)
    if collectableSessionState.stealing then
        numCollectablesSession += 1
    end
    local numCollectables = numCollectablesStores + numCollectablesSession
    local baseState = playerState:get(S.Stores, "Bases")
    local maxCollectables = baseState.numPos
    if numCollectables >= maxCollectables then
        NotificationStreamRE:FireClient(playerState.player, {
            Text = (("Your %s is full. Sell %s to add new ones!"):format(Data.Bases.Bases.baseName, Data.Collectables.Collectables.viewName)),
        })
        return false
    end
    return true
end

local Calculators = Mod:find({"Hamilton", "Calculators", "Calculators"})
function CollectableUtilsS:getFinalMoneySourceRate(playerState, collectableId, mutators)
    local collectableData = Data.Collectables.Collectables.idData[collectableId]
    local baseValue = collectableData.money.source.rate
    -- print("ageBaseValue ", baseValue)
    for mutator in pairs(mutators) do
        baseValue = math.floor(baseValue * Data.Collectables.Collectables.mutatorsMoneyMultiplier[mutator])
    end
    baseValue = Calculators.calculate(playerState, "Money_1", baseValue, S.MoneySourceAsset)
    -- print("mutatorBaseValue ", baseValue)
    return baseValue
end

-- function CollectableUtilsS:getRarity(luck)
--     return {
--         [S.Common] = 100e-2 - 20e-2 - 10e-2 - 5e-2 - luck * 1e-2 - luck * 0.25e-2,
--         [S.Rare] = 20e-2,
--         [S.Epic] = 10e-2,
--         [S.Legendary] = 5e-2,
--         [S.Mythic] = luck * 1e-2,
--         [S.Godly] = luck * 0.25e-2,
--         -- [S.Secret] = 0.25e-2,
--     }
-- end

function CollectableUtilsS:getMutators(MutatorsF)
    local mutators = {}
    for mutator in pairs(MutatorsF:GetAttributes()) do
        mutators[mutator] = true
    end
    return mutators
end


function CollectableUtilsS:setMutators(Collectable, mutators)
    local MutatorsF = GaiaShared.create("Folder", {
        Name = "Mutators",
        Parent = Collectable,
    })
    for mutator in pairs(mutators) do
        MutatorsF:SetAttribute(mutator, true)
    end
    Collectable:AddTag("CollectableMutators")
end

function CollectableUtilsS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
    })
    return ok
end

function CollectableUtilsS:Destroy()
    self._maid:Destroy()
end

return CollectableUtilsS