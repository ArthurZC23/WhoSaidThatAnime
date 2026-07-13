local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local TableUtils = Mod:find({"Table", "Utils"})
local Data = Mod:find({"Data", "Data"})
local CollectablesUtils = Mod:find({"GameModules", "Collectables", "Shared", "Utils"})

local module = {}

function module.backpackHasSpace(backpackState)
    local size = TableUtils.len(backpackState.st)
    if size < Data.Backpack.Backpack.backpackSize then return true end
    return false
end

function module.getToolName(toolState)
    local ToolsTypes = Data.Tools.ToolsTypes
    if toolState._t == ToolsTypes.nameData.Crop.id then
        local cropAId = toolState.aId
        local assetData = Data.Collectables.Crops.idData[cropAId]
        return CollectablesUtils.getCropName(assetData, toolState)
    elseif toolState._t == ToolsTypes.nameData.Crate.id then
        local collAid = toolState.aId
        return Data.Collectables.Collectables.idData[collAid].crateToolName
    elseif toolState._t == ToolsTypes.nameData.BasicTool.id then
        return Data.Tools.BasicTools.idData[toolState.tId].toolName
    end
end

return module