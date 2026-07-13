local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local TableUtils = Mod:find({"Table", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Promise = Mod:find({"Promise", "Promise"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local ButtonsUx = require(ReplicatedStorage.Ux.Buttons)
local GuiClasses = Mod:find({"Gui", "GuiClasses"})

local localPlayer = Players.LocalPlayer
local ClientSherlock = Mod:find({"Sherlocks", "Client"})
local pageManager = ClientSherlock:find({"PageManager", "FrontPage"})

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")
local GuiFrame = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="GuiFrame"})
local CurrentWalkSpeed = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="CurrentWalkSpeed"})
local MaxWalkSpeed = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="MaxWalkSpeed"})
local CodeInput = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="CodeInput"})

local View = {}
View.__index = View
View.className = "SetWalkSpeedView"
View.TAG_NAME = View.className

local function setAttributes()

end
setAttributes()

function View.new(controller)
    local self = {
        _maid = Maid.new(),
        controller = controller,
    }
    setmetatable(self, View)
    if not self:getFields() then return end

    return self
end

function View:textBoxNumberOnly()
    local maid = Maid.new()

    maid:Add(function()
        self.lastValidStr = ""
    end)
    self.lastValidStr = ""
    CodeInput.Text = self.lastValidStr
    maid:Add(CodeInput:GetPropertyChangedSignal("Text"):Connect(function()
        local numberStr = tostring(tonumber(CodeInput.Text))
        if numberStr then
            self.lastValidStr = numberStr
        else
            CodeInput.Text = self.lastValidStr
        end
    end))

    return maid
end

function View:setGui()
    local maid = Maid.new()
    local playerState = self.controller.playerState
    do
        local function update()
            local state = playerState:get(S.Stores, "Upgrades")
            local speed = localPlayer:GetAttribute("playerCustomSpeed") or state.ups.Speed
            CurrentWalkSpeed.Text = ("Current WalkSpeed: %s"):format(speed)
        end
        self._maid:Add(localPlayer:GetAttributeChangedSignal("playerCustomSpeed"):Connect(update))
        update()
    end
    do
        local function update(state)
            MaxWalkSpeed.Text = ("Max WalkSpeed: %s"):format(state.ups.Speed)
        end
        self._maid:Add(playerState:getEvent(S.Stores, "Upgrades", "setSpeed"):Connect(update))
        local state = playerState:get(S.Stores, "Upgrades")
        update(state)
    end
    return maid
end

local ViewUtils = Mod:find({"Gui", "ViewUtils"})
function View:open()
    local maid = self._maid:Add2(Maid.new(), "Open")
    maid:Add2(self:setGui())
    maid:Add2(self:textBoxNumberOnly())
    maid:Add2(ViewUtils.open(self, GuiFrame, pageManager))
end

function View:close()
    ViewUtils.close(self)
end

local BinderUtils = Mod:find({"Binder", "Utils"})
function View:getFields()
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

function View:Destroy()
    self._maid:Destroy()
end

return View