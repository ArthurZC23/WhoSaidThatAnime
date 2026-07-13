local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local Platforms = Mod:find({"Platforms", "Platforms"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local NotificationStreamSE = SharedSherlock:find({"Bindable", "async"}, {root=ReplicatedStorage, signal="NotificationStream"})

local MusicC = {}
MusicC.__index = MusicC
MusicC.className = "Music"
MusicC.TAG_NAME = MusicC.className

function MusicC.new(playerSettings)
    local self = {
        _maid = Maid.new(),
        player = playerSettings.player,
    }
    setmetatable(self, MusicC)
    if not self:getFields() then return end
    self:handleMusic()

    return self
end

local Bach = Mod:find({"Bach", "Bach"})
function MusicC:handleMusic()
    local function update(state)
        if state.config.Music then
            Bach:resume(nil, Bach.SoundTypes.Soundtrack)
        else
            Bach:pause(nil, Bach.SoundTypes.Soundtrack)
        end
    end
    self.playerState:getEvent(S.Stores, "Settings", "setMusic"):Connect(update)
end

function MusicC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end
            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=nil
    })
    return ok
end

function MusicC:Destroy()
    self._maid:Destroy()
end

return MusicC