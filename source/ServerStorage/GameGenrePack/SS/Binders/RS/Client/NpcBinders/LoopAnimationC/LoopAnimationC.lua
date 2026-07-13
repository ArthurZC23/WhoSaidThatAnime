local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})

local LoopAnimationC = {}
LoopAnimationC.__index = LoopAnimationC
LoopAnimationC.className = "LoopAnimation"
LoopAnimationC.TAG_NAME = LoopAnimationC.className

function LoopAnimationC.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, LoopAnimationC)

    if not self:getFields() then return end
    self:runAnimation()

    return self
end

function LoopAnimationC:runAnimation()
    local Animation = GaiaShared.create("Animation", {
        AnimationId = ("rbxassetid://%s"):format(self.animationId),
        Parent = self.hrp,
    })

    local track = self._maid:Add2(self.animator:LoadAnimation(Animation))
    track:Play()
end


function LoopAnimationC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            self.hrp = ComposedKey.getFirstDescendant(self.char, {"HumanoidRootPart"})
            if not self.hrp then return end

            self.animator = ComposedKey.getFirstDescendant(self.char, {"Humanoid", "Animator"})
            if not self.animator then return end

            self.animationId = self.char:GetAttribute("animationId")
            if not self.animationId then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=1
    })
    return ok
end

function LoopAnimationC:Destroy()
    self._maid:Destroy()
end

return LoopAnimationC