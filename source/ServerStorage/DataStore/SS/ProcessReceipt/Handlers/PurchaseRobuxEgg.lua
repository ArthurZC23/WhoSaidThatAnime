local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local PetEggsAggr = require(ReplicatedStorage.Aggregations.PetEggs)
local FastSpawn = Mod:find({"FastSpawn"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})

local module = {}

function module.handler(_, player, playerState, productData)
    -- Add pet to player

    local newData = {
        cId = productData.petCId,
        xp = 0,
    }

    do
        local action = {
            name="addPet",
            petData=newData,
        }
        playerState:set("Stores", "Pets", action)
    end
    -- Get egg
    FastSpawn(function()
        local petEggObj = SharedSherlock:find({"WaitFor", "Val"}, {
            getter=function()
                return PetEggsAggr.id[productData.eggId]
            end,
            keepTrying=function()
                return player.Parent
            end,
        })

        petEggObj.rewardHandler:handle(player, "openRobuxEgg", {cId = productData.petCId})
    end)
end

return module