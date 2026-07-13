local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Data = script:FindFirstAncestor("Data")
local S = require(Data.Strings.Strings)
local EngineData = require(Data.Engine.Engine)

local module = {}

module.viewName = "Brainrots"

module.mutatorsOdds = {
    [S.NormalMutation] = 100e-2, -- 7
    [S.GoldMutation] = 0e-2, -- 8
    [S.DiamondMutation] = 0e-2, -- 8
    -- [S.CandyMutation] = 1e-2, -- 9
    -- [S.RainbowMutation] = 1e-2, -- 9
}

module.mutatorsMoneyMultiplier = {
    [S.NormalMutation] = 1, -- 7
    [S.GoldMutation] = 1.25, -- 8
    [S.DiamondMutation] = 1.50, -- 8
    -- [S.CandyMutation] = 1e-2, -- 9
    -- [S.RainbowMutation] = 1e-2, -- 9
}

-- module.rarityOdds = {
--     [S.Common] = 100e-2 - 20e-2 - 10e-2 - 5e-2 - 1e-2 - 0.25e-2,
--     [S.Rare] = 20e-2,
--     [S.Epic] = 10e-2,
--     [S.Legendary] = 5e-2,
--     [S.Mythic] = 1e-2,
--     [S.Godly] = 0.25e-2,
--     -- [S.Secret] = 0.25e-2,
-- }

module.mutatorsUi = {
    [S.NormalMutation] = {
        Text = "",
    },
    [S.GoldMutation] = {
        Text = "<font color=\"rgb(236, 255, 24)\">Gold</font>",
        -- TextColor3 = Color3.fromRGB(236, 255, 24),
    },
    [S.DiamondMutation] = {
        Text = "<font color=\"rgb(42, 255, 230)\">Diamond</font>",
        -- TextColor3 = Color3.fromRGB(42, 255, 230),
    },
}

-- module.rarityOddsUi = {
--     [S.Common] = {
--         Text = "Common",
--         TextColor3 = Color3.fromRGB(0, 146, 22),
--     },
--     [S.Rare] = {
--         Text = "Rare",
--         TextColor3 = Color3.fromRGB(0, 75, 180),
--     },
--     [S.Epic] = {
--         Text = "Epic",
--         TextColor3 = Color3.fromRGB(136, 0, 146),
--     },
--     [S.Legendary] = {
--         Text = "Legendary",
--         TextColor3 = Color3.fromRGB(230, 230, 16),
--     },
--     [S.Mythic] = {
--         Text = "Mythic",
--         TextColor3 = Color3.fromRGB(230, 16, 16),
--     },
--     [S.Godly] = {
--         Text = "Godly",
--         TextColor3 = Color3.fromRGB(230, 16, 169),
--     },
--     [S.Secret] = {
--         Text = "Secret",
--         TextColor3 = Color3.fromRGB(0, 0, 0),
--     },
-- }

