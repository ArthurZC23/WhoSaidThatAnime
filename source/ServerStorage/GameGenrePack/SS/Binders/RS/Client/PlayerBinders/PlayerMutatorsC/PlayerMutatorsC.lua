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

local PlayerMutatorsC = {}
PlayerMutatorsC.__index = PlayerMutatorsC
PlayerMutatorsC.className = "PlayerMutators"
PlayerMutatorsC.TAG_NAME = PlayerMutatorsC.className

function PlayerMutatorsC.new(player)
    if localPlayer ~= player then return end
    local self = {
        player = player,
        _maid = Maid.new(),
    }
    setmetatable(self, PlayerMutatorsC)

    if not self:getFields() then return end
    self:handleChooseCollectableToMutate()

    return self
end

function PlayerMutatorsC:handleChooseCollectableToMutate()
    local function start(_, action)
        if self._maid.isDestroyed then return end
        self.view:open({toolUid = action.toolUid})
    end
    self._maid:Add2(self.playerState:getEvent(S.LocalSession, "Mutators", "startChooseCollectableToMutate"):Connect(start))
end

function PlayerMutatorsC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
                {"PlayerGuis", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            if not self.TycoonArea then return end

            self.BasesF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="Bases"})
            if not self.BasesF then return end
            self.BasesF = self.BasesF:FindFirstChild("Bases")
            if not self.BasesF then return end

            local baseState = self.playerState:get(S.Session, "Bases")
            self.baseId = baseState.base
            if not self.baseId then return end

            self.Base = ComposedKey.getFirstDescendant(self.BasesF, {self.baseId, "Base"})
            if not self.Base then return end

            self.controller = self.playerGuis.controllers["ChooseCollectableToMutateController"]
            if not self.controller then return end
            self.view = self.controller.view
            if not self.view then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=1
    })
    return ok
end

function PlayerMutatorsC:Destroy()
    self._maid:Destroy()
end

return PlayerMutatorsC