local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local module = {}
function module.handler(_, _, playerState, productData)

    do
        local action = {
            name = "setAutoRestock",
            stockId = productData.stockId,
        }
        playerState:set(S.Stores, "Stocks", action)
    end
end

return module