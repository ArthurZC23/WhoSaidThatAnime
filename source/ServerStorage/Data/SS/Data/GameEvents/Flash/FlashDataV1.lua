local RunService = game:GetService("RunService")

local eventDuration_1 = 2 * 60
local eventDuration_2 = 1 * 60
local eventDuration_3 = 0.5 * 60
local messageDuration = 8
local interval = 10 * 60
if RunService:IsStudio() then
    eventDuration_1 = 10
    eventDuration_2 = 5
    eventDuration_3 = 5
    messageDuration = 5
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
            message = "Everyone is Flash!",
            duration = messageDuration,
        },
        {
        {
            handler = "startChallenge",
            challengeId = "1",
        },
            message = "The first challenge is to STEAL apples from the worm! You win trophy for every apple you bring back the base!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_1,
        },
        {
            message = "You're doing great. Soon a new flash and challenge will appear!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_2,
        },
        {
            message = "This phase is ending. Prepare yourself for the new flash and challenge!",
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
            handler = "setFlashBuff",
            flashId = "2",
            duration = 1,
        },
        {
            handler = "startChallenge",
            challengeId = "2",
        },
        {
            message = "Everyone is Flash LEVEL 100!",
            duration = messageDuration,
        },
        {
            message = "The challenge is to RUN from the worm!",
            duration = messageDuration,
        },
        {
            message = "Every 30 seconds you survive you gain 1 trophy!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_1,
        },
        {
            message = "You're doing great. Soon a new flash and challenge will appear!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_2,
        },
        {
            message = "This phase is ending. Prepare yourself for the last flash and challenge!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_3,
        },
        {
            message = "Ok...time for the Flash LEVEL 999!",
            duration = messageDuration,
        },
        {
            handler = "setFlashBuff",
            flashId = "3",
            duration = 1,
        },
        {
            handler = "startChallenge",
            challengeId = "3",
        },
        {
            message = "Everyone is Flash LEVEL 999!",
            duration = messageDuration,
        },
        {
            message = "The challenge is to KILL the worms!",
            duration = messageDuration,
        },
        {
            message = "Every worm you kill gives you 1 trophy!",
            duration = messageDuration,
        },
        {
            duration = eventDuration_1,
        },
        {
            message = "You're doing great! Keep killing worms",
            duration = messageDuration,
        },
        {
            duration = eventDuration_2,
        },
        {
            message = "This phase is ending. Prepare yourself for the end of the event challenge!",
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
        {
            message = ("The event will restart in %s minutes!"):format(interval),
            duration = 2 * messageDuration,
        },
}

return module