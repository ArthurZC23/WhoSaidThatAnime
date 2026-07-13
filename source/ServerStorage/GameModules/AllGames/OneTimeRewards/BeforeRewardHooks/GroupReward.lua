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
    local player = playerState.player
    -- maid:Add(WaitFor.BObj(player, "PlayerBase"):andThen(function(playerBase)
    --     local Base = playerBase.Base
    --     local GroupReward = ReplicatedStorage.Assets.Models.GroupReward:Clone()
    --     GroupReward:PivotTo(Base.Skeleton.GroupReward:GetPivot())
    --     GroupReward.Parent = Base
    -- end))

    return maid
end

return module