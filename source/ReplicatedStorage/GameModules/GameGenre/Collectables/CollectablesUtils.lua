local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local module = {}

function module.getCollectableName(assetData, stateData)
    -- local cropWeightStr = module.getWeightString(cropData, stateData)
    -- local muData = module.getBestMutator(stateData.mu)
    -- local toolName = ("%s [%s]"):format(cropData.viewName, cropWeightStr)
    -- if muData then
    --     toolName = ("%s %s"):format(muData.viewName, toolName)
    -- end
    -- return toolName

    return assetData.viewName
end

function module.getBestMutator(mutators)
    local bestMutator
    local bestPriority
    for muId in pairs(mutators) do
        local muData = Data.Collectables.Mutators.idData[muId]
        if muData.name == S.NoMutator then continue end
        if bestPriority then
            if bestPriority < muData.priority then
                bestPriority = muData.priority
                bestMutator = muData
            end
        else
            bestPriority = muData.priority
            bestMutator = muData
        end
    end

    return bestMutator
end

function module.getWeight(density, size)
    local weight = math.ceil(density * size)
    return weight
end

function module.getWeightString(assetData, stateData)
    local weight = module.getWeight(assetData.density, stateData.s)
    local weightStr
    if weight > 100e3 then
        weightStr = ("%d kg"):format((weight / 1000))
    elseif weight > 10e3 then
        weightStr = ("%.1f kg"):format((weight / 1000))
    elseif weight > 1e3 then
        weightStr = ("%.2f kg"):format((weight / 1000))
    else
        weightStr = ("%d g"):format(weight)
    end
    return weightStr
end


return module