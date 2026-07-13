local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local BarsData = Data.Bars.Bars

local module = {}

module.getInitialSession = function(charState)
    local data = {
        Props = {},
        Regions = {
            regions = {["RegionNil"]=true},
        },
------------------------
        Backpack = {
            eq = nil,
            -- slots = {},
        },
        Baki = {
            
        },
        Tools = {
            enabled = true,
        },
        Items = {
            eq = nil,
        },
        Ux = {},
        Bars = {
            health = {
                current = BarsData.bars.health.defaultMax,
                max = BarsData.bars.health.defaultMax,
            },
        },
        Collectables = {
            grabs = {},
            surf = {},
        },
    }

    return data
end

return module