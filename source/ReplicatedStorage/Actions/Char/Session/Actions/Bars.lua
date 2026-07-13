local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local BarsData = Data.Bars.Bars

local actions = {}

function actions.setHealth(state, action)
    action.barType = "health"
    action.setType = action.setType or BarsData.setType.immediate
    state.health.current = action.value
    return state
end

function actions.setMaxHealth(state, action)
    action.barType = "health"
    action.setType = action.setType or BarsData.setType.immediate
    state.health.max = action.value
    return state
end


return actions