local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Cronos = Mod:find({"Cronos", "Cronos"})
local Data = Mod:find({"Data", "Data"})

local module = {}

module.getInitialSession = function()
    local GameData = Data.Game.Game
    local BaseData = {
        hasPlayer = {},
        empty = {},
    }
    for i = 1, GameData.maxPlayers do
        BaseData.empty[tostring(i)] = true
    end
    return {
        DevProducts = {},
        GamePasses = {},
        DevGroup = {},
        PlayerThumbnails = {
            thumbs = {},
        },
        -------------------
        Catalog = {
            catalog = {},
        },
        Bases = BaseData,
        Collectables = {
            luck = "1",
        },
        GameEvents = {},
    }
end

return module