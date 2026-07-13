local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local Data = Mod:find({"Data", "Data"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local S = Data.Strings.Strings
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local module = {}

function module.handler(_, _, playerState, productData)
    local state = playerState:get(S.Session, "Troll")

    local agentPlayer = playerState.player
    local targetPlayer = state.target.player

    local targetPlayerState
    if productData.target ~= "all" then
        targetPlayerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = targetPlayer})
        if not targetPlayerState then return end
    end

    local trollData = Data.Troll.Troll.idData[productData.trollId]

    do
        local action = {
            name = "purchaseTroll",
        }
        playerState:set(S.Session, "Troll", action)
    end

    local TrollDevice = ReplicatedStorage.Devices.TrollDevice
    WaitFor.BObj(TrollDevice, "TrollDevice")
    :andThen(function(TrollDeviceObj)
        TrollDeviceObj[("%s"):format(trollData.handler)](TrollDeviceObj, playerState, trollData, {
            targetPlayerState = targetPlayerState,
        })
    end)
end

return module