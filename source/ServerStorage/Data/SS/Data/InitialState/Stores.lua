local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Data = script:FindFirstAncestor("Data")
local ScoresData = require(Data.Scores.Scores)
local S = require(Data.Strings.Strings)
local FastModeData = require(Data.Settings.FastMode)
local GpData = require(Data.GamePasses.GamePasses)
local TrailsData = require(Data.Trails.Trails)
local ToolsTypes = require(Data.Tools.ToolsTypes)

-- One disadvantage of this method is that the I need to remember how to structure data while setting values.
-- Not really. I can use CustomStateOnStudio to set a state. Save on TEST place then export and paste it here.
-- One advantage is that I can import player values and replicate their state
local module = {}

module.studio = {
    ["925418276"] = {
        -- Backpack = {
        --     nextId = "1000",
        --     st = {
        --         ["1"] = {
        --             _t = "1",
        --             tId = "12",
        --             qty = 3,
        --         },
        --     },
        -- },
        Rebirth = {
            cur = 0,
        },
        Money_1 = {
            current = 1e15,
        },
        Bases = {
            pool = {
                
            },
            poolOff = {
                
            },
            numPos = 10,
            baseUpgrade = "1",
        },

    },
    ["-1"] = {

    },
    ["-2"] = {

    },
    ["-3"] = {

    },
    ["-4"] = {

    },
    ["-5"] = {

    },
    ["Proto"] = {
        -- Money_1 = {
        --     current = 1e5,
        -- },
    },
}

-- Gamepasses
-- module.studio["925418276"].GamePasses = module.studio["925418276"].GamePasses or {
--     st = {}
-- }
-- for id, data in pairs(GpData.idToData) do
--     module.studio["925418276"].GamePasses.st[id] = {}
-- end

-- Trails
-- module.studio["925418276"].Trails = module.studio["925418276"].Trails or {
--     st = {}
-- }
-- for id, data in pairs(TrailsData.idData) do
--     module.studio["925418276"].Trails.st[id] = true
-- end

return module