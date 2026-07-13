local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local localPlayer = Players.LocalPlayer

local Bindables = ReplicatedStorage.Bindables

local module = {}

-- Invite friends
module["1"] = function(kwargs)
    print("1")
    local ok, canSend = pcall(function()
        print("2")
        return SocialService:CanSendGameInviteAsync(localPlayer)
    end)

    print(ok, canSend)
    if ok and canSend then
        print("3")
        local inviteOptions = Instance.new("ExperienceInviteOptions")
        inviteOptions.PromptMessage = "Invite Friends for Game Boost!"
        SocialService:PromptGameInvite(localPlayer, inviteOptions)
    elseif not ok then
        print("4")
        warn(canSend)
    end
end

return module