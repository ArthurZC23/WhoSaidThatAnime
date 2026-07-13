-- This could be a movie. It doesn't need to change folders, only add tracks.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Bach = Mod:find({"Bach", "Bach"})
local Cronos = Mod:find({"Cronos", "Cronos"})
local Maid = Mod:find({"Maid"})
local Promise = Mod:find({"Promise", "Promise"})
local ClientSherlock = Mod:find({"Sherlocks", "Client"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local KubrickFolder = ReplicatedStorage.Shared.All.Kubrick
local CameraMan = require(KubrickFolder.Controllers.CameraMan.CameraMan)
local Data = Mod:find({"Data", "Data"})
local PetsData = Data.Pets.Pets
local PetsEvolData = Data.Pets.Evolution
local S = Data.Strings.Strings
local GaiaShared = Mod:find({"Gaia", "Shared"})
local PetNormalization = require(ReplicatedStorage.Shared.GameGenre.Pets.PetNormalization)
local LocalData = Mod:find({"Data", "LocalData"})

local player = Players.LocalPlayer
local binder = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerState"})
local playerState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binder, inst=player})

local Assets = ReplicatedStorage.Assets
local Guis = Assets.Guis
local Particles = Assets.Particles

local DisableGuisBE = ReplicatedStorage.Bindables.Events:WaitForChild("DisableGuis")

local Blur = Lighting.Blur

local Hatcher = {}
Hatcher.__index = Hatcher
Hatcher.className = "Hatcher"
Hatcher.TAG_NAME = Hatcher.className

function Hatcher.new(entity)
    -- play the hatch movie
    local self = {}
    setmetatable(self, Hatcher)
    self.entity = entity
    self._maid = Maid.new()

    self.HatchEggMovieRE = entity.RootModel
        :WaitForChild("Remotes"):WaitForChild("Events"):WaitForChild("HatchEggMovie")

    self:handleMovie()

    return self
end

local function addVpSticker(egg, eggIdx, numEggs)
    local VPStickerFolder = Instance.new("Folder")
    VPStickerFolder.Name = "ViewportSticker"

    local function _getInitialOffsetValueForEgg()
        if numEggs == 1 then
            return Vector3.new(0, 10, 0)
        elseif numEggs == 3 then
            return Vector3.new(-9 + (eggIdx - 1) * 9, 10, 0)
        end
    end

    local OffsetV = Instance.new("Vector3Value")
    OffsetV.Name = "Offset"
    OffsetV.Value = _getInitialOffsetValueForEgg()
    OffsetV.Parent = VPStickerFolder

    local OffsetLookV = Instance.new("Vector3Value")
    OffsetLookV.Name = "OffsetLook"
    OffsetLookV.Value = Vector3.new(0, 0, -10)
    OffsetLookV.Parent = VPStickerFolder

    local lookV = Instance.new("Vector3Value")
    lookV.Name = "Look"
    lookV.Value = Vector3.new(0, 0, 0)
    lookV.Parent = VPStickerFolder

    VPStickerFolder.Parent = egg

    CollectionService:AddTag(egg, "ViewportSticker")
end

local function getPetData(cIds, newDiscovery)
    local petsData = {}
    for _, cId in ipairs(cIds) do
        local data = {
            petName = PetsData.idData[cId].viewName.Text,
            -- petRarity = PetsData.idData[cId].rarity.value,
            newDiscovery = newDiscovery[cId],
            evolType = PetsData.idData[cId].evolType,
        }
        local petHatchModel = PetsData.idData[cId].hatchModel
        if petHatchModel then
            data.petModel = petHatchModel:Clone()
            data.hasHatchModel = true
        else
            data.petModel = PetsData.idData[cId].Model:Clone()
        end
        table.insert(petsData, data)
    end
    return petsData
end

local function dropEggs(eggs, scale)
    local tweenInfo = TweenInfo.new(
        1/scale,
        Enum.EasingStyle.Bounce,
        Enum.EasingDirection.Out,
        0,
        false,
        0
    )

    for _, egg in ipairs(eggs) do
        local offsetV = egg.ViewportSticker.Offset
        local tween = TweenService:Create(
            offsetV,
            tweenInfo,
            {Value=offsetV.Value * Vector3.new(1, 0, 1) + Vector3.new(0, -0.2, 0)}
        )
        tween:Play()
    end
