local Data = script:FindFirstAncestor("Data")
local DeveloperProducts = require(Data.DataStore.DeveloperProducts)

local name = "Boosts"
local prettyName = name

local module = {
    thumbnail = {
        Image="",
        ImageColor3=Color3.fromRGB(255, 255, 255)
    },
    prettyName = prettyName,

    boosts = {
        AutoCollect={
            instance = {
                Name="AutoCollect",
                Visible = false,
                Header={
                    ImageLabel = {
                        Image = "rbxassetid://6807598545",
                    },
                    Frame = {
                        Short = {
                            Text = "Auto-Collect",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                        Long = {
                            Text = "Collect chests rewards for you!",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                    }
                },
            },
            developerProducts = {
                -- {
                --     id=1173469462,
                --     duration = "+1 Hour",
                --     priceInRobux = {

                --     },
                -- },
                -- {
                --     id=1173469565,
                --     duration = "+2 Hours",
                --     priceInRobux = {

                --     },
                --     discount = "save 20 %",
                -- },

            },
        },
        AutoClick={
            instance = {
                Name="AutoClick",
                Header={
                    ImageLabel = {
                        Image = "rbxassetid://6572761185",
                    },
                    Frame = {
                        Short = {
                            Text = "Auto-Apply",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                        Long = {
                            Text = "Apply shampoo for you!",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                    }
                },
            },
            developerProducts = {
                -- {
                --     id=1160307303,
                --     duration = "+1 Hour",
                --     priceInRobux = {

                --     },
                -- },
                -- {
                --     id=1160308218,
                --     duration = "+2 Hours",
                --     priceInRobux = {

                --     },
                --     discount = "save 20 %",
                -- },

            },
        },
        -- AutoSell={
        --     instance = {
        --         Name="AutoSell",
        --         Header={
        --             ImageLabel = {
        --                 Image = "rbxassetid://6543760931",
        --             },
        --             Frame = {
        --                 Short = {
        --                     Text = "Auto-Sell",
        --                     TextColor3=Color3.fromRGB(255, 255, 255),
        --                 },
        --                 Long = {
        --                     Text = "Sell hair for you!",
        --                     TextColor3=Color3.fromRGB(255, 255, 255),
        --                 },
        --             }
        --         },
        --     },
        --     developerProducts = {
        --         {
        --             id=1160512776,
        --             duration = "+1 Hour",
        --             priceInRobux = {

        --             },
        --         },
        --         {
        --             id=1160512812,
        --             duration = "+2 Hours",
        --             priceInRobux = {

        --             },
        --             discount = "save 20 %",
        --         },

        --     },
        -- },
        x2BossDamage={
            instance = {
                Name="x2BossDamage",
                Header={
                    ImageLabel = {
                        Image = "rbxassetid://7207062867",
                    },
                    Frame = {
                        Short = {
                            Text = "x2 Boss Damage",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                        Long = {
                            Text = "Defeat the boss faster.",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                    }
                },
            },
            -- developerProducts = {
            --     {
            --         id=1194663928,
            --         duration = "+1 Hour",
            --         priceInRobux = {

            --         },
            --     },
            --     {
            --         id=1194663975,
            --         duration = "+2 Hours",
            --         priceInRobux = {

            --         },
            --         discount = "save 20 %",
            --     },

            -- },
        },
        x2CoinsBoost={
            instance = {
                Name="x2CoinsBoost",
                Header={
                    ImageLabel = {
                        Image = "rbxassetid://6543591915",
                    },
                    Frame = {
                        Short = {
                            Text = "x2 Coins",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                        Long = {
                            Text = "Gain x2 coins from every source!",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                    }
                },
            },
            -- developerProducts = {
            --     {
            --         id=1160519697,
            --         duration = "+1 Hour",
            --         priceInRobux = {

            --         },
            --     },
            --     {
            --         id=1160519913,
            --         duration = "+2 Hours",
            --         priceInRobux = {

            --         },
            --         discount = "save 20 %",
            --     },

            -- },
        },
        x2Money2Boost={
            instance = {
                Name="x2Money2Boost",
                Header={
                    ImageLabel = {
                        Image = "rbxassetid://6892583806",
                    },
                    Frame = {
                        Short = {
                            Text = "x2 Gems",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                        Long = {
                            Text = "Gain x2 gems from every source!",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                    }
                },
            },
            -- developerProducts = {
            --     {
            --         id=1183920762,
            --         duration = "+1 Hour",
            --         priceInRobux = {

            --         },
            --     },
            --     {
            --         id=1183920800,
            --         duration = "+2 Hours",
            --         priceInRobux = {

            --         },
            --         discount = "save 20 %",
            --     },

            -- },
        },
        x2XpBoost={
            instance = {
                Name="x2XpBoost",
                Header={
                    ImageLabel = {
                        Image = "rbxassetid://6791591497",
                    },
                    Frame = {
                        Short = {
                            Text = "x2 Xp",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                        Long = {
                            Text = "Gain x2 pet xp from every source!",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                    }
                },
            },
            -- developerProducts = {
            --     {
            --         id=1171841016,
            --         duration = "+1 Hour",
            --         priceInRobux = {

            --         },
            --     },
            --     {
            --         id=1171841495,
            --         duration = "+2 Hours",
            --         priceInRobux = {

            --         },
            --         discount = "save 20 %",
            --     },

            -- },
        },
        LuckyPlayer={
            instance = {
                Name="LuckyPlayer",
                Header={
                    ImageLabel = {
                        Image = "rbxassetid://6721607735",
                    },
                    Frame = {
                        Short = {
                            Text = "Lucky Player",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                        Long = {
                            Text = "x2 on pets with odds below %1",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                    }
                },
            },
            -- developerProducts = {
            --     {
            --         id=1165369690,
            --         duration = "+1 Hour",
            --         priceInRobux = {

            --         },
            --     },
            --     {
            --         id=1165369844,
            --         duration = "+2 Hours",
            --         priceInRobux = {

            --         },
            --         discount = "save 20 %",
            --     },

            -- },
        },
        FastHatch={
            instance = {
                Name="FastHatch",
                Header={
                    ImageLabel = {
                        Image = "rbxassetid://6721599128",
                    },
                    Frame = {
                        Short = {
                            Text = "Fast Hatch",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                        Long = {
                            Text = "Double hatch speed!",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                    }
                },
            },
            -- developerProducts = {
            --     {
            --         id=1165380877,
            --         duration = "+1 Hour",
            --         priceInRobux = {

            --         },
            --     },
            --     {
            --         id=1165381008,
            --         duration = "+2 Hours",
            --         priceInRobux = {

            --         },
            --         discount = "save 20 %",
            --     },
            -- },
        },
        x2PetEvolutionBoost={
            instance = {
                Name="x2PetEvolutionBoost",
                Header={
                    ImageLabel = {
                        Image = "rbxassetid://6833990959",
                    },
                    Frame = {
                        Short = {
                            Text = "Pet Evol. Boost",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                        Long = {
                            Text = "x2 chance of getting MEGA pets on eggs!",
                            TextColor3=Color3.fromRGB(255, 255, 255),
                        },
                    }
                },
            },
            -- developerProducts = {
            --     {
            --         id=1175034838,
            --         duration = "+1 Hour",
            --         priceInRobux = {

            --         },
            --     },
            --     {
            --         id=1175034973,
            --         duration = "+2 Hours",
            --         priceInRobux = {

            --         },
            --         discount = "save 20 %",
            --     },

            -- },
        },
    },
    egg = {
        FastHatch = {
            instance = {
                LayoutOrder = 1,
                Name = "FastHatch",
                Boost = {
                    BoostImage = {
                        Image="rbxassetid://6721599128",
                    },
                    BoostName = {
                        Text="Fast Hatch",
                    },
                }
            },
            developerProduct = {
                id=1165380877,
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
        LuckyPlayer = {
            instance = {
                LayoutOrder = 2,
                Name = "LuckyPlayer",
                Boost = {
                    BoostImage = {
                        Image="rbxassetid://6721607735",
                    },
                    BoostName = {
                        Text="Lucky",
                    },
                },
            },
            developerProduct = {
                id=1165369690,
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
        x2PetEvolutionBoost = {
            instance = {
                LayoutOrder = -1,
                Name = "x2PetEvolutionBoost",
                Boost = {
                    BoostImage = {
                        Image="rbxassetid://6833990959",
                    },
                    BoostName = {
                        Text="Pet Evol. Boost",
                    },
                },
            },
            developerProduct = {
                id=1175034838,
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
    },
    tabs = {
        MyBoosts = {
            instance = {
                LayoutOrder =-100,
                Name = "MyBoosts",
                Tab = {
                    TabImage = {
                        Image="rbxassetid://6572649025",
                    },
                    TabName = {
                        Text="My Boosts",
                    },
                }
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
        AutoCollect = {
            instance = {
                LayoutOrder = -9,
                Name = "AutoCollect",
                Visible = false,
                Tab = {
                    TabImage = {
                        Image = "rbxassetid://6807598545",
                    },
                    TabName = {
                        Text="Auto-Collect",
                    },
                }
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
        FastHatch = {
            instance = {
                LayoutOrder =-8,
                Name = "FastHatch",
                Tab = {
                    TabImage = {
                        Image="rbxassetid://6721599128",
                    },
                    TabName = {
                        Text="Fast Hatch",
                    },
                }
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
        x2BossDamage = {
            instance = {
                LayoutOrder =-9,
                Name = "x2BossDamage",
                Tab = {
                    TabImage = {
                        Image="rbxassetid://7207062867",
                    },
                    TabName = {
                        Text="x2 Boss Damage",
                    },
                }
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
        LuckyPlayer = {
            instance = {
                LayoutOrder =-8,
                Name = "LuckyPlayer",
                Tab = {
                    TabImage = {
                        Image="rbxassetid://6721607735",
                    },
                    TabName = {
                        Text="Lucky",
                    },
                },
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
        AutoClick = {
            instance = {
                LayoutOrder = 2,
                Name = "AutoClick",
                Tab = {
                    TabImage = {
                        Image = "rbxassetid://6572761185",
                    },
                    TabName = {
                        Text="Auto-Apply",
                    },
                }
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
        -- AutoSell = {
        --     instance = {
        --         LayoutOrder = 3,
        --         Name = "AutoSell",
        --         Tab = {
        --             TabImage = {
        --                 Image = "rbxassetid://6543760931",
        --             },
        --             TabName = {
        --                 Text="Auto-Sell",
        --             },
        --         }
        --     },
        --     colors = {
        --         default = Color3.fromRGB(19, 136, 214),
        --         hover = Color3.fromRGB(13, 89, 139),
        --         active = Color3.fromRGB(13, 89, 139),
        --     },
        -- },
        x2CoinsBoost = {
            instance = {
                LayoutOrder = 4,
                Name = "x2CoinsBoost",
                Tab = {
                    TabImage = {
                        Image = "rbxassetid://6543591915",
                    },
                    TabName = {
                        Text="x2 Coins",
                    },
                }
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
        x2Money2Boost = {
            instance = {
                LayoutOrder = -10,
                Name = "x2Money2Boost",
                Tab = {
                    TabImage = {
                        Image = "rbxassetid://6892583806",
                    },
                    TabName = {
                        Text="x2 Gems",
                    },
                }
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
        x2XpBoost = {
            instance = {
                LayoutOrder = 5,
                Name = "x2XpBoost",
                Tab = {
                    TabImage = {
                        Image = "rbxassetid://6791591497",
                    },
                    TabName = {
                        Text="x2 Xp",
                    },
                }
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
        x2PetEvolutionBoost = {
            instance = {
                LayoutOrder = -9,
                Name = "x2PetEvolutionBoost",
                Tab = {
                    TabImage = {
                        Image = "rbxassetid://6833990959",
                    },
                    TabName = {
                        Text="x2 Pet Evol.",
                    },
                }
            },
            colors = {
                default = Color3.fromRGB(19, 136, 214),
                hover = Color3.fromRGB(13, 89, 139),
                active = Color3.fromRGB(13, 89, 139),
            },
        },
    }
}

for boostType, boost in pairs(module.boosts) do
    -- for i, localDevData in ipairs(boost.developerProducts) do
    --     local data = DeveloperProducts[localDevData.id]
    --     localDevData.priceInRobux.Text = ("R$ %s"):format(data.priceInRobux)
    --     localDevData.name = data.name

    --     localDevData.boostType = boostType
    -- end
end

return module