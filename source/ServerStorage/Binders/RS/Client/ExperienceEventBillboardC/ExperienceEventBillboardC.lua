
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})

local localPlayer = Players.LocalPlayer

local ExperienceEventBillboardC = {}
ExperienceEventBillboardC.__index = ExperienceEventBillboardC
ExperienceEventBillboardC.className = "ExperienceEventBillboard"
ExperienceEventBillboardC.TAG_NAME = ExperienceEventBillboardC.className

function ExperienceEventBillboardC.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, ExperienceEventBillboardC)

    if not self:getFields() then return end
    self:handleEvent()

    return self
end

local SocialService = game:GetService("SocialService")
function ExperienceEventBillboardC:handleEvent()
    local ok, rsvpStatus = pcall(function()
        return SocialService:GetEventRsvpStatusAsync(self.eventId)
    end)
    if not ok then
        warn(rsvpStatus)
        return
    end
    if rsvpStatus == Enum.RsvpStatus.Going then
        self.ProximityPrompt:Destroy()
        return
    end
    self._maid:Add2(self.ProximityPrompt.Triggered:Connect(function()
        local newRsvpStatus = SocialService:PromptRsvpToEventAsync(self.eventId)
        if newRsvpStatus == Enum.RsvpStatus.Going then
            self.ProximityPrompt:Destroy()
        end
    end))
end

function ExperienceEventBillboardC:getFields()
    return WaitFor.GetAsync({
        getter=function()

            self.eventId = self.RootModel:GetAttribute("eventId")
            if not self.eventId then return end

            self.ProximityPrompt = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="ProximityPrompt"})
            if not self.ProximityPrompt then return end

            local bindersData = {
                {"PlayerState", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return localPlayer.Parent
        end,
        cooldown=nil
    })
end

function ExperienceEventBillboardC:Destroy()
    self._maid:Destroy()
end

return ExperienceEventBillboardC