local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})

local localPlayer = Players.LocalPlayer

local PlayerVipC = {}
PlayerVipC.__index = PlayerVipC
PlayerVipC.className = "PlayerVip"
PlayerVipC.TAG_NAME = PlayerVipC.className

function PlayerVipC.new(player)
    if localPlayer ~= player then return end
    local self = {
        player = player,
        _maid = Maid.new(),
    }
    setmetatable(self, PlayerVipC)

    if not self:getFields() then return end
    self:handleVipSafeSpace()

    return self
end

local LocalDebounce = Mod:find({"Debounce", "Local"})

function PlayerVipC:handleVipSafeSpace()
    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "Update")
        local gpId = Data.GamePasses.GamePasses.nameToData[S.VipGp].id
        if state.st[gpId] then
            for _, Inst in ipairs(CollectionService:GetTagged("VipSafeSpace")) do
                Inst:Destroy()
            end
        else
            for _, Inst in ipairs(CollectionService:GetTagged("VipSafeSpace")) do
                local Barrier = Inst.Skeleton.Barrier
                Barrier.CanTouch = true
                uMaid:Add2(Barrier.Touched:Connect(LocalDebounce.playerLimbExecutionCooldown(
                    function()
                        local PurchaseGpRE = ComposedKey.getEvent(ReplicatedStorage, "PurchaseGp")
                        if not PurchaseGpRE then return end
                        PurchaseGpRE:FireServer(gpId)
                    end,
                    1,
                    "Hrp"
                )))
            end
        end
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "GamePasses", "addGamePass"):Connect(update))
    local state = self.playerState:get(S.Stores, "GamePasses")
    update(state)
end

function PlayerVipC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=1
    })
    return ok
end

function PlayerVipC:Destroy()
    self._maid:Destroy()
end

return PlayerVipC