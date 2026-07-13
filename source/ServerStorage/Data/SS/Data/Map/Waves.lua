local ReplicatedStorage = game:GetService("ReplicatedStorage")

local module = {}

module.killeBlockViewName = "Wave"
module.killeBlockViewNamePlural = "Waves"

module.rarityOdds = {
    ["SuperSlow"] = 25e-2, -- 15
    ["Slow"] = 25e-2, -- 9
    ["Medium"] = 25e-2, -- 8 -- fast dqeuence of 8
    ["Fast"] = 15e-2, -- 5
    ["SuperFast"] = 10e-2, -- 9
}

-- 21 -- 2min

module.nameData = {
    ["SuperSlow"] = {
        viewName = "SUPER SLOW",
        emoji = "😃",
        waveColor = Color3.fromRGB(9, 137, 207),
        uiGradient = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHex("#0989cf")),
            ColorSequenceKeypoint.new(1, Color3.fromHex("#b3b8cf")),
        }),
        speed = 60,
    },
    ["Slow"] = {
        viewName = "SLOW",
        emoji = "🙂",
        waveColor = Color3.fromHex("#80bbdb"),
        uiGradient = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHex("#80bbdb")),
            ColorSequenceKeypoint.new(1, Color3.fromHex("#c8d4db")),
        }),
        speed = 80,
    },
    ["Medium"] = {
        viewName = "MEDIUM",
        emoji = "😐",
        waveColor = Color3.fromRGB(75, 151, 75),
        uiGradient = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHex("#6df717")),
            ColorSequenceKeypoint.new(1, Color3.fromHex("#809776")),
        }),
        speed = 100,
    },
    ["Fast"] = {
        viewName = "FAST",
        emoji = "😡",
        waveColor = Color3.fromRGB(151, 0, 0),
        uiGradient = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 200, 200)),
        }),
        speed = 120,
    },
    ["SuperFast"] = {
        viewName = "SUPER FAST",
        emoji = "😈",
        waveColor = Color3.fromRGB(170, 0, 170),
        uiGradient = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromHex("#aa00aa")),
            ColorSequenceKeypoint.new(1, Color3.fromHex("#aa95a8")),
        }),
        speed = 140,

    },
}

for name, data in pairs(module.nameData) do
    data.Model = ReplicatedStorage.Assets.Models.Wave

    for i, desc in ipairs(data.Model:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        if desc.Name == "Toucher" then
            desc.Massless = false
            desc.CanTouch = true
        else
            desc.Massless = true
        end
        desc.CanCollide = false
        desc.Anchored = false
    end
end

return module