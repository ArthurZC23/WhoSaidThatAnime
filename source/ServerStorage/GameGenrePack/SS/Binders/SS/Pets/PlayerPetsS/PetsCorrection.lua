local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local PetsCorrection = {}
PetsCorrection.__index = PetsCorrection
PetsCorrection.className = "PetsCorrection"
PetsCorrection.TAG_NAME = PetsCorrection.className

function PetsCorrection.new(player)
    local self = {
        _maid = Maid.new(),
        player = player,
    }
    setmetatable(self, PetsCorrection)

    if not self:getFields() then return end
    self:correctEqNonStashedPets()

    return self
end

function PetsCorrection:correctEqNonStashedPets()
    local petsState = self.playerState:get("Stores", "Pets")
    local eqPets = petsState.eq

    for petId in pairs(eqPets) do
        if not petsState.st[petId] then
            local action = {
                name="unequipPet",
                petId=petId,
            }
            self.playerState:set("Stores", "Pets", action)
        end
    end
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PetsCorrection:getFields()
    return WaitFor.GetAsync({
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
        cooldown=nil
    })
end

function PetsCorrection:Destroy()
    self._maid:Destroy()
end

return PetsCorrection