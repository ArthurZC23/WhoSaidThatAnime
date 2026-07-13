local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local module = {}

function module.handler(_, _, playerState, productData)
    local checkPos = playerState:get(S.Session, "Checkpoint").pos
    if not checkPos then return end

    do
        local action = {
            name="resetCheckpoint",
            purchasedCheckpoint = true,
        }
        playerState:set(S.Session, "Checkpoint", action)
    end

    local char = playerState.player.Character
    if not char then return end
    char:PivotTo(CFrame.new(checkPos))
end

return module