local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local Data = Mod:find({"Data", "Data"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local S = Data.Strings.Strings
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})

local localPlayer = Players.LocalPlayer

local gui = script:FindFirstAncestorWhichIsA("LayerCollector")
local SubmitFr = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="SubmitFr"})
local ResetFr = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="ResetFr"})
local CodeInput = SharedSherlock:find({"EzRef", "Get"}, {inst=gui, refName="CodeInput"})

local RootF = script.Parent
local View = require(ComposedKey.getAsync(RootF, {"CharView"}))

local Controller = {}
Controller.__index = Controller
Controller.className = "SetWalkSpeedController"

function Controller.new(charGuis)
    local self = {
        _maid = Maid.new(),
        charGuis = charGuis,
        char = charGuis.char,
    }
    setmetatable(self, Controller)
    if not self:getFields() then return end
    self._maid:Add(self:handleResetWalkSpeedBtn())
    self._maid:Add(self:handleSubmitBtn())
    self.view = self._maid:Add(View.new(self))

    return self
end

function Controller:handleResetWalkSpeedBtn(btn)
    local maid = Maid.new()

    maid:Add(ResetFr.Btn.Activated:Connect(function()
        local SetWalkSpeedRE = ComposedKey.getEvent(self.char, "SetWalkSpeed")
        if not SetWalkSpeedRE then return end
        SetWalkSpeedRE:FireServer({reset = true})
    end))

    return maid
end

function Controller:handleSubmitBtn(btn)
    local maid = Maid.new()

    maid:Add(SubmitFr.Btn.Activated:Connect(function()
        local walkSpeed = tonumber(CodeInput.Text)
        if not walkSpeed then return end
        local SetWalkSpeedRE = ComposedKey.getEvent(self.char, "SetWalkSpeed")
        if not SetWalkSpeedRE then return end
        SetWalkSpeedRE:FireServer({walkSpeed=walkSpeed})
    end))

    return maid
end

function Controller:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", localPlayer},
                {"CharState", self.charGuis.char},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end
            local remotes = {

            }
            local root = self.charGuis.char
            if not BinderUtils.addRemotesToTable(self, root, remotes) then return end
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