local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Promise = Mod:find({"Promise", "Promise"})

local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local localPlayer = Players.LocalPlayer

local PlayerAdsC = {}
PlayerAdsC.__index = PlayerAdsC
PlayerAdsC.TAG_NAME = "PlayerAds"

function PlayerAdsC.new(player)
    if localPlayer ~= player then return end
	local self = {
        _maid = Maid.new(),
        player = player,
    }
	setmetatable(self, PlayerAdsC)

    if not self:getFields() then return end
    self:handleAdsShowing()

	return
end

function PlayerAdsC:handleAdsShowing()
    local function destroyAllAds()
        for _, ImmersiveAds in ipairs(CollectionService:GetTagged("ImmersiveAds")) do
            ImmersiveAds:Destroy()
        end
    end

    for userId in pairs(Data.Players.Roles.HiddenRoles.ToxicPlayers) do
        if tostring(localPlayer.UserId) == userId then
            destroyAllAds()
            return
        end
    end

    local function update(state)
        if state.ads == true then

        elseif state.ads == false then
            destroyAllAds()
        end
    end

    self._maid:Add(self.playerState:getEvent(S.Session, "PolicyService", "setAdsAllowed"):Connect(update))
    local state = self.playerState:get(S.Session, "PolicyService")
    update(state)

end

local BinderUtils = Mod:find({"Binder", "Utils"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PlayerAdsC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end
            local remotes = {
                
            }
            local root
            if not BinderUtils.addRemotesToTable(self, root, remotes) then return end


            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=nil
    })
end

function PlayerAdsC:Destroy()
    self._maid:Destroy()
end



return PlayerAdsC