end

local function playEggHatchAnim(petEggs, scale)
    for _, egg in ipairs(petEggs) do
        local animCtrl = egg.AnimationController

        local animator = Instance.new("Animator")
        animator.Name = "Animator"
        animator.Parent = animCtrl

        local function updatePlaySpeed()
            local t = 0
            local alpha = 0.1
            local k = 4 -- play anim faster
            local f = function(x)
                return scale * (1 + k * (1 - math.exp(-alpha * x)))
            end
            return function ()
                local res = f(t)
                t = t + 1
                return t, res
            end
        end

        local update = updatePlaySpeed()

        local animation = Data.Animations.Animations.Pets.PetEgg.Hatch
        local animTrack = animator:LoadAnimation(animation)
        local playSpeed = 1 * scale
        animTrack:GetMarkerReachedSignal("Start"):Connect(function()
            Bach:play("EggHatch1", Bach.SoundTypes["SfxGui"], {
                soundProps={
                    PlaybackSpeed=(0.5 * playSpeed) / (2.5)
                }
            })
        end)
        animTrack:GetMarkerReachedSignal("Finish"):Connect(function()
            local t
            t, playSpeed = update()
            if t > 8 then
                animTrack:Stop()
            else
                animTrack:AdjustSpeed(playSpeed)
            end
        end)
        animTrack:Play(0.100000001, 1, scale)


    end
end

