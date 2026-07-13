local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})
local HumanoidData = Data.Char.Humanoid
local LocalData = Mod:find({"Data", "LocalData"})
local CameraViewsData = LocalData.Camera.CameraViews
local PetsGridStates = Data.Pets.GridStates

local module = {}

module.getInitialSession = function()
    return {
        Admin = {
            experience = {
                placeId = nil,
            },
        },
        Teleport = {
            cf = nil,
            kwargs = nil,
            isTeleporting = nil,
        },
        Humanoid = {

        },
        CameraView = {
            view = CameraViewsData.views.Standard,
        },
------------------------
        AvatarGui = {
            -- like eq st
            viewTab = nil,
            tabs = {
                -- tab1 = tab2
            },
            assetsCache = {},
        },
        ShopGui = {
            -- like eq st
            viewTab = nil,
        },
        Mutators = {

        },
        SpinWheelGui = {
            viewTab = nil,
        },
        Troll = {
            on = false,
            target = {},
        },
        PetsGui = {
            gridState = PetsGridStates.ViewPetDetails,
            arePetsLoaded = false,
        },
    }
end

return module