local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local NumberFormatter = Mod:find({"Formatters", "NumberFormatter"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")
local RebirthFr = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="RebirthFr"})
local NotificationFr = SharedSherlock:find({"EzRef", "Get"}, {inst=RebirthFr, refName="NotificationFr"})
local NotificationText = SharedSherlock:find({"EzRef", "Get"}, {inst=RebirthFr, refName="NotificationText"})

local localPlayer = Players.LocalPlayer

local Controller = {}
Controller.__index = Controller
Controller.className = "RebirthNotificationController"
Controller.TAG_NAME = Controller.className

function Controller.new(playerGuis)
    local self = {
        _maid = Maid.new(),
        playerGuis = playerGuis,
        player = playerGuis.player,
    }
    setmetatable(self, Controller)
    if not self:getFields() then return end
    self:handleNotification()
    return self
end

function Controller:handleNotification()
    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "Update")

        local rebirthState = self.playerState:get("Stores", "Rebirth")
        local currentRebirth = rebirthState.cur
        local nextRebirth = tostring(currentRebirth + 1)
        local nextRebirthData = Data.Rebirth.Rebirth.idData[nextRebirth]
        if not nextRebirthData then return end
        local money = state.current
        if money > nextRebirthData.price.Money_1.value then
            uMaid:Add2(function()
                NotificationFr.Visible = false
                NotificationText.Text = ""
            end)
            NotificationFr.Visible = true
            NotificationText.Text = "1"
        else

        end
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Money_1", "Update"):Connect(update))
    local state = self.playerState:get(S.Stores, "Money_1")
    update(state)
end

function Controller:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return gui.Parent
        end,
        cooldown=1
    })
    return ok
end

function Controller:Destroy()
    self._maid:Destroy()
end

return Controller

