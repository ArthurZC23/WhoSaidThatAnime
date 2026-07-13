local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local TableUtils = Mod:find({"Table", "Utils"})

local Data = script:FindFirstAncestor("Data")
local S = require(Data.Strings.Strings)
local CharData = require(Data.Char.Char)

local module = {}

module.idData = {
    ["1"] = {
        name = "SpeedCoil",
        viewName = "Speed Coil",
        toolType = "Coil",
        speed = math.ceil(CharData.speed.default * 1.1),
        tags = {
            "ToolGamePassCheck",
            "SpeedCoil",
        },
        gamepass = S.SpeedCoilGp,
        ui = {},
    },
    ["2"] = {
        name = "GravityCoil",
        viewName = "Gravity Coil",
        toolType = "Coil",
        tags = {
            "GravityCoil",
        },
        ui = {},
    },
    ["3"] = {
        name = "FlashSpeed",
        viewName = "Flash Speed",
        toolType = "FlashSpeed",
        toolThumbnail = "rbxassetid://100170959024166",
        tags = {
            "FlashSpeed",
        },
        speed = 80,
        Particles = "FlashSpeed",
        Trail = "FlashSpeed",
        ui = {},
    },
    ["4"] = {
        name = "FlashSpeed100",
        viewName = "Flash Speed 100",
        toolType = "FlashSpeed",
        toolThumbnail = "rbxassetid://123448943724962",
        tags = {
            "FlashSpeed",
        },
        speed = 120,
        Particles = "FlashSpeed100",
        Trail = "FlashSpeed100",
        ui = {},
    },
    ["5"] = {
        name = "FlashSpeed999",
        viewName = "Flash Speed 999",
        toolType = "FlashSpeed",
        toolThumbnail = "rbxassetid://136058924152552",
        tags = {
            "FlashSpeed",
        },
        speed = 160,
        Particles = "FlashSpeed999",
        Trail = "FlashSpeed999",
        ui = {},
    },
    ["10"] = {
        name = "BasicSlap",
        viewName = "Slap",
        toolType = "Slap",
        -- debuff = {
        --     name = "Freeze",
        --     duration = 4,
        -- },
        slapPowerX = 1,
        slapPowerY = 1,
        tags = {
            "ToolGamePassCheck",
            "BasicSlap",
            "FlingeWeapon",
        },
        gamepass = S.BasicSlapGp,
        ui = {},
    },
    ["11"] = {
        name = "RainbowCarpet",
        viewName = "Rainbow Carpet",
        toolType = "Fly",
        tags = {
            "ToolGamePassCheck",
            "RainbowCarpet",
            "Fly",
        },
        gamepass = S.RainbowCarpetGp,
        ui = {},
    },
    ["12"] = {
        name = "SaddleWorm",
        viewName = "Ride Worm",
        toolType = "Misc",
        tags = {
            "SaddleWorm",
        },
        ui = {},
    },
    -- ["12"] = {
    --     name = "FreezeRay",
    --     viewName = "Freeze Ray",
    --     toolType = "Gun",
    --     tags = {
    --         "Gun",
    --     },
    --     ui = {},
    -- },
    -- ["14"] = {
    --     name = "LaserGun",
    --     viewName = "Laser Gun",
    --     toolType = "Gun",
    --     tags = {
    --         "Gun",
    --     },
    --     ui = {},
    -- },
    -- ["15"] = {
    --     name = "BanHammer",
    --     viewName = "Ban Hammer",
    --     toolType = "Slap",
    --     slapPowerX = 1,
    --     slapPowerY = 1,
    --     tags = {
    --         "FlingeWeapon",
    --     },
    --     ui = {},
    -- },
}

module.nameData = {}

for id, data in pairs(module.idData) do
    data.toolName = data.toolName or data.viewName
    data.ui.vpf = data.ui.vpf or {}
    if data.toolType == "Slap" then
        data.ui.vpf.CameraAngles = data.ui.vpf.CameraAngles or Vector3.new(0, 0, 0.25 * math.pi)
        data.ui.vpf.CameraPosition = data.ui.vpf.CameraPosition or Vector3.new(-4, 0, 0)
        data.ui.vpf.CameraPositionOffset = data.ui.vpf.CameraPositionOffset or Vector3.new(0, 0, -1)
    elseif data.toolType == "Coil" then
        data.ui.vpf.CameraAngles = data.ui.vpf.CameraAngles or Vector3.new(0, 0, 0)
        data.ui.vpf.CameraPosition = data.ui.vpf.CameraPosition or Vector3.new(-2.5, 0, 0)
        data.ui.vpf.CameraPositionOffset = data.ui.vpf.CameraPositionOffset or Vector3.new(0, 0, 0)
    elseif data.toolType == "Trap" then
        data.ui.vpf.CameraAngles = data.ui.vpf.CameraAngles or Vector3.new(0, 0, 0)
        data.ui.vpf.CameraPosition = data.ui.vpf.CameraPosition or Vector3.new(0, 0, -2.4)
        data.ui.vpf.CameraPositionOffset = data.ui.vpf.CameraPositionOffset or Vector3.new(0, 0, 0)
    end

    if not data.ui.LayoutOrder then
        data.ui.LayoutOrder = tonumber(id)
    end
    data.Tool = ReplicatedStorage.Assets.Tools[id].Tool
    data.Tool.TextureId = data.toolThumbnail or data.Tool.TextureId
    data.Tool.CanBeDropped = false
    data.Tool.RequiresHandle = true
    data.Tool.Name = data.toolName
    data.Tool:SetAttribute("toolType", "BasicTools")
    data.Tool:SetAttribute("BasicToolsId", id)
    for _, desc in ipairs(data.Tool.Model:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        desc.Massless = true
        desc.CanCollide = false
        desc.Anchored = false
        if not desc:GetAttribute("transpDefault") then
            desc:SetAttribute("transpDefault", 0)
        end
    end

    data.ShopModel = data.Tool

    data.id = id
    module.nameData[data.name] = data
end

return module