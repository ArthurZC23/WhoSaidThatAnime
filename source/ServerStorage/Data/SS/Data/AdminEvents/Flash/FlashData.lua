local RunService = game:GetService("RunService")

local eventDuration_1 = 2 * 60
local eventDuration_2 = 1 * 60
local eventDuration_3 = 0.5 * 60
local messageDuration = 8
local interval = 10 * 60
if RunService:IsStudio() then
    eventDuration_1 = 3
    eventDuration_2 = 3
    eventDuration_3 = 3
    messageDuration = 1
    interval = 10
end

local module = {}

module.data = {
        {
            message = "Welcome to the Flash Event!",
            duration = messageDuration,
        },
        {
            message = "If you are ready to get OP speed then jump!",
            duration = messageDuration,
        },
        {
            message = "Ok...Let's start with first Flash!",
            duration = messageDuration,
        },
        {
            handler = "setFlashBuff",
            flashId = "1",
            duration = 1,
        },
        {
            message = "Everyone is Flash! Enjoy and Win a Lot!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_1,
        },
        {
            message = "You're doing great. Soon you will be Flash LEVEL 100!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_2,
        },
        {
            message = "This phase is ending. Prepare yourself for Flash LEVEL 100!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_3,
        },
        {
            message = "Ok...time for the Flash LEVEL 100!",
            duration = messageDuration,
        },

        {
            handler = "cleanup",
            duration = 1,
        },
        {
            handler = "setFlashBuff",
            flashId = "2",
            duration = 1,
        },

        {
            message = "Everyone is Flash LEVEL 100! Enjoy and Win a Lot!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_1,
        },
        {
            message = "You're doing great. Soon you will be Flash LEVEL 999!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_2,
        },
        {
            message = "This phase is ending. Prepare yourself for Flash LEVEL 999!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_3,
        },

        {
            handler = "cleanup",
            duration = 1,
        },
        {
            handler = "setFlashBuff",
            flashId = "3",
            duration = 1,
        },

        {
            message = "Everyone is Flash LEVEL 999! Enjoy and Win a Lot!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_1,
        },
        {
            message = "You're doing great!!! Keep wining!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_2,
        },
        {
            message = "This phase is ending.",
            duration = messageDuration,
        },
        {
            duration = eventDuration_3,
        },

        {
            handler = "cleanup",
            duration = 1,
        },
        {
            message = "Event is over! A new event will start soon!",
            duration = messageDuration,
        },
        -- {
        --     message = ("The event will restart in %s minutes!"):format(interval),
        --     duration = 2 * messageDuration,
        -- },
}

return module