local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Promise = Mod:find({"Promise", "Promise"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")

local RootF = script:FindFirstAncestor("Code")
local BarsUtils = require(ComposedKey.getAsync(RootF, {"BarsUtils", "BarsUtils"}))

local View = {}
View.__index = View
View.className = "HealthView"
View.TAG_NAME = View.className

local function setAttributes()
    script:SetAttribute("VipColor", Color3.fromRGB(170, 170, 0))
end
setAttributes()

function View.new(controller)
    local self = {
        _maid = Maid.new(),
        controller = controller,
    }
    setmetatable(self, View)
    if not self:getFields() then return end
    self:open()

    return self
end

local ViewUtils = Mod:find({"Gui", "ViewUtils"})
function View:open()
    local maid = self._maid:Add2(Maid.new(), "Open")

    local charState = self.controller.charState
    local BarsData = Data.Bars.Bars
    local function update(state, action)
        local current = state["health"].current
        local max = state["health"].max
        -- print("Bar Type: ", action.barType)
        BarsUtils._update[("%s"):format(action.setType)](self, state, action, self.healthBarGui, current, max)

        if current < 0.35 * max then
            self.healthBarGui.Current.ImageColor3 = Color3.fromRGB(223, 10, 10)
        elseif current < 0.70 * max then
            self.healthBarGui.Current.ImageColor3 = Color3.fromRGB(226, 204, 0)
        else
            self.healthBarGui.Current.ImageColor3 = Color3.fromRGB(35, 162, 15)
        end
    end
    maid:Add(charState:getEvent(S.Session, "Bars", "setHealth"):Connect(update))

    local state = charState:get(S.Session, "Bars")
    local barState = state["health"]
    update(state, {
        setType = BarsData.setType.immediate,
        barType = "health",
        value = barState.current
    })

end

function View:close()
    ViewUtils.close(self)
end

function View:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            self.healthBarGui = SharedSherlock:find({"EzRef", "GetSync"}, {inst=gui, refName="HealthBar"})
            if not self.healthBarGui then return end

            return true
        end,
        keepTrying=function()
            return gui.Parent
        end,
        cooldown=1
    })
    return ok
end

function View:Destroy()
    self._maid:Destroy()
end

return View