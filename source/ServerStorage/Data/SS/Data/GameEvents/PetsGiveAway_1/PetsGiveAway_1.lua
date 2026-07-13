local RunService = game:GetService("RunService")

local eventDuration_2 = 2 * 60
local messageDuration = 8
if RunService:IsStudio() then
    eventDuration_2 = 30
    messageDuration = 1
end

local module = {}

module.data = {
        {
            message = "🐶 Holiday Pet Giveaway Event! 🐶",
            duration = messageDuration,
        },
        {
            message = "If you are ready to win FREE pets then jump!",
            duration = messageDuration,
        },
        {
            message = "Eggs will spawn at the hide spots in the arena!",
            duration = messageDuration,
        },
        {
            message = "We will start with the Basic Egg!",
            duration = messageDuration,
        },
        {
            handler = "spawnPets",
            petEggId = "1",
            duration = 1,
        },
        {
            duration = 0.5 * eventDuration_2,
        },
        {
            message = "Keep gathering these eggs! Soon better eggs will spawn!",
            duration = messageDuration,
        },
        {
            duration = 0.5 * eventDuration_2,
        },
        {
            handler = "cleanup",
            duration = 1,
        },
        {
            message = "Ok...If you want BETTER pets then jump!",
            duration = messageDuration,
        },
        {
            message = "Remember, eggs will spawn at the hide spots in the arena!",
            duration = messageDuration,
        },
        {
            message = "Alright! I'm gonna drop the Bully Pet Egg!",
            duration = messageDuration,
        },
        {
            handler = "spawnPets",
            petEggId = "4",
            duration = 1,
        },
        {
            duration = 0.5 * eventDuration_2,
        },
        {
            message = "Keep gathering these eggs! Soon better eggs will spawn!",
            duration = messageDuration,
        },
        {
            duration = 0.5 * eventDuration_2,
        },
        {
            handler = "cleanup",
            duration = 1,
        },
        {
            message = "Ok...If you want the final EVENT Egg then jump!",
            duration = messageDuration,
        },
        {
            message = "This Egg is only available in this event...do you want it?",
            duration = messageDuration,
        },
        {
            message = "Alright! I'm gonna drop the EVENT Pet Egg!",
            duration = messageDuration,
        },
        {
            handler = "spawnPets",
            petEggId = "8",
            duration = 1,
        },
        {
            duration = 0.5 * eventDuration_2,
        },
        {
            message = "Keep gathering these pets!",
            duration = messageDuration,
        },
        {
            duration = 0.5 * eventDuration_2,
        },
        {
            handler = "cleanup",
            duration = 1,
        },
        {
            message = "Event is over! A new event will start soon!",
            duration = messageDuration,
        },
}

return module