local function hatchEgg(petsData, petEggs, pets, scale)

    Bach:play("Prize1", Bach.SoundTypes["SfxGui"])

    for i, egg in ipairs(petEggs) do

        local stickerState = egg.ViewportSticker:Clone()

        local animCtrl = egg.AnimationController
        local animator = animCtrl.Animator
        local animation = Data.Animations.Animations.Pets.PetEgg.Hatch
        local animTrack = animator:LoadAnimation(animation)
        animTrack:Stop()

        egg:Destroy()

        local petD = petsData[i]
        local petModel = petD.petModel
        local petDataGui = Guis.Pets.PetEgg.PetData:Clone()

        if not petD.hasHatchModel then PetNormalization.normalize(petModel, 1.5) end

        -- Create VFX

        local hrp = petModel.Model.HumanoidRootPart
        local attach = GaiaShared.create("Attachment", {
            Name = "ParticlesAttachment"
        })

        local cf, size = petModel.Model:GetBoundingBox()
        attach.Position = attach.Position - 0.55 * size.Z * Vector3.new(0, 0, 1)

        -- GaiaShared.create("Part", {
        --     Color=Color3.fromRGB(255, 0, 0),
        --     Anchored=true,
        --     CanCollide=false,
        --     Size=Vector3.new(5, 5, 5),
        --     Position=attach.WorldPosition,
        --     Parent=petModel
        -- })


        local particles = Particles.Pets.PetEgg.Smoke:Clone()
        particles.Parent = attach
        attach.Parent = hrp

        petDataGui.References.PetName.Value.Text = petD.petName
        petDataGui.References.PetName.Value.TextTransparency = 1
        petDataGui.References.PetRarity.Value.Visible = false
        -- petDataGui.References.PetRarity.Value.Text = petD.petRarity
        -- petDataGui.References.PetRarity.Value.TextTransparency = 1
        if petD.newDiscovery then
            petDataGui.References.NewPet.Value.Visible = true
        end
        petDataGui.References.NewPet.Value.TextTransparency = 1

        if petD.evolType ~= PetsEvolData.evolutions.Normal then
            petDataGui.References.PetEvolution.Value.Text = petD.evolType
            petDataGui.References.PetEvolution.Value.Visible = true
        end
        petDataGui.References.PetEvolution.Value.TextTransparency = 1

        petDataGui.Adornee = petModel.Model.HumanoidRootPart
        petDataGui.Enabled = true
        petDataGui.Parent = petModel

        particles:Emit(45)

        local tweenInfo = TweenInfo.new(
            0.5/scale,
            Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out,
            0,
            false,
            0
        )

        local refNames = {"PetName", "PetRarity", "NewPet", "PetEvolution"}
        for _, refName in ipairs(refNames) do
            local tween = TweenService:Create(
                petDataGui.References[refName].Value,
                tweenInfo,
                {TextTransparency=0}
            )
            tween:Play()
        end

        local function _getInitialOffsetValueForPet(petIdx, numPets)
            if numPets == 1 then
                return Vector3.new(0, 0, 0)
            elseif numPets == 3 then
                return Vector3.new(-3 + (petIdx - 1) * 3, 0, 0)
            end
        end

        stickerState.OffsetLook.Value = Vector3.new(0, 0, -4)
        stickerState.Offset.Value = _getInitialOffsetValueForPet(i, #petEggs)
        stickerState.Look.Value = Vector3.new(-1, -0.5, 0)

        stickerState.Parent = petModel
        CollectionService:AddTag(petModel, "ViewportSticker")
        petModel.Parent = workspace.Tmp

        table.insert(pets, petModel)
    end
end

local function petFadeOut(pets, scale)

    local tweenInfo = TweenInfo.new(
        0.5/scale,
        Enum.EasingStyle.Back,
        Enum.EasingDirection.In,
        0,
        false,
        0
    )

    for _, pet in ipairs(pets) do
        local offsetV = pet.ViewportSticker.Offset
        local tween = TweenService:Create(
            offsetV,
            tweenInfo,
            {Value=offsetV.Value + Vector3.new(0, -10, 0)}
        )
        tween:Play()
    end
    Promise.delay(1/scale)
        :andThen(function ()
            for _, pet in ipairs(pets) do
                pet:Destroy()
            end
        end)
    Bach:play("Woosh1", Bach.SoundTypes["SfxGui"], {})
end

function Hatcher:handleMovie()
    self.HatchEggMovieRE.OnClientEvent:Connect(function(cIds, newDiscovery)
        local cameraMan = CameraMan.new()
        Promise.try(function()
            pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false) end)
            Blur.Enabled = false

            local scale = 1
            local boostsState = playerState:get("Stores", "Boosts")
            if boostsState.FastHatch then
                scale = 2
            end

            local pageManager = ClientSherlock:find({"PageManager", "FrontPage"})
            pageManager:close()

            local petEggs = {}
            for i=1, #cIds do
                local egg = self.entity.Egg:Clone()
                --egg.Size = Vector3.new(5.412, 5.971, 5.163)
                addVpSticker(egg, i, #cIds)
                egg.Parent = workspace.Tmp
                petEggs[i] = egg
            end

            local petsData = getPetData(cIds, newDiscovery)

            local pets = {}
            local promises = {}

            --DisableGuisBE:Fire("Disable")
            do
                local t = 0

                cameraMan:adjustZoom(
                    LocalData.Camera.Camera.Zoom.HatchPetEgg.CameraMinZoomDistance,
                    LocalData.Camera.Camera.Zoom.HatchPetEgg.CameraMaxZoomDistance
                )

                Bach:play("Woosh1", Bach.SoundTypes.SfxGui)

                dropEggs(petEggs, scale)

            end

            do
                local t = 1.2/scale
                local prom = Promise.delay(t):andThen(function ()
                    playEggHatchAnim(petEggs, scale)
                end)
                table.insert(promises, prom)
            end

            do
                local t = 5/scale
                local prom = Promise.delay(t):andThen(function ()
                    hatchEgg(petsData, petEggs, pets, scale)
                end)
                table.insert(promises, prom)
            end

            do
                local t = 7/scale
                local prom = Promise.delay(t):andThen(function ()
                    petFadeOut(pets, scale)
                    Cronos.wait(1.2/scale)
                end)
                table.insert(promises, prom)
            end

            local okProms, err = Promise.all(promises):await()
            if not okProms then warn(tostring(err)) end
        end)
        :finally(function()
            pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true) end)
            cameraMan:adjustZoom(
                LocalData.Camera.Camera.Zoom.Default.CameraMinZoomDistance,
                LocalData.Camera.Camera.Zoom.Default.CameraMaxZoomDistance
            )

            --DisableGuisBE:Fire("Enable")
            Blur.Enabled = true

            self.HatchEggMovieRE:FireServer()
        end)
    end)
end

function Hatcher:Destroy()
    self._maid:Destroy()
end

return Hatcher