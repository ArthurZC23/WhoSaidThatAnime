local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Cronos = Mod:find({"Cronos", "Cronos"})

local module = {}

function module.handler(_, _, playerState, productData)
    local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
    local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})
    local collGameState = gameState:get(S.Session, "Collectables")
    local t0 = collGameState.t1 or Cronos:getTime()
    local duration = 15 * 60
    if Data.Engine.Engine.gameConfig.serverLuckDuration then
        duration = Data.Engine.Engine.gameConfig.serverLuckDuration
    end
    local luck = collGameState.luck
    if tonumber(luck) < tonumber(productData.luck) then
        luck = productData.luck
    end
    do
        local action = {
            name = "setLuck",
            luck = luck,
            t1 = t0 + duration,
            ux = true,
        }
        gameState:set(S.Session, "Collectables", action)
    end
end

return module