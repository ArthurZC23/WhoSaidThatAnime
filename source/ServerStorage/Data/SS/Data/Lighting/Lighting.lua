local module = {}

module.idData = {
    ["0"] = {
        name = "Engine",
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
                Offset = 1,
                Color = Color3.fromRGB(218, 211, 255),
                Decay = Color3.fromRGB(54, 71, 92),
                Glare = 0,
                Haze = 2,
            },
            SunRays = {
                Enabled = false,
                Intensity = 1e-2,
                Spread = 1e-1,
            },
            Sky = {
                CelestialBodiesShown = true,
                MoonAngularSize = 11,
                MoonTextureId = "",
                SkyboxBk = "",
                SkyboxDn = "",
                SkyboxFt = "",
                SkyboxLf = "",
                SkyboxRt = "",
                SkyboxUp = "",
                StarCount = 3000,
                SunAngularSize = 11,
                SunTextureId = "",
            },
            Lighting = {
                Ambient = Color3.fromRGB(141, 141, 141),
                Brightness = 3,
                ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
                ColorShift_Top = Color3.fromRGB(221, 211, 255),
                EnvironmentDiffuseScale = 0,
                EnvironmentSpecularScale = 0,
                GlobalShadows = true,
                OutdoorAmbient = Color3.fromRGB(141, 141, 141),
                ShadowSoftness = 0.17, -- Tecnology: Future
                -- FogColor = Color3.fromRGB(128, 128, 128),
                -- FogEnd = 1e3,
                -- FogStart = 100,
                GeographicLatitude = 0,
                ExposureCompensation = 0,
                TimeOfDay = "14:30:00",
            },
        },
    },
    ["1"] = {
        name = "default",
        props = {
            Sky = "Cartoon",
            Atmosphere = {
                Density = 0,
                Offset = 0,
                Color = Color3.fromRGB(255, 255, 255),
                Decay = Color3.fromRGB(255, 255, 255),
                Glare = 0,
                Haze = 0,
            },
            Blur = {
                Size = 0,
            },
            Bloom = {
                Enabled = false,
            },
            ColorCorrection = {
                Brightness = 0.015,
                Contrast = 0.244,
                Saturation = 0.15,
                TintColor = Color3.fromRGB(255, 255, 255),
            },
            DepthOfField = {
                Enabled = false,
            },
            Lighting = {
                Ambient = Color3.fromRGB(103, 103, 103),
                Brightness = 3.3,
                ColorShift_Bottom = Color3.fromRGB(0, 0, 0),
                ColorShift_Top = Color3.fromRGB(0, 0, 0),
                EnvironmentDiffuseScale = 0,
                EnvironmentSpecularScale = 0.45,
                OutdoorAmbient = Color3.fromRGB(128, 128, 128),
                GeographicLatitude = 0,
                ExposureCompensation = 0,
                TimeOfDay = "11:00:00",
            },
            SunRays = {
                Intensity = 0.071,
                Spread = 0.576,
            }
        },
    },
    ["2"] = {
        name = "GameEventInferno",
        props = {
            Sky = "Inferno",
            Blur = {
                Size = 0,
            },
            Bloom = {
                Enabled = true,
                Intensity = 0.15,
                Size = 24,
                Threshold = 0.8,
            },
            ColorCorrection = {
                Enabled = true,
                Brightness = 0,
                Contrast = 0.44,
                Saturation = 0.25,
                TintColor = Color3.fromRGB(255, 255, 255)
            },
            DepthOfField = {
                Enabled = false,
            },
            Atmosphere = {
                Density = 0.47,
                Offset = 0,
                Color = Color3.fromRGB(180, 198, 238),
                Decay = Color3.fromRGB(42, 50, 80),
                Glare = 0,
                Haze = 2.4,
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
                OutdoorAmbient = Color3.fromRGB(44, 45, 63),
                GeographicLatitude = 49.205,
                ExposureCompensation = 0,
                TimeOfDay = "11:00:00",
                -- ShadowSoftness = 0.17, -- Tecnology: Future
                -- FogColor = Color3.fromRGB(128, 128, 128),
                -- FogEnd = 1e3,
                -- FogStart = 100,
            },
        },
    },
}

module.nameData = {}

for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
end

return module