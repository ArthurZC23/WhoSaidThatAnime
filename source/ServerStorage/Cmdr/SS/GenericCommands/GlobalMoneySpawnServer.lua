local MessagingService = game:GetService("MessagingService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

return function (context, moneyValue, duration)
    local topic = "MoneySpawn"

    local ok, err = pcall(function()
        return MessagingService:PublishAsync(topic, {moneyValue, duration})
    end)
    if not ok then warn(tostring(err)) end

	return true
end