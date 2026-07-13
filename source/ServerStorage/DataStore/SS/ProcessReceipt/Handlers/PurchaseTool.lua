local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local TableUtils = Mod:find({"Table", "Utils"})

local module = {}

function module.handler(_, _, playerState, productData)
    local toolType = Data.Tools.ToolsTypes.nameData[productData.toolType].id
    local toolData = Data.Tools[productData.toolType][productData.toolType].nameData[productData.toolName]
    do
        local action = {
            name = "add",
            data = {
                _t = toolType,
                tId = toolData.id,
            },
        }
        TableUtils.complementRestrained(action.data, productData.actionData)
        playerState:set(S.Stores, "Backpack", action)
    end
end

return module