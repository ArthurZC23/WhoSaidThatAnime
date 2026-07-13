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

local function setAttributes()

    if RunService:IsStudio() then

    end
end
setAttributes()

local GlobalChatS = {}
GlobalChatS.__index = GlobalChatS
GlobalChatS.className = "GlobalChat"
GlobalChatS.TAG_NAME = GlobalChatS.className

function GlobalChatS.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, GlobalChatS)

    if not self:getFields() then return end
    self:handleGlobalChat()

    return self
end

local MessagingService = game:GetService("MessagingService")
function GlobalChatS:handleGlobalChat()
    local topic = "GlobalChat"
    MessagingService:SubscribeAsync(topic, function(message)
        local stringMsg = message.Data
        NotificationStreamRE:FireAllClients({
                Text = ("%s"):format(stringMsg),
                TextColor3 = Color3.fromRGB(255, 255, 255),
            },
            {
                Root = "TopCenter",
            }
        )
    end)
end

function GlobalChatS:getFields()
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

function GlobalChatS:Destroy()
    self._maid:Destroy()
end

return GlobalChatS