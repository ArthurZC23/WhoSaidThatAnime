local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Cronos = Mod:find({"Cronos", "Cronos"})
local Promise = Mod:find({"Promise", "Promise"})

local debounce = {}

function debounce.remotesCooldownPerPlayer(func, timeInterval, kwargs)
    assert(timeInterval ~= nil, "Time interval cannot be nil")
    kwargs = kwargs or {}
    local playersIgnoreList = {}
    return function(player, ...)
        if not player:IsA("Player") then return end
        if playersIgnoreList[player] == nil then
            playersIgnoreList[player] = true
            local promise = func(player, ...)
            if kwargs.timeout then
                promise = promise:timeout(kwargs.timeout)
            end
            promise = promise
            :andThen(function()
                Promise.delay(timeInterval)
            end)
            :catch(function(err)
                warn(tostring(err))
            end)
            :finally(function()
                playersIgnoreList[player] = nil
            end)
        elseif playersIgnoreList[player] and kwargs.playerIgnoredCallback then
            kwargs.playerIgnoredCallback()
        end
    end
end

return debounce