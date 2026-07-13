local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local module = {}

function module.baseHasSpace(playerState)
    local collState = playerState:get(S.Stores, "Collectables")
    local baseAssetsSize = TableUtils.len(collState.stColl) + TableUtils.len(collState.stEgg)
    if baseAssetsSize < Data.Collectables.Collectables.maxCollectables then return true end
    NotificationStreamRE:FireClient(playerState.player, {
        Text = ("Base can only have %s things!"):format(Data.Collectables.Collectables.maxCollectables),
    })
    return false
end

function module.serializeBaseCf(Origin, cf)
    local pos = cf.Position
    local relativePos = (pos - Origin.Position) * Vector3.new(1, 0, 1)

    -- -- local look = cf.LookVector
    -- -- local theta = math.acos(look:Dot(Vector3.zAxis))
    -- -- https://devforum.roblox.com/t/best-way-to-get-the-angle-between-two-vectors/208450/4?u=bachatronic
    -- local projectedVector = cf:VectorToObjectSpace(Vector3.zAxis) * Vector3.new(1, 0, 1)
    -- local theta = math.atan2(projectedVector.Z, projectedVector.X)
    -- return {math.abs(relativePos.X), math.abs(relativePos.Z), theta}

    local x, theta, z = cf:ToEulerAnglesYXZ()
    -- print(x, theta, z)
    return {math.abs(relativePos.X), math.abs(relativePos.Z), theta}
end

function module.deserializeBaseCf(Origin, cfSer)
    local oCf = Origin:GetPivot()
    local Pos = Origin.Position + cfSer[1] * oCf.RightVector + cfSer[2] * oCf.LookVector
    local cf = CFrame.new(Pos) * CFrame.Angles(0, cfSer[3], 0)
    return cf
end

function module.getSizeMultiplier(size)
    local baseSize = 1
    local weightMultiplier = size / baseSize
    -- print(weightMultiplier)
    -- print((weightMultiplier) ^ 2)
    -- print(math.max((weightMultiplier) ^ 2, 1))
    return math.max((weightMultiplier) ^ 2, 1)
end

function module.getMutatorMultiplier(mutators)
    local multiplier = 1
    for muId in pairs(mutators) do
        local muData = Data.Collectables.Mutators.idData[muId]
        multiplier *= muData.multiplier
    end
    return multiplier
end

function module.getCropPrice(kwargs)
    local assetData = Data.Collectables.Crops.idData[kwargs.cropAId]
    local basePrice = assetData.basePrice
    local weightMultiplier = module.getSizeMultiplier(kwargs.size)
    local mutatorMultiplier = module.getMutatorMultiplier(kwargs.mutators)
    -- print("Base Price: ", basePrice)
    -- print("Weight Multiplier: ", weightMultiplier)
    -- print("Mutato Multiplier: ", mutatorMultiplier)
    local price =  math.floor(
        basePrice
        * weightMultiplier
        * mutatorMultiplier
    )
    return price
end

return module