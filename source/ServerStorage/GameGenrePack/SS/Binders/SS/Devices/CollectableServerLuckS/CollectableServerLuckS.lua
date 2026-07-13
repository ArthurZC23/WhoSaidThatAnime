local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Sampler = Mod:find({"Math", "Sampler"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local BigBen = Mod:find({"Cronos", "BigBen"})

local function setAttributes()
    if RunService:IsStudio() then

    end
end
setAttributes()

local CollectableServerLuckS = {}
CollectableServerLuckS.__index = CollectableServerLuckS
CollectableServerLuckS.className = "CollectableServerLuck"
CollectableServerLuckS.TAG_NAME = CollectableServerLuckS.className

function CollectableServerLuckS.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, CollectableServerLuckS)

    if not self:getFields() then return end
    self:handleResetTimer()

    return self
end

local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})
local Cronos = Mod:find({"Cronos", "Cronos"})
function CollectableServerLuckS:handleResetTimer()
    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "Update")
        if not state.t1 then return end
        uMaid:Add2(BigBen.every(1, "Heartbeat", "time_", true):Connect(function()
            local t1 = gameState:get(S.Session, "Collectables").t1
            if not t1 then return end
            local timeLeft = t1 - Cronos:getTime()
            if timeLeft > 0 then return end
            do
                local action = {
                    name = "resetLuck",
                }
                gameState:set(S.Session, "Collectables", action)
            end
            uMaid:Remove("Timer")
        end), "Timer")
    end
    self._maid:Add2(gameState:getEvent(S.Session, "Collectables", "setLuck"):Connect(update))
    local state = gameState:get(S.Session, "Collectables")
    update(state)
end

function CollectableServerLuckS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()

            local Devices = ReplicatedStorage.Devices
            self.collectableUtils = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CollectableUtils", inst = Devices.CollectableUtils})
            if not self.collectableUtils then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
    })
    return ok
end

function CollectableServerLuckS:Destroy()
    self._maid:Destroy()
end

return CollectableServerLuckS