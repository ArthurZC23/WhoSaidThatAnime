local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local Promise = Mod:find({"Promise", "Promise"})

local function setAttributes()

    if RunService:IsStudio() then

    end
end
setAttributes()

local FlashEventV2S = {}
FlashEventV2S.__index = FlashEventV2S
FlashEventV2S.className = "FlashEventV2"
FlashEventV2S.TAG_NAME = FlashEventV2S.className

function FlashEventV2S.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, FlashEventV2S)

    -- if Data.Engine.Engine.gameConfig.blockAdminEvent then return end
    if not self:getFields() then return end
    self._maid:Add2(Promise.try(function()
        self:handleFlashEvent()
    end))

    return self
end

function FlashEventV2S:handleFlashEvent()
    for _, d in ipairs(Data.AdminEvents.Flash.FlashData.data) do
        -- if RunService:IsStudio() then break end
        if self._maid.isDestroyed then return end -- Early exit on studio
        if d.message then
            NotificationStreamRE:FireAllClients({
                    Text = ("Admin - %s"):format(d.message),
                    TextColor3 = Color3.fromRGB(255, 255, 0),
                },
                {
                    Root = "TopCenter",
                    lifetime = d.duration,
                }
            )
        end
        if d.handler then
            self[d.handler](self, d)
        end
        if d.duration then
            task.wait(d.duration)
        end
    end
    self.GameEventManager.SequenceOfEventsFinishedSE:Fire()
end

function FlashEventV2S:setFlashBuff(data)
    local maid = self._maid:Add2(Maid.new(), "FlashBuff")

    maid:Add2(function()
        for _, player in ipairs(Players:GetPlayers()) do
            player:SetAttribute("flashId", nil)
            local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = player})
            if playerState then
                local action = {
                    name = "removeTag",
                    tag = "CharFlashAdmin",
                }
                playerState:set(S.Session, "CharTags", action)
            end
        end
    end)

    local function update(player)
        player:SetAttribute("flashId", data.flashId)
        maid:Add2(WaitFor.BObj(player, "PlayerState")
        :andThen(function(playerState)
            do
                local action = {
                    name = "addTag",
                    tag = "CharFlashAdmin",
                }
                playerState:set(S.Session, "CharTags", action)
            end
        end))
    end
    maid:Add2(Players.PlayerAdded:Connect(update))
    for _, player in ipairs(Players:GetPlayers()) do
        update(player)
    end
end

function FlashEventV2S:cleanup()
    self._maid:Remove("FlashBuff")
    self._maid:Remove("startChallenge")
end

function FlashEventV2S:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()

            local Devices = ReplicatedStorage.Devices
            self.GameEventManager = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "GameEventManager", inst = Devices.GameEventManager})
            if not self.GameEventManager then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
    })
    return ok
end

function FlashEventV2S:Destroy()
    self._maid:Destroy()
end

return FlashEventV2S