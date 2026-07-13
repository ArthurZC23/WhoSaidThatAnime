local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local Maid = Mod:find({"Maid"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local module = {}

function module.handler(playerState, id, kwargs)
    local maid = Maid.new()
    -- local player = playerState.player
    -- maid:Add(WaitFor.BObj(player, "PlayerGroup"):andThen(function(playerGroup)
    --     if not player:GetAttribute("isInGroup") then return maid end
    --     do
    --         local action = {
    --             name = "add",
    --             id = id,
    --         }
    --         playerState:set(S.Stores, "OneTimeReward", action)
    --     end
    --     do
    --         local action = {
    --             name = "addCollectableToBase",
    --             id = "2",
    --             cf = {10, 10, 0},
    --             v = "2",
    --         }
    --         playerState:set(S.Stores, "Collectables", action)
    --     end
    -- end))

    return maid
end

return module