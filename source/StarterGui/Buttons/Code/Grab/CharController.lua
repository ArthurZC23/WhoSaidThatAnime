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
local DropFr = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="DropFr"})
local DropBtn = DropFr:WaitForChild("Btn")

local localPlayer = Players.LocalPlayer

local Controller = {}
Controller.__index = Controller
Controller.className = "GrabController"
Controller.TAG_NAME = Controller.className

function Controller.new(charGuis)
    local self = {
        _maid = Maid.new(),
        charGuis = charGuis,
        player = charGuis.player,
        char = charGuis.char,
    }
    setmetatable(self, Controller)
    if not self:getFields() then return end
    self:handleGrabWhileNotSurfing()

    return self
end

function Controller:handleGrabWhileNotSurfing()
    local charState = self.charGuis.charState
    local function setButton()
        local maid = self._maid:Add2(Maid.new(), "Button")
        local collState = charState:get(S.Session, "Collectables")
        local isSurfing = self.char:GetAttribute("isSurfing")
        if isSurfing then return end
        if next(collState.grabs) == nil then return end
        maid:Add2(function()
            DropFr.Visible = false
        end)
        DropFr.Visible = true
        maid:Add2(DropBtn.Activated:Connect(function()
            local CollectableDroppedRE = ComposedKey.getEvent(self.char, "CollectableDropped")
            if not CollectableDroppedRE then return end
            CollectableDroppedRE:FireServer()
        end))
    end

    self._maid:Add(self.char:GetAttributeChangedSignal("isSurfing"):Connect(setButton))
    self._maid:Add2(charState:getEvent(S.Session, "Collectables", "stopGrab"):Connect(setButton))
    self._maid:Add2(charState:getEvent(S.Session, "Collectables", "startGrab"):Connect(setButton))
    setButton()
end

function Controller:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local char = localPlayer.Character
            if not (char and char.Parent) then return end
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

