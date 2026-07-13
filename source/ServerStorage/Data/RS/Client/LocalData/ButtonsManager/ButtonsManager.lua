local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local TableUtils = Mod:find({"Table", "Utils"})

local Bindables = ReplicatedStorage.Bindables

local module = {}

module.guisData = {
    -- ["SetWalkSpeed"] = {
    --     guiType = "Char",
    --     name = "SetWalkSpeedController",
    --     open = {
    --         btnName="SetWalkSpeedFr",
    --         guiName="SetWalkSpeed",
    --         eventLikeBtn=nil,
    --         beforeEvents = {},
    --         uxKwargs = {
    --             dilatation = {
    --                 expandFactor = {
    --                     X=1.05,
    --                     Y=1.05,
    --                 }
    --             }
    --         }
    --     },
    --     close = {},
    -- },
    ["ShopSpeed"] = {
        guiType = "Player",
        name = "ShopSpeedController",
        open = {
            guiName="ShopSpeed",
            btnName=nil,
            eventLikeBtn="ShopSpeed",
        },
        close = {},
    },
    -- ["BuyMoney_1"] = {
    --     guiType = "Player",
    --     name = "BuyMoney_1Controller",
    --     open = {
    --         guiName="BuyMoney_1",
    --         btnName="OpenMoney_1ShopFr",
    --         eventLikeBtn="ShBuyMoney_1opMoney_1",
    --     },
    --     close = {},
    -- },
    -- ["StarterPack"] = {
    --     guiType = "Player",
    --     name = "StarterPackController",
    --     open = {
    --         guiName="StarterPack",
    --         btnName="StarterPackFr",
    --         eventLikeBtn="StarterPack",
    --     },
    --     close = {},
    -- },
    -- ["SpinWheel"] = {
    --     guiType = "Player",
    --     name = "SpinWheelGuiManagerController", -- It will decide what to open
    --     open = {
    --         btnName="SpinWheelBtn",
    --         guiName="SpinWheel",
    --         eventLikeBtn=nil,
    --         kwargs = {
    --             tabName = "SpinWheel_1",
    --         },
    --         uxKwargs = {
    --             dilatation = {
    --                 expandFactor = {
    --                     X=1.05,
    --                     Y=1.05,
    --                 }
    --             }
    --         }
    --     },
    --     close = {
    --         hasExitBtn = false,
    --     },
    -- },
    -- -- ["Shop"] = {
    -- --     guiType = "Player",
    -- --     name = "ShopMainController",
    -- --     open = {
    -- --         btnName="ShopFr",
    -- --         guiName="Shop",
    -- --         eventLikeBtn=nil,
    -- --         beforeEvents = {},
    -- --         uxKwargs = {
    -- --             dilatation = {
    -- --                 expandFactor = {
    -- --                     X=1.05,
    -- --                     Y=1.05,
    -- --                 }
    -- --             }
    -- --         }
    -- --     },
    -- --     close = {},
    -- -- },
    -- ["Rebirth"] = {
    --     guiType = "Player",
    --     name = "RebirthController",
    --     open = {
    --         btnName="RebirthFr",
    --         guiName="Rebirth",
    --         eventLikeBtn=nil,
    --         beforeEvents = {},
    --         uxKwargs = {
    --             dilatation = {
    --                 expandFactor = {
    --                     X=1.05,
    --                     Y=1.05,
    --                 }
    --             }
    --         }
    --     },
    --     close = {},
    -- },
    -- ["OtherGames"] = {
    --     guiType = "Player",
    --     name = "OtherGamesGridController",
    --     open = {
    --         -- btnName="OtherGamesBtn",
    --         guiName="OtherGames",
    --         eventLikeBtn="OtherGames",
    --         beforeEvents = {},
    --         uxKwargs = {
    --             dilatation = {
    --                 expandFactor = {
    --                     X=1.05,
    --                     Y=1.05,
    --                 }
    --             }
    --         }
    --     },
    --     close = {},
    -- },
    -- ["Settings"] = {
    --     guiType = "Player",
    --     name = "SettingsController",
    --     open = {
    --         guiName="Settings",
    --         eventLikeBtn="Settings",
    --         beforeEvents = {},
    --         uxKwargs = {
    --             dilatation = {
    --                 expandFactor = {
    --                     X=1.05,
    --                     Y=1.05,
    --                 }
    --             }
    --         }
    --     },
    --     close = {},
    -- },
}

local proto = {
    close = {
        hasExitBtn = true,
    }
}
for _, data in pairs(module.guisData) do
    TableUtils.setProto(data, proto)
end

return module