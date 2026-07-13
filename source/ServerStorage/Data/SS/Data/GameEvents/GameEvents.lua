local RunService = game:GetService("RunService")
local Data = script:FindFirstAncestor("Data")
local Lighthing = require(Data.Lighting.Lighting)
local FlashEventData = require(Data.GameEvents.Flash.FlashEventData)
local PetsGiveAway_1Data = require(Data.GameEvents.PetsGiveAway_1.PetsGiveAway_1)


local module = {}
module.eventOrder = {"1", "3", "1", "3", "2"}
-- if RunService:IsStudio() then
--     module.eventOrder = {"3"}
-- end
module.eventInviteDuration = 10

module.idData = {
    ["1"] = {
        name = "FlashEvent",
        viewName = "Flash",
        message = "Flash Event has started!",
        timeout = 20 * 60,
        tags = {
            device = {
                -- "GameEventEnvironment",
                -- "GameEventSoundtrack",
                "FlashEventV2",
            },
            player = {},
            char = {},
        },
        attributes = {
            device = {},
            player = {},
            char = {},
        },
        environement = {
            -- lightingId = Lighthing.nameData.GameEventInferno.id,
        },
        -- soundtrack = "GameEventInferno",
        oddsWeight = 1,
        durationType = "SequenceOfEvents",
        eventData = {
            seqOfEvents = FlashEventData.data,
            blockMonsterRush = true,
        },
    },
    ["2"] = {
        name = "XmasRace",
        viewName = "Flash",
        message = "Flash Event has started!",
        tags = {
            device = {
                "XmasRaceEvent",
            },
            player = {
                -- "PlayerRaceInviteGui",
            },
            char = {

            },
        },
        attributes = {
            device = {},
            player = {},
            char = {
                {"RaceSpawnSRef", "XmasRace"}
            },
        },
        environement = {

        },

        oddsWeight = 1,
        -- durationType = "Timer",
        durationType = "SequenceOfEvents",
        eventData = {
            duration = 2.5 * 60,
            blockMonsterRush = true,
            blockMonsterNotifications = true,
            raceWorldName = "XmasRace",
        },
    },
    ["3"] = {
        name = "PetsGiveAway_1",
        viewName = "Holiday Pet Giveaway Event!",
        message = "Holiday Pet Giveaway Event!",
        timeout = 9 * 60,
        tags = {
            device = {
                "PetsGiveAway_1",
            },
            player = {},
            char = {},
        },
        attributes = {
            device = {},
            player = {},
            char = {},
        },
        environement = {
            -- lightingId = Lighthing.nameData.GameEventInferno.id,
        },
        -- soundtrack = "GameEventInferno",
        oddsWeight = 1,
        durationType = "SequenceOfEvents",
        eventData = {
            seqOfEvents = PetsGiveAway_1Data.data,
        },
    },
    -- ["3"] = {
    --     name = "AsmrKeys",
    -- },
    -- ["4"] = {
    --     name = "EverybodyWorm", -- Ignored by monsters
    --     blockMonsterNotifications = true,
    -- },
    -- ["5"] = {
    --     name = "Change Map",
    --     blockMonsterNotifications = true,
    -- },
    -- ["6"] = {
    --     name = "Dance get balls",
    --     blockMonsterNotifications = true,
    -- },
    -- ["7"] = {
    --     name = "Worm Killer",
    --     blockMonsterNotifications = true,
    -- },
}

module.interval = 6 * 60

module.nameData = {}

for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
end

return module