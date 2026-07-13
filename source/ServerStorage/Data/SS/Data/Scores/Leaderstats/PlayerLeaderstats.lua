local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))

local Data = script:FindFirstAncestor("Data")
local PrettyNames = require(Data.Strings.PrettyNames)
local S = require(Data.Strings.Strings)
local MoneyData = require(Data.Money.Money)
local PlayerSessionScoresData = require(Data.Scores.PlayerScores.PlayerSessionScores)
local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})

local module = {}

module.leaderstats = {
    {
        name = S.Money_1,
        viewName = MoneyData[S.Money_1].prettyName,
        _type = "StringValue"
    },
    -- {
    --     name = S.Rebirth,
    --     viewName = "Rebirth",
    --     _type = "StringValue"
    -- },
}

module.events = {
    {
        stateType = S.Stores,
        name = S.Money_1,
        scope = S.Money_1,
        prettyName = MoneyData[S.Money_1].prettyName,
        type_ = "StringValue",
        eventName = "Update",
        update = function(statV, state)
            statV.Value = NumberFormatter.numberToEng(state.current)
        end,
    },
    -- {
    --     stateType = S.Stores,
    --     name = S.Rebirth,
    --     scope = S.Rebirth,
    --     prettyName = "Rebirths",
    --     type_ = "StringValue",
    --     eventName = "add",
    --     update = function(statV, state)
    --         statV.Value = NumberFormatter.numberToEng(state.cur)
    --     end,
    -- },
}

return module