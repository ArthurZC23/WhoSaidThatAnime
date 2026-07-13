local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local Promise = Mod:find({"Promise", "Promise"})

local function setAttributes()
    script:SetAttribute("omega", 3)
end
setAttributes()

local InflateDeflateGuiC = {}
InflateDeflateGuiC.__index = InflateDeflateGuiC
InflateDeflateGuiC.className = "InflateDeflateGui"
InflateDeflateGuiC.TAG_NAME = InflateDeflateGuiC.className

function InflateDeflateGuiC.new(RootGui)
    local self = {
        RootGui = RootGui,
        _maid = Maid.new(),
        on = false,
    }
    setmetatable(self, InflateDeflateGuiC)

    if not self:getFields() then return end
    self:handleUx()

    return self
end

function InflateDeflateGuiC:handleUx()
    self._maid:Add2(Promise.try(function()
        while true do
            self._maid:Remove("On")
            local offDuration = self.offDuration
            if RunService:IsStudio() then
                offDuration = 2
            end
            task.wait(offDuration)
            local maid = self._maid:Add2(Maid.new(), "On")
            local t = 0
            maid:Add(BigBen.every(1, "Heartbeat", "frame", true):Connect(function(_, timeStep)
                t += timeStep
                local omega =  script:GetAttribute("omega")
                local scale = self.minScale + (self.maxScale - self.minScale) * 0.5 * (1 + math.sin(omega * t - 0.5 * math.pi))
                self.RootGui.Size = UDim2.new(
                    self.originalSize.X.Scale * scale,
                    self.originalSize.X.Offset * scale,
                    self.originalSize.Y.Scale * scale,
                    self.originalSize.Y.Offset * scale
                )
            end))
            task.wait(self.onDuration)
        end
    end))
    self._maid:Add2(function()
        self.RootGui.Size = self.originalSize
    end)
end

function InflateDeflateGuiC:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            self.minScale = self.RootGui:GetAttribute("minScale")
            if not self.minScale then return end

            self.maxScale = self.RootGui:GetAttribute("maxScale")
            if not self.maxScale then return end

            self.onDuration = self.RootGui:GetAttribute("onDuration")
            if not self.onDuration then return end

            self.offDuration = self.RootGui:GetAttribute("offDuration")
            if not self.offDuration then return end

            self.originalSize = self.RootGui.Size

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.RootGui.Parent and self.RootGui:HasTag(InflateDeflateGuiC.TAG_NAME)
        end,
    })
    return ok
end

function InflateDeflateGuiC:Destroy()
    self._maid:Destroy()
end

return InflateDeflateGuiC