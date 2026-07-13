local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local TopbarIcon = Mod:find({"TopbarPlus", "Icon"})


local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local localPlayer = Players.LocalPlayer

local PlayerTopbarC = {}
PlayerTopbarC.__index = PlayerTopbarC
PlayerTopbarC.TAG_NAME = "PlayerTopbar"

function PlayerTopbarC.new(player)
    if localPlayer ~= player then return end
	local self = {
        _maid = Maid.new(),
        player = player,
    }
	setmetatable(self, PlayerTopbarC)

    if not self:getFields() then return end
    self:setTopbar()

	return
end

local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
function PlayerTopbarC:setTopbar()
    self.Icons = {}
    for name, data in pairs(Data.Topbar.Topbar.nameData) do
        local Icon = TopbarIcon.new()
        for _, _d in ipairs(data.init) do
            Icon[_d.method](Icon, unpack(_d.args))
        end
        self.Icons[name] = Icon
    end

    self.Icons.Settings.selected:Connect(function()
        local openBtnLikeEvent = SharedSherlock:find({"Bindable", "sync"}, {root=ReplicatedStorage, signal="Settings"})
        if not openBtnLikeEvent then
            return
        end
        openBtnLikeEvent:Fire(true)
    end)

    self.Icons.OtherGames.selected:Connect(function()
        local openBtnLikeEvent = SharedSherlock:find({"Bindable", "sync"}, {root=ReplicatedStorage, signal="OtherGames"})
        if not openBtnLikeEvent then
            return
        end
        openBtnLikeEvent:Fire(true)
    end)
end

local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PlayerTopbarC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", localPlayer},
                {"PlayerGuis", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=nil
    })
end

function PlayerTopbarC:Destroy()
    self._maid:Destroy()
end

return PlayerTopbarC