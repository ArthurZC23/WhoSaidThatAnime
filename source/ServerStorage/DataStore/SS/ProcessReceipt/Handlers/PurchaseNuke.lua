local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local module = {}

function module.handler(_, _, playerState, productData)
    task.defer(function()
        local NukeDevice = ReplicatedStorage.Devices.Nuke
        WaitFor.BObj(NukeDevice, "NukeDevice")
        :andThen(function(NukeDeviceObj)
            NukeDeviceObj:scheduleNuke({
                player = playerState.player,
            })
        end)
    end)
end

return module