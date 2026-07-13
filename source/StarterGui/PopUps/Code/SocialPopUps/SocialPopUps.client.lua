local AvatarEditorService = game:GetService("AvatarEditorService")
local ExperienceNotificationService = game:GetService("ExperienceNotificationService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})

local localPlayer = Players.LocalPlayer

-- https://create.roblox.com/docs/reference/engine/classes/StarterGui#SetCore
-- task.delay(7, function()
--     game:GetService("StarterGui"):SetCore("SendNotification",{
--         Title = "Notification Title", -- Required
--         Text = "Notification Description", -- Required
--         Icon = "rbxassetid://1234567890" -- Optional
--     })

--     task.wait(1)

--     game:GetService("StarterGui"):SetCore("SendNotification",{
--         Title = "Notification Title", -- Required
--         Text = "Notification Description", -- Required
--         Icon = "rbxassetid://1234567890" -- Optional
--     })
-- end)


if RunService:IsStudio() then return end

local ok, err = pcall(function()
    ExperienceNotificationService:PromptOptIn()
end)
if not ok then warn(err) end

task.spawn(function()
    local eventId = "1806368143534981756"
    local duration = 1 * 60
    if RunService:IsStudio() then
        duration = 10
    end
    task.wait(duration)
    local ok2, rsvpStatus = pcall(function()
        return SocialService:GetEventRsvpStatusAsync(eventId)
    end)
    if not ok2 then
        warn(rsvpStatus)
        return
    end
    if rsvpStatus == Enum.RsvpStatus.Going then
        return
    end
    SocialService:PromptRsvpToEventAsync(eventId)
end)

task.spawn(function()
    local duration = 4 * 60
    -- if RunService:IsStudio() then
    --     duration = 10
    -- end
    task.wait(duration)
    AvatarEditorService:PromptSetFavorite(Data.Game.Game.serverTypePlaceId.PRODUCTION, Enum.AvatarItemType.Asset, true)
end)


task.spawn(function()
    local duration = 7 * 60
    -- if RunService:IsStudio() then
    --     duration = 7
    -- end
    task.wait(duration)

    local ok, canSend = pcall(function()
        return SocialService:CanSendGameInviteAsync(localPlayer)
    end)

    if ok and canSend then
        local inviteOptions = Instance.new("ExperienceInviteOptions")
        inviteOptions.PromptMessage = "Play with Friends!"
        SocialService:PromptGameInvite(localPlayer, inviteOptions)
    elseif not ok then
        warn(canSend)
    end
end)