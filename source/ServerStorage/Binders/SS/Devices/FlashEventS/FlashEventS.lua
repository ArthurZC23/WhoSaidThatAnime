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

local function setAttributes()

    if RunService:IsStudio() then

    end
end
setAttributes()

local FlashEventS = {}
FlashEventS.__index = FlashEventS
FlashEventS.className = "FlashEvent"
FlashEventS.TAG_NAME = FlashEventS.className

function FlashEventS.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, FlashEventS)

    if Data.Engine.Engine.gameConfig.blockAdminEvent then return end
    if not self:getFields() then return end
    self:handleConfig()

    return self
end

local BigBen = Mod:find({"Cronos", "BigBen"})
function FlashEventS:handleConfig()
    local startNow = false
    if RunService:IsStudio() then startNow = true end
    self._maid:Add(BigBen.every(60, "Heartbeat", "time_", startNow):Connect(function()
        self.flashEvent = true
        if RunService:IsStudio() then
            self.flashEvent = true
        end
        if self.flashEvent and not self.eventRunning then
            self:handleFlashEvent()
        end
    end))
end

function FlashEventS:handleFlashEvent()
    self.eventRunning = true
    local interval = Data.Engine.Engine.gameConfig.flashEventInterval or 10 * 60

    while self.flashEvent do
        workspace:SetAttribute("AdminEvent", true)
        if Data.Engine.Engine.gameConfig.flashEventSkipEventData then
            task.wait(1)
        else
            for _, d in ipairs(Data.AdminEvents.Flash.FlashData.data) do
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
                if d.duration then
                    task.wait(d.duration)
                end
                if d.handler then
                    self[d.handler](self, d)
                end
            end
        end
        workspace:SetAttribute("AdminEvent", nil)
        local minutes = math.floor(interval / 60)
        -- print("interval", interval)
        -- print("minutes", minutes)
        local _wait = Data.Engine.Engine.gameConfig.flashEventRealWait or 60
        for i = 1, minutes do
            -- print("Minutes: ", minutes + 1 - i)
            NotificationStreamRE:FireAllClients({
                    Text = ("Admin - %s"):format(("Next Flash Event starts in %s minutes"):format(minutes + 1 - i)),
                    TextColor3 = Color3.fromRGB(255, 255, 0),
                },
                {
                    Root = "TopCenter",
                }
            )
            task.wait(_wait)
        end
    end

    self.eventRunning = nil
end

local Players = game:GetService("Players")
function FlashEventS:setFlashBuff(data)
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

function FlashEventS:cleanup()
    self._maid:Remove("FlashBuff")
    self._maid:Remove("startChallenge")
end

function FlashEventS:startChallenge()
    local maid = self._maid:Add2(Maid.new(), "startChallenge")

    -- add tags to player
    -- tp to new place
    -- deal with apple
    -- deal with worm
    -- deal with boss worm
    -- deal with guns
end

function FlashEventS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
    })
    return ok
end

function FlashEventS:Destroy()
    self._maid:Destroy()
end

return FlashEventS