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
local RegionName = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="RegionName"})

local localPlayer = Players.LocalPlayer

local Controller = {}
Controller.__index = Controller
Controller.className = "RegionController"
Controller.TAG_NAME = Controller.className

function Controller.new(charGuis)
    local self = {
        _maid = Maid.new(),
        charGuis = charGuis,
    }
    setmetatable(self, Controller)
    if not self:getFields() then return end
    self:handleGui()
    return self
end

function Controller:handleGui()
    local charState = self.charGuis.charState
    local function update(state, action)
        RegionName.Text = ("%s"):format(action.Text)
    end
    charState:getEvent(S.Session, "Regions", "SetRegionView"):Connect(update)
end

function Controller:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local bindersData = {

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

