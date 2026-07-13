local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local TweenSpinUpAndDown = Mod:find({"Tween", "Commons", "SpinUpAndDown"})
local TweenFloatAndFade = Mod:find({"Tween", "Commons", "FloatAndFade"})
local FxUtils = Mod:find({"MBay", "FxUtils"})

local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings


local MoneyToucheableC = {}
MoneyToucheableC.__index = MoneyToucheableC
MoneyToucheableC.TAG_NAME = "MoneyToucheable"

MoneyToucheableC.bag = {}

function MoneyToucheableC.new(RootModel)
	local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
	setmetatable(self, MoneyToucheableC)

    if not self:getFields() then return end
    self:spin()
    self:handleTouch()

	return self
end

function MoneyToucheableC:spin()
    local maid = self._maid:Add2(Maid.new(), "Spin")
    self.spinTweens = maid:Add(TweenSpinUpAndDown.new({
        inst = self.Pp,
        cf0 = self.RootModel:GetPivot(),
        yOffset = 1.5,
    }))
    self.spinTweens:runTweens()
end

local LocalDebounce = Mod:find({"Debounce", "Local"})
local CollectionService = game:GetService("CollectionService")

function MoneyToucheableC:handleTouch()
    local maid = self._maid:Add2(Maid.new(), "Touch")
    local biggestAxis = 0.5 * math.max(self.Pp.Size.X, self.Pp.Size.Y, self.Pp.Size.Z)

    local function onTouch()
        self._maid:Remove("Spin")

        local GetMoneyRE = ComposedKey.getEvent(self.RootModel, "GetMoney")
        if not GetMoneyRE then return end
        GetMoneyRE:FireServer()

        local UxRootModel = self.RootModel:Clone()
        for _, tag in ipairs(UxRootModel:GetTags()) do
            UxRootModel:RemoveTag(tag)
        end

        UxRootModel.Parent = workspace.Tmp
        FxUtils.hideModel(self.RootModel)

        local ShineParticles = ComposedKey.getFirstDescendant(UxRootModel, {"A0", "ShineParticles"})
        if ShineParticles then
            ShineParticles:Emit(10)
        end
        local MoneyToucheableParticles = ComposedKey.getFirstDescendant(UxRootModel, {"A0", "MoneyToucheableParticles"})
        if MoneyToucheableParticles then
            MoneyToucheableParticles:Emit(3)
        end

        self.tweenFloatAndFade = self._maid:Add(TweenFloatAndFade.new({
            inst = UxRootModel.Skeleton.Pp,
            cf0 = self.RootModel:GetPivot(),
            yOffset = 2,
        }))

        self.tweenFloatAndFade:runTweens({
            onCompleteCb = function()
                UxRootModel:Destroy()
            end
        })
    end

    self._maid:Add2(self.Pp.Touched:Connect(
		LocalDebounce.playerExecutionCooldown(
            function(player, char, hit)
                if (hit.Position - self.Pp.Position).Magnitude > 2 * biggestAxis + 10 then return end
                self._maid:Remove("Touch")
                onTouch()
            end,
            0.2
        )
    ), "Touch")
end

local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function MoneyToucheableC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.Pp = ComposedKey.getFirstDescendant(self.RootModel, {"Skeleton", "Pp"})
            if not self.Pp then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function MoneyToucheableC:Destroy()
    self._maid:Destroy()
end

return MoneyToucheableC