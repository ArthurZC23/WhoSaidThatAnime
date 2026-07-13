local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local InstanceDebounce = Mod:find({"Debounce", "InstanceDebounce"})
local Promise = Mod:find({"Promise", "Promise"})

local TrapS = {}
TrapS.__index = TrapS
TrapS.className = "Trap"
TrapS.TAG_NAME = TrapS.className

TrapS.bag = {}

function TrapS.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, TrapS)

    if not self:getFields() then return end
    self:createRemotes()
    self:handleToucher()

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function TrapS:handleToucher()
    self._maid:Add2(self.Toucher.Touched:Connect(InstanceDebounce.cooldownPerPlayer(
        function(player, char, hit)
            self.IgnorePlayersF = GaiaShared.getAttributeScope(self.RootModel, "IgnorePlayers")
            if self.IgnorePlayersF:GetAttribute(tostring(player.UserId)) then return end

            local charParts = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharParts", inst = char})
            if not charParts then return end

            local charProps = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharProps", inst = char})
            if not charProps then return end

            local propHumanoid = charProps.props[charParts.humanoid]
            local cause = "Stun"
            self._maid:Add2(function()
                propHumanoid:removeCause("WalkSpeed", cause)
                propHumanoid:removeCause("JumpPower", cause)
            end)
            propHumanoid:set("WalkSpeed", cause, 0)
            propHumanoid:set("JumpPower", cause, 0)
            do
                local prop = charProps.props[charParts.hrp]
                self._maid:Add2(function()
                    prop:removeCause("Anchored", cause)
                end)
                prop:set("Anchored", cause, true)
            end

            local basicToolId = self.RootModel:GetAttribute("BasicToolsId")
            local toolData = Data.Tools.BasicTools.BasicTools.idData[basicToolId]
            Promise.delay(toolData.stunTime):finally(function()
                self.RootModel:Destroy()
            end)

            self.MView1:Destroy()
            for i, desc in ipairs(self.MView2:GetDescendants()) do
                if not desc:IsA("BasePart") then continue end
                desc.Transparency = 0
            end

            self._maid:Remove("Touch")
        end,
        0.2
    )), "Touch")
end

function TrapS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.RootModel, {
        events = {},
        functions = {},
    }))
end

function TrapS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            self.MView1 = ComposedKey.getFirstDescendant(self.RootModel, {"Model", "MView1"})
            if not self.MView1 then return end

            self.MView2 = ComposedKey.getFirstDescendant(self.RootModel, {"Model", "MView2"})
            if not self.MView2 then return end

            self.Skeleton = ComposedKey.getFirstDescendant(self.RootModel, {"Skeleton"})
            if not self.Skeleton then return end

            self.Toucher = ComposedKey.getFirstDescendant(self.Skeleton, {"Toucher"})
            if not self.Toucher then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
    })
    return ok
end

function TrapS:Destroy()
    self._maid:Destroy()
end

return TrapS