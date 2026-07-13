local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local ViewUtils = Mod:find({"Gui", "ViewUtils"})

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")
local GuiFrame = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="GuiFrame"})
local SettingsToggleProto = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="SettingsToggleProto"})
local Container = SettingsToggleProto.Parent
SettingsToggleProto.Parent = nil

local localPlayer = Players.LocalPlayer
local ClientSherlock = Mod:find({"Sherlocks", "Client"})
local pageManager = ClientSherlock:find({"PageManager", "FrontPage"})

local View = {}
View.__index = View
View.className = "SettingsView"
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

local TweenService = game:GetService("TweenService")
function View:createGuis()
    local maid = Maid.new()

    local playerState = self.controller.playerState
    local initSettingsState = playerState:get(S.Stores, "Settings")

    maid:Add2(function()
        self.Settings = {}
    end)
    self.Settings = {}

    maid:Add2(playerState:getEvent(S.Stores, "Settings", "toggle"):Connect(function(state, action)
        local _gui = self.Settings[action.key]
        if not _gui then return end

        local Knob = _gui.KnobBtn.KnobSpace.Knob
        local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
        local goal
        local goal2
        if action.value then
            goal = {
                Position = UDim2.fromScale(0.95, 0.5),
                AnchorPoint = Vector2.new(1, 0.5),
            }
            goal2 = {
                BackgroundColor3 = Color3.fromRGB(7, 238, 142),
            }
        else
            goal = {
                Position = UDim2.fromScale(0.05, 0.5),
                AnchorPoint = Vector2.new(0, 0.5),
            }
            goal2 = {
                BackgroundColor3 = Color3.fromRGB(250, 77, 49),
            }
        end
        local tween = TweenService:Create(Knob, tweenInfo, goal)
        maid:Add2(tween.Completed:Connect(function()
            local tweenInfo2 = TweenInfo.new(0.1, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
            local tween2 = TweenService:Create(Knob, tweenInfo2, goal2)
            tween2:Play()
        end))

        tween:Play()
    end))

    for name, data in pairs(Data.Settings.Settings.nameData) do
        local _gui
        if data._type == "toogle" then
            self.Settings[name] = _gui
            _gui = maid:Add(SettingsToggleProto:Clone())
            _gui.Header.Text = data.Header.Text
            _gui.Description.Text = data.Description.Text
            local KnobBtn = _gui.KnobBtn
            local Knob = _gui.KnobBtn.KnobSpace.Knob

            if initSettingsState.config[name] then
                Knob.BackgroundColor3 = Color3.fromRGB(7, 238, 142)
                Knob.Position = UDim2.fromScale(0.95, 0.5)
                Knob.AnchorPoint = Vector2.new(1, 0.5)
            else
                Knob.BackgroundColor3 = Color3.fromRGB(250, 77, 49)
                Knob.Position = UDim2.fromScale(0.05, 0.5)
                Knob.AnchorPoint = Vector2.new(0, 0.5)
            end

            maid:Add2(KnobBtn.Activated:Connect(function()
                local SetSettingsRE = ComposedKey.getEvent(localPlayer, "SetSettings")
                if not SetSettingsRE then return end
                local settingsState = playerState:get(S.Stores, "Settings")
                local oldValue = settingsState.config[name]
                SetSettingsRE:FireServer({
                    config = name,
                    v = not oldValue,
                })
            end))
        end

        self.Settings[name] = _gui
        _gui.LayoutOrder = data.LayoutOrder
        _gui.Name = name
        _gui.Visible = true
        _gui.Parent = Container
    end

    return maid
end

pageManager:addGui(GuiFrame)
function View:open(kwargs)
    local maid = self._maid:Add2(Maid.new(), "Open")

    maid:Add(self:createGuis())
    maid:Add(ViewUtils.open(self, GuiFrame, pageManager))
end

function View:close()
    ViewUtils.close(self)
end

function View:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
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