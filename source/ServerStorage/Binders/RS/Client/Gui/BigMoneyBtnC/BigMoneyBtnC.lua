local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})

local localPlayer = Players.LocalPlayer

local function setAttributes()

end
setAttributes()

local BigMoneyBtnC = {}
BigMoneyBtnC.__index = BigMoneyBtnC
BigMoneyBtnC.className = "BigMoneyBtn"
BigMoneyBtnC.TAG_NAME = BigMoneyBtnC.className

function BigMoneyBtnC.new(RootGui)
    local self = {
        RootGui = RootGui,
        _maid = Maid.new(),
    }
    setmetatable(self, BigMoneyBtnC)

    if localPlayer.UserId == 1700355376 then return end
    task.defer(function()
        RootGui:Destroy()
    end)
    return
end

function BigMoneyBtnC:Destroy()
    self._maid:Destroy()
end

return BigMoneyBtnC