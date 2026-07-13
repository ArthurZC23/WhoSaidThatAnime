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
            name = "add",
            data = {
                _t = Data.Tools.ToolsTypes.nameData.MutatorItem.id,
                aId = productData.mutatorItemId,
            },
        }
        targetPlayerState:set(S.Stores, "Backpack", action)
    end
    do
        local action = {
            name = "playSfx",
            sfx = "ChaChing",
        }
        playerState:set(S.Session, "Ux", action)
    end


    local assetData = Data.Tools.MutatorItems.MutatorItems.idData[productData.mutatorItemId]
    if targetPlayerState.player ~= playerState.player then
        NotificationStreamRE:FireClient(targetPlayerState.player,
            {
                Text = (("%s gifted you a %s!"):format(playerState.player.Name, assetData.viewName)),
            },
            {
                Root = "TopCenter",
            }
        )
    end
end

return module