local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local module = {}

local BigTable = Mod:find({"BigTable", "BigTable"})
function module.handler(_, _, playerState, productData)
    local targets = BigTable.get(("DevProductTargets_%s"):format(playerState.player.UserId), productData.target)
    if not next(targets) then return end

    BigTable.delete(("DevProductTargets_%s"):format(playerState.player.UserId),  productData.target)
    local targetPlayerState = targets[1]

    do
        local action = {
            name = "setLock",
        }
        targetPlayerState:set(S.Session, "Bases", action)
    end

    do
        local action = {
            name = "playSfx",
            sfx = "ChaChing",
        }
        playerState:set(S.Session, "Ux", action)
    end

    do
        local action = {
            name = "playSfx",
            sfx = "Alarm",
        }
        targetPlayerState:set(S.Session, "Ux", action)
    end

    if targetPlayerState.player ~= playerState.player then
        NotificationStreamRE:FireClient(targetPlayerState.player,
            {
                Text = (("%s broke into your base!"):format(playerState.player.Name)),
            },
            {
                Root = "BottomCenter",
            }
        )
    end

end

return module