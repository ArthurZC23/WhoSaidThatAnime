local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Promise = Mod:find({"Promise", "Promise"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})

local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local MoneyToucheableS = {}
MoneyToucheableS.__index = MoneyToucheableS
MoneyToucheableS.className = "MoneyToucheable"
MoneyToucheableS.TAG_NAME = MoneyToucheableS.className

function MoneyToucheableS.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, MoneyToucheableS)

    if not self:getFields() then return end
    self:createRemotes()
    self:handleMoneyToucheableTouch()
    self._maid:Add2(Promise.delay(120):andThen(function()
        self.RootModel:Destroy()
    end))

    return self
end

local Giver = Mod:find({"Hamilton", "Giver", "Giver"})
function MoneyToucheableS:handleMoneyToucheableTouch()
    local biggestAxis = 0.5 * math.max(self.Pp.Size.X, self.Pp.Size.Y, self.Pp.Size.Z) + 10
    self._maid:Add2(self.GetMoneyRE.OnServerEvent:Connect(function(player)
        local char = player.Character
        if not (char and char.Parent) then return end

        local charParts = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharParts", inst = char})
        if not charParts then return end
        local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = player})
        if not playerState then return end

        if (charParts.hrp.Position - self.Pp.Position).Magnitude > 2 * biggestAxis + 10 then return end

        self._maid:Remove("Touch")

        Giver.give(playerState, self.moneyType, self.moneyValue, S.MoneyToucheable, {ux = true})

        self._maid:Add(Promise.delay(4):andThen(function()
            self.RootModel:Destroy()
        end))
    end), "Touch")
end

function MoneyToucheableS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.RootModel, {
        events = {"GetMoney"},
        functions = {},
    }))
end

local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function MoneyToucheableS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.moneyType = self.RootModel:GetAttribute("moneyType")
            if not self.moneyType then return end

            self.moneyValue = self.RootModel:GetAttribute("moneyValue")
            if not self.moneyValue then return end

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

function MoneyToucheableS:Destroy()
    self._maid:Destroy()
end

return MoneyToucheableS