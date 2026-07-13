local RunService = game:GetService("RunService")

local module = {}

local function calculateBrightness(t)
    local T = 48
    local min = 1
    local max = 3
    return min + (max - min) * math.sin(2 * math.pi * t/ T)
end

module.idData = {
    ["0"] = {
        name = "Engine",
        props = {
            Ambient = Color3.fromRGB(255, 255, 255),
            Brightness = calculateBrightness,
            ColorShift_Bottom = Color3.fromRGB(255, 255, 255),
            ColorShift_Top = Color3.fromRGB(255, 255, 255),
            EnvironmentDiffuseScale = 0.5,
            EnvironmentSpecularScale = 0.5,
            OutdoorAmbient = Color3.fromRGB(255, 255, 255),
            ColorCorrection = {
                Contrast = 0.2,
                Saturation = 0.1,
                TintColor = Color3.fromRGB(255, 255, 255),
            },
            SunRays = {
                Intensity = 0,
                Spread = 0,
            }
        },
    },
    ["1"] = {
        name = "Default",
        props = {
            Sky = "Cartoon",
            Lighting = {
                Ambient = Color3.fromRGB(103, 103, 103),
                Brightness = 3.3,
                ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
                ColorShift_Top = Color3.fromRGB(0, 0, 0),
                EnvironmentDiffuseScale = 0,
                EnvironmentSpecularScale = 0.45,
                OutdoorAmbient = Color3.fromRGB(128, 128, 128),
            },
            ColorCorrection = {
                Brightness = 0.015,
                Contrast = 0.244,
                Saturation = 0.15,
                TintColor = Color3.fromRGB(255, 255, 255),
            },
            SunRays = {
                Intensity = 0.071,
                Spread = 0.576,
            }
        },
    },
    -- ["2"] = {
    --     name = "NightEpisode",
    --     props = {
    --         Blur = {
    --             Size = 0,
    --         },
    --         Bloom = {
    --             Enabled = false,
    --             Intensity = 1,
    --             Size = 46,
    --             Threshold = 3.213,
    --         },
    --         ColorCorrection = {
    --             Brightness = 0,
    --             Contrast = 0.1,
    --             Enabled = false,
    --             Saturation = 0.11,
    --             TintColor = Color3.fromRGB(240, 241, 255)
    --         },
    --         DepthOfField = {
    --             Enabled = false,
    --             FarIntensity = 0.3,
    --             FocusDistance = 1,
    --             InFocusRadius = 200,
    --             NearIntensity = 0,
    --         },
    --         Atmosphere = {
    --             Density = 0,
    --             Offset = 0,
    --             Color = Color3.fromRGB(195, 218, 254),
    --             Decay = Color3.fromRGB(241, 236, 225),
    --             Glare = 0,
    --             Haze = 0,
    --         },
    --         SunRays = {
    --             Enabled = false,
    --             Intensity = 1e-2,
    --             Spread = 1e-1,
    --         },
    --         Sky = {
    --             CelestialBodiesShown = true,
    --             MoonAngularSize = 11,
    --             MoonTextureId = "rbxasset://sky/moon.jpg",
    --             SkyboxBk = "rbxasset://sky/null_plainsky512_bk.jpg",
    --             SkyboxDn = "rbxasset://sky/null_plainsky512_dn.jpg",
    --             SkyboxFt = "rbxasset://sky/null_plainsky512_ft.jpg",
    --             SkyboxLf = "rbxasset://sky/null_plainsky512_lf.jpg",
    --             SkyboxRt = "rbxasset://sky/null_plainsky512_rt.jpg",
    --             SkyboxUp = "rbxasset://sky/null_plainsky512_up.jpg",
    --             StarCount = 3000,
    --             SunAngularSize = 21,
    --             SunTextureId = "rbxasset://sky/sun.jpg",
    --         },
    --         Lighting = {
    --             Ambient = Color3.fromRGB(138, 138, 138),
    --             Brightness = 2.0,
    --             ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
    --             ColorShift_Top = Color3.fromRGB(0, 0, 0),
    --             EnvironmentDiffuseScale = 0,
    --             EnvironmentSpecularScale = 0.45,
    --             GlobalShadows = true,
    --             OutdoorAmbient = Color3.fromRGB(44, 45, 63),
    --             ShadowSoftness = 0.17, -- Tecnology: Future
    --             -- FogColor = Color3.fromRGB(128, 128, 128),
    --             -- FogEnd = 1e3,
    --             -- FogStart = 100,
    --             GeographicLatitude = 49.205,
    --             ExposureCompensation = -0,
    --             TimeOfDay = "19:00:00",
    --         },
    --     },
    -- },
    ["3"] = {
        name = "GameEventInferno",
        props = {
            Blur = {
                Size = 0,
            },
            Bloom = {
                Enabled = false,
                Intensity = 1,
                Size = 46,
                Threshold = 3.213,
            },
            ColorCorrection = {
                Brightness = 0,
                Contrast = 0.1,
                Enabled = false,
                Saturation = 0.11,
                TintColor = Color3.fromRGB(240, 241, 255)
            },
            DepthOfField = {
                Enabled = false,
                FarIntensity = 0.3,
                FocusDistance = 1,
                InFocusRadius = 200,
                NearIntensity = 0,
            },
            Atmosphere = {
                Density = 0,
                Offset = 0,
                Color = Color3.fromRGB(195, 218, 254),
                Decay = Color3.fromRGB(241, 236, 225),
                Glare = 0,
                Haze = 0,
            },
            SunRays = {
                Enabled = false,
                Intensity = 1e-2,
                Spread = 1e-1,
            },
            Lighting = {
                Ambient = Color3.fromRGB(138, 138, 138),
                Brightness = 2.0,
                ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
                ColorShift_Top = Color3.fromRGB(0, 0, 0),
                EnvironmentDiffuseScale = 0,
                EnvironmentSpecularScale = 0.45,
                GlobalShadows = true,
                OutdoorAmbient = Color3.fromRGB(44, 45, 63),
                ShadowSoftness = 0.17, -- Tecnology: Future
                -- FogColor = Color3.fromRGB(128, 128, 128),
                -- FogEnd = 1e3,
                -- FogStart = 100,
                GeographicLatitude = 49.205,
                ExposureCompensation = -0,
                TimeOfDay = "19:00:00",
            },
        },
    },
}