-- These are base assets. During generation mutators are added on top.
module.idData = {
    -- ["1"] = {
    --     name = "TungTungSahur",
    --     viewName = "Tung Tung Sahur",
    --     rarity = S.Common,
    --     moneySource = 1,
    --     hipHeight = 2.8,
    --     ui = {
    --         vpf = {
    --             CameraAngles = Vector3.new(0, 0, 0),
    --             CameraPosition = Vector3.new(-2, 0, -6),
    --             CameraPositionOffset = Vector3.new(0, 1.5, 0),
    --         },
    --     },
    -- },
    ["10"] = {
        name = "Antilopini",
        viewName = "Antilopini",
        rarity = S.Common,
        money = {
            source = {
                rate = 1,
            },
            sellPrice = 10,
        },
        hipHeight = 2.8,
        ui = {
            vpf = {
                CameraAngles = Vector3.new(0, 0, 0),
                CameraPosition = Vector3.new(-2, 0, -6),
                CameraPositionOffset = Vector3.new(0, 1.5, 0),
            },
        },
    },
    -- ["2"] = {
    --     name = "LiriliLarila",
    --     viewName = "Lirilì Larilà",
    --     rarity = S.Common,
    --     moneySource = 1,
    --     hipHeight = 3,
    --     ui = {
    --         vpf = {
    --             CameraAngles = Vector3.new(0, 0, 0),
    --             CameraPosition = Vector3.new(-6, 0, -5),
    --             CameraPositionOffset = Vector3.new(3, 1, 0),
    --         },
    --     },
    -- },
    -- ["3"] = {
    --     name = "TimCheese",
    --     viewName = "Tim Cheese",
    --     rarity = S.Common,
    --     moneySource = 1,
    --     hipHeight = 3,
    --     ui = {
    --         vpf = {
    --             CameraAngles = Vector3.new(0, 0, 0),
    --             CameraPosition = Vector3.new(-6, 0, -5),
    --             CameraPositionOffset = Vector3.new(3, 1, 0),
    --         },
    --     },
    -- },
    -- ["4"] = {
    --     name = "Fluriflura",
    --     viewName = "Fluriflura",
    --     rarity = S.Common,
    --     moneySource = 1,
    --     hipHeight = 1.6,
    --     ui = {
    --         vpf = {
    --             CameraAngles = Vector3.new(0, 0, 0),
    --             CameraPosition = Vector3.new(-6, 0, -5),
    --             CameraPositionOffset = Vector3.new(3, 1, 0),
    --         },
    --     },
    -- },
    -- ["5"] = {
    --     name = "SvininaBombardino",
    --     viewName = "Svinina Bombardino",
    --     rarity = S.Common,
    --     moneySource = 1,
    --     hipHeight = 1.1,
    -- },

    -- ["6"] = {
    --     name = "CappuccinoAssasino",
    --     viewName = "Cappuccino Assasino",
    --     rarity = S.Epic,
    --     moneySource = 1,
    --     hipHeight = 2.4,
    -- },

    -- ["7"] = {
    --     name = "BallerinaCappuccina",
    --     viewName = "Ballerina Cappuccina",
    --     rarity = S.Legendary,
    --     moneySource = 1,
    --     hipHeight = 2,
    -- },

    -- ["8"] = {
    --     name = "BanditoBobritto",
    --     viewName = "Bandito Bobritto",
    --     rarity = S.Rare,
    --     moneySource = 1,
    --     hipHeight = 2,
    --     ui = {
    --         vpf = {
    --             CameraAngles = Vector3.new(0, 0, 0),
    --             CameraPosition = Vector3.new(0, 0, -3),
    --             CameraPositionOffset = Vector3.new(0, 1.5, 0),
    --         },
    --     },
    -- },

    -- ["9"] = {
    --     name = "TaTaTaTaSahur",
    --     viewName = "Ta Ta Ta Ta Sahur",
    --     rarity = S.Rare,
    --     moneySource = 1,
    --     hipHeight = 2.6,
    --     ui = {
    --         vpf = {
    --             CameraAngles = Vector3.new(0, 0, 0),
    --             CameraPosition = Vector3.new(0, 0, -4),
    --             CameraPositionOffset = Vector3.new(0, 0, 0),
    --         },
    --     },
    -- },

    -- ["10"] = {
    --     name = "CactoHipopotamo",
    --     viewName = "Cacto Hipopotamo",
    --     rarity = S.Rare,
    --     moneySource = 1,
    --     hipHeight = 2.1,
    -- },

    -- ["11"] = {
    --     name = "BananitaDolphinita",
    --     viewName = "Bananita Dolphinita",
    --     rarity = S.Epic,
    --     moneySource = 1,
    --     hipHeight = 1,
    --     ui = {
    --         vpf = {
    --             CameraAngles = Vector3.new(0, 0, 0),
    --             CameraPosition = Vector3.new(-4, 0, -7),
    --             CameraPositionOffset = Vector3.new(0, 3, 0),
    --         },
    --     },
    -- },

    -- ["12"] = {
    --     name = "TrulimeroTrulicina",
    --     viewName = "Trulimero Trulicina",
    --     rarity = S.Epic,
    --     moneySource = 1,
    --     hipHeight = 2.4,
    -- },

    -- ["13"] = {
    --     name = "ChimpanziniBananini",
    --     viewName = "Chimpanzini Bananini",
    --     rarity = S.Legendary,
    --     moneySource = 1,
    --     hipHeight = 3.5,
    --     ui = {
    --         vpf = {
    --             CameraAngles = Vector3.new(0, 0, 0),
    --             CameraPosition = Vector3.new(-2, 0, -6),
    --             CameraPositionOffset = Vector3.new(0, 0.3, 0),
    --         },
    --     },
    -- },

    -- ["14"] = {
    --     name = "BonecaAmbalabu",
    --     viewName = "Boneca Ambalabu",
    --     rarity = S.Rare,
    --     moneySource = 1,
    --     hipHeight = 2.2,
    -- },

    -- ["15"] = {
    --     name = "BlueberrinniOctopusini",
    --     viewName = "Blueberrinni Octopusini",
    --     rarity = S.Legendary,
    --     moneySource = 1,
    --     hipHeight = 4.9,
    -- },

    -- ["16"] = {
    --     name = "TralaleroTralala",
    --     viewName = "Tralalero Tralala",
    --     rarity = S.Godly,
    --     moneySource = 1,
    --     hipHeight = 2.8,
    -- },

    -- ["17"] = {
    --     name = "TrippiTroppi",
    --     viewName = "Trippi Troppi",
    --     rarity = S.Rare,
    --     moneySource = 1,
    --     hipHeight = 3,
    -- },

    -- ["18"] = {
    --     name = "GangsterFootera",
    --     viewName = "Gangster Footera",
    --     rarity = S.Rare,
    --     moneySource = 1,
    --     hipHeight = 2,
    -- },

    -- ["19"] = {
    --     name = "PipiKiwi",
    --     viewName = "Pipi Kiwi",
    --     rarity = S.Common,
    --     moneySource = 1,
    --     hipHeight = 2.3,
    -- },

    -- ["20"] = {
    --     name = "TralalitaTralala",
    --     viewName = "Tralalita Tralala",
    --     rarity = S.Godly,
    --     moneySource = 1,
    --     hipHeight = 2.3,
    -- },

    -- ["21"] = {
    --     name = "OdinDinDinDun",
    --     viewName = "Odin Din Din Dun",
    --     rarity = S.Godly,
    --     moneySource = 1,
    --     hipHeight = 5,
    -- },

    -- ["22"] = {
    --     name = "FrigoCamelo",
    --     viewName = "Frigo Camelo",
    --     rarity = S.Mythic,
    --     moneySource = 1,
    --     hipHeight = 5,
    --     ui = {
    --         vpf = {
    --             CameraAngles = Vector3.new(0, 0, 0),
    --             CameraPosition = Vector3.new(-5, 0, -6.5),
    --             CameraPositionOffset = Vector3.new(3, 2.5, 0),
    --         },
    --     },
    -- },

    -- ["23"] = {
    --     name = "TalpaDiFero",
    --     viewName = "Talpa Di Fero",
    --     rarity = S.Common,
    --     moneySource = 1,
    --     hipHeight = 1.8,
    -- },

    -- ["24"] = {
    --     name = "BombardiroCrocodilo",
    --     viewName = "Bombardiro Crocodilo",
    --     rarity = S.Mythic,
    --     moneySource = 1,
    --     hipHeight = 3,
    --     ui = {
    --         vpf = {
    --             CameraAngles = Vector3.new(0, 0, 0),
    --             CameraPosition = Vector3.new(-5, 2, -3),
    --             CameraPositionOffset = Vector3.new(1, 0.5, -3),
    --         },
    --     },
    -- },

    -- ["25"] = {
    --     name = "SpioniroGolubiro",
    --     viewName = "Spioniro Golubiro",
    --     rarity = S.Mythic,
    --     moneySource = 1,
    --     hipHeight = 2,
    -- },

}

module.nameData = {}
module.assetsIdsByRarity = {}

for id, data in pairs(module.idData) do
    data.id = id
    data.tags = data.tags or {}
    data.ui = data.ui or {}
    data.ui.vpf = data.ui.vpf or {
        CameraAngles = Vector3.new(0, 0, 0),
        CameraPosition = Vector3.new(-2, 0, -6),
        CameraPositionOffset = Vector3.new(0, 1.5, 0),
    }

    data.Model = ReplicatedStorage.Assets.Collectables[id]
    if not data.Model.PrimaryPart then
        data.Model.PrimaryPart = data.Model.HumanoidRootPart
    end

    for _, desc in ipairs(data.Model:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        -- desc.Anchored = desc.Name == "HumanoidRootPart"
        desc.Anchored = false
        desc.CanCollide = false
        desc.CastShadow = false
        desc.Massless = true
        desc:SetAttribute("transpDefault", desc:GetAttribute("transpDefault") or 0)
    end

    data.Model:SetAttribute("CollectableId", id)
    data.ShopModel = data.Model

    local hrp = data.Model.HumanoidRootPart
    local AttachmentSteal = hrp:FindFirstChild("AttachmentSteal")
    if not AttachmentSteal then
        AttachmentSteal = Instance.new("Attachment")
        AttachmentSteal.Position = Vector3.new(0, 0, 1)
        AttachmentSteal.Orientation = Vector3.new(-90, 0, 0)
        AttachmentSteal.Name = "AttachmentSteal"
        AttachmentSteal.Parent = hrp
    end

    local SurfBoard = data.Model.SurfBoard
    local AttachmentSurf = SurfBoard:FindFirstChild("AttachmentSurf")
    if not AttachmentSurf then
        AttachmentSurf = Instance.new("Attachment")
        AttachmentSurf.Position = Vector3.new(0, 0, 0)
        AttachmentSurf.Orientation = Vector3.new(0, 0, 0)
        AttachmentSurf.Name = "AttachmentSurf"
        AttachmentSurf.Parent = SurfBoard
    end

    module.nameData[data.name] = data

    module.assetsIdsByRarity[data.rarity] = module.assetsIdsByRarity[data.rarity] or {}
    table.insert(module.assetsIdsByRarity[data.rarity], id)
end

if EngineData.gameConfig.totalAge then

    for id, data in pairs(module.idData) do
        data.age = {
            total = EngineData.gameConfig.totalAge,
        }
    end

    -- module.mutatorsOdds = {
    --     -- [S.NormalMutation] = 1,
    --     -- [S.GoldMutation] = 1,
    --     [S.DiamondMutation] = 1,
    --     -- [S.CandyMutation] = 1e-2, -- 9
    --     -- [S.RainbowMutation] = 1e-2, -- 9
    -- }
    -- module.idData["1"].moneySource.rate = 10

    -- module.rarityOdds = {
    --     [S.Common] = 100e-2, -- 7
    --     -- [S.Rare] = 15e-2, -- 8
    --     -- [S.Epic] = 5e-2, -- 8
    --     -- [S.Legendary] = 1e-2, -- 9
    --     -- [S.Mythic] = 1e-2, -- 9
    --     -- [S.Godly] = 1e-2, -- 12
    --     -- [S.Secret] = 1e-2, -- 10
    -- }
end

module.ToolProto = ReplicatedStorage.Assets.Collectables.ToolProto

return module