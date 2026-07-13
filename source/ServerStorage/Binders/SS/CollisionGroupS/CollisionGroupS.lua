local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local GameData = Data.Game.Game
local Collisions = Mod:find({"Collisions"})
local CollisionsGroups = Data.Collisions.CollisionGroupsData


local CollisionGroupS = {}
CollisionGroupS.__index = CollisionGroupS
CollisionGroupS.className = "CollisionGroup"
CollisionGroupS.TAG_NAME = CollisionGroupS.className

function CollisionGroupS.new(inst)
    Collisions.setCollisionGroupRecursive(inst, CollisionsGroups.names[inst:GetAttribute("CollisionGroup")])
    inst:RemoveTag("CollisionGroup")
    inst:SetAttribute("CollisionGroup", nil)
    return
end

function CollisionGroupS:Destroy()

end

return CollisionGroupS