for time, config in pairs(module.idData) do
    local t = tonumber(time)
    config.Brightness = calculateBrightness(t)
end

module.nameData = {}

for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
end


module.lightFrames = {
    day = {
        Ambient = Color3.fromRGB(200, 200, 200),
        Brightness = 2,
        ColorShift_Bottom = Color3.fromRGB(166, 166, 102),
        ColorShift_Top = Color3.fromRGB(221, 190, 65),
        EnvironmentDiffuseScale = 0.5,
        EnvironmentSpecularScale = 0.5,
        OutdoorAmbient = Color3.fromRGB(255, 255, 255),
        ColorCorrection = {
            Contrast = 0.2,
            Saturation = 0.1,
        },
        SunRays = {
            Intensity = 0.25,
            Spread = 1,
        }
    },
    afternoon = {
        Ambient = Color3.fromRGB(200, 147, 134),
        Brightness = 1,
        ColorShift_Bottom = Color3.fromRGB(109, 28, 28),
        ColorShift_Top = Color3.fromRGB(109, 28, 28),
        EnvironmentDiffuseScale = 0.5,
        EnvironmentSpecularScale = 0.0,
        OutdoorAmbient = Color3.fromRGB(255, 148, 148),
        ColorCorrection = {
            Contrast = 0.3,
            Saturation = 0.1,
        },
        SunRays = {
            Intensity = 0.5,
            Spread = 1,
        }
    },
    night = {
        Ambient = Color3.fromRGB(173, 200, 197),
        Brightness = 3,
        ColorShift_Bottom = Color3.fromRGB(159, 200, 198),
        ColorShift_Top = Color3.fromRGB(159, 200, 198),
        EnvironmentDiffuseScale = 0.5,
        EnvironmentSpecularScale = 0.5,
        OutdoorAmbient = Color3.fromRGB(173, 200, 197),
        ColorCorrection = {
            Contrast = 0.1,
            Saturation = -0.1,
        },
        SunRays = {
            Intensity = 0,
            Spread = 0,
        }
    },
}

module.clockTimeToTimeRange = {
    ["6"] = "day",
    ["16"] = "afternoon",
    ["21"] = "night"
}

return module