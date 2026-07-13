local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local Mts = Mod:find({"Table", "Mts"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local Promise = Mod:find({"Promise", "Promise"})
local BigBen = Mod:find({"Cronos", "BigBen"})

local ShowPetsState = Mts.makeEnum("ShowPetsState", {
    HideAll="HideAll",
    HideOthers="HideOthers",
    Show="Show",
})

local localPlayer = Players.LocalPlayer

local binderPlayerGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="PlayerGameState"})
local playerGameState = SharedSherlock:find({"Binders", "waitForInstToBind"}, {binder=binderPlayerGameState, inst=localPlayer})

local CharPetsC = {}
CharPetsC.__index = CharPetsC
CharPetsC.className = "CharPets"
CharPetsC.TAG_NAME = CharPetsC.className

-- Run for every character
function CharPetsC.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
        movers = {},
        animations = {},
        showPetsState = nil,
        pets = {},
    }
    setmetatable(self, CharPetsC)

    if not self:getFields() then return end

    self:createPetsFolder()
    self:handleGameStateEvents()
    self:handlePets()

    return self
end

function CharPetsC:handlePets()
    local function updatePetVisibility(state)
        local oldState = self.showPetsState
        if state.config.HideAllPets then
            --print("Hide all")
            self:hidePets()
            self.showPetsState = ShowPetsState.HideAll
        elseif state.config.HideOtherPets then
            if self.isCharLocal then
                --print("Hide other local")
                if (oldState == ShowPetsState.HideOthers) or (oldState == ShowPetsState.HideAll) then
                    --print("Hide other local show")
                    self:showPets()
                end
            else
                --print("Hide other not local")
                self:hidePets()
            end
            self.showPetsState = ShowPetsState.HideOthers
        else
            if not(
                oldState == ShowPetsState.Show
                or (self.isCharLocal and (oldState == ShowPetsState.HideOthers)))
            then
                --print("Show pets")
                self:showPets()
            end
            self.showPetsState = ShowPetsState.Show
        end
    end

    self._maid:Add(self.localPlayerState:getEvent(S.Stores, "Settings", "setHideOtherPets"):Connect(function(state, action)
        updatePetVisibility(state)
    end))
    self._maid:Add(self.localPlayerState:getEvent(S.Stores, "Settings", "setHideAllPets"):Connect(function(state, action)
        updatePetVisibility(state)
    end))
    updatePetVisibility(self.localPlayerState:get(S.Stores, "Settings"))
end

function CharPetsC:showPets()
    self:equipAllPets()
    self._maid:Add2(self:handlePetMovementWeld(), "PetMovement")
end

function CharPetsC:hidePets()
    self._maid:Remove("EquipPets")
    self._maid:Remove("PetMovement")

    -- self.movers = {}
    self.animations = {}

    self.PetsF:ClearAllChildren()
end

function CharPetsC:handlePetMovementWeld()
    local lastState = nil
    local function onStep()
        local moveUnitVector  = self.charParts.humanoid.MoveDirection.unit
        local humanoidState = self.charParts.humanoid:GetState()
        if
            (moveUnitVector.x == moveUnitVector.x) or
            (humanoidState == Enum.HumanoidStateType.Jumping) or
            (humanoidState == Enum.HumanoidStateType.Freefall) or
            (humanoidState == Enum.HumanoidStateType.Landed)
        then
            if lastState ~= "Run" then
                for _, animTracks in pairs(self.animations) do
                    animTracks.idle:Stop()
                    animTracks.run:Play()
                end
                lastState = "Run"
            end
        else
            if lastState ~= "Idle" then
                for _, animTracks in pairs(self.animations) do
                    animTracks.run:Stop()
                    animTracks.idle:Play()
                end
                lastState = "Idle"
            end
        end
    end
    return self._maid:Add(BigBen.every(1, "Stepped", "frame", true):Connect(onStep))
end

function CharPetsC:createPetsFolder()
    self.PetsF = self._maid:Add2(GaiaShared.create("Folder", {
        Name=("Pets/%s"):format(self.player.UserId),
        Parent = workspace.Collectables.Pets
    }))
end

function CharPetsC:createPetModel(petId, petData)
    local maid = Maid.new()

    local petModel = maid:Add2(Data.Pets.Pets.idData[petData.cId].Model:Clone())
    petModel:SetAttribute("cId", petData.cId)
    self.pets[petId] = petModel
    petModel.Name = petId

    return {petModel = petModel, maid = maid}
end

function CharPetsC:weldPet(petModel)
    local maid = Maid.new()

    petModel.Model.Extra:AddTag("Weld")
    for _, desc in ipairs(petModel.Model:GetDescendants()) do
        if desc:IsA("BasePart") then
            desc.Anchored = false
        end
    end

    return maid
end

function CharPetsC:addConstraintsWeld()
    local maid = Maid.new()
    for petId, Pet in pairs(self.pets) do
        local petHrp = Pet.Model.HumanoidRootPart

        Pet:PivotTo(self.cfs[petId])

        -- local A0 = maid:Add2(GaiaShared.create("Attachment", {
        --     Parent = petHrp,
        --     Name = "RootAttachment",
        --     CFrame = self.attachs[petId].WorldCFrame.Rotation,
        -- }))
        -- task.defer(function()
        --     maid:Add2(GaiaShared.create("RigidConstraint", {
        --         Parent = Pet,
        --         Attachment0 = A0,
        --         Attachment1 = self.attachs[petId],
        --     }))
        -- end)
        maid:Add2(GaiaShared.create("WeldConstraint", {
            Parent =petHrp,
            Part0 = petHrp,
            Part1 = self.charParts.hrp,
        }))
    end
    return maid
end

local TableUtils = Mod:find({"Table", "Utils"})
function CharPetsC:repositionPetsWeld()
    local maid = Maid.new()

    local numPets = TableUtils.len(self.pets)
    if numPets == 0 then return maid end
    local radius = 5 + numPets -- Need to be  a function of the number of pets. Specially if I add gamepasses or dev products that increase equip capacity.
    local n = 0
    local phy = -math.pi

    local theta
    if numPets == 1 then
        theta = 0
    else
        theta = (math.pi) / (numPets - 1)
    end

    maid:Add2(function()
        self.attachs = {}
    end)
    self.attachs = {}
    self.cfs = {}
    for petId, Pet in pairs(self.pets) do
        local cf0 = self.charParts.hrp:GetPivot()
        local cId = Pet:GetAttribute("cId")
        local petYOffset = Data.Pets.Pets.idData[cId].yOffset or 0
        local yOffset =
            - 0.5 * self.charParts.hrp.Size.Y
            + petYOffset
            + 5

        local radiusFactor = Data.Pets.Pets.idData[cId].radiusFactor or 1
        -- local cf1 = self.rootAttach.WorldCFrame
        -- theta", (360 * theta) / (2 * math.pi))
        self.attachs[petId] = maid:Add2(GaiaShared.create("Attachment", {
            Parent = self.rootAttach.Parent,
            CFrame =
                cf0 - cf0.Position
                + radiusFactor * radius * math.cos(n * theta + phy) * cf0.RightVector
                + radiusFactor * radius * math.sin(n * theta + phy) * cf0.LookVector
                + yOffset * cf0.UpVector,
            Name = ("Pet%s"):format(petId),
        }))

        self.cfs[petId] =
            cf0
            + radiusFactor * radius * math.cos(n * theta + phy) * cf0.RightVector
            + radiusFactor * radius * math.sin(n * theta + phy) * cf0.LookVector
            + yOffset * cf0.UpVector
        -- print("z1", petId, n * theta)
        -- local cf = cf0 + radiusFactor * radius * Vector3.new(math.cos(n * theta), 0, math.sin(n * theta)) + Vector3.new(0, yOffset, 0)
        -- Pet:PivotTo(cf0 + radiusFactor * radius * Vector3.new(math.cos(n * theta), 0, math.sin(n * theta)) + Vector3.new(0, yOffset, 0))
        n = n + 1
    end

    return maid
end

function CharPetsC:addAnimations(petId, petModel, petData)
    local maid = Maid.new()

    local animator = maid:Add2(GaiaShared.create("Animator", {
        Name = "Animator",
        Parent = petModel.Model.AnimationController,
    }))

    local cId = petData.cId
    local petCId = Data.Pets.Pets.idData[cId]
    local animations = Data.Animations.Animations.Pets.Pets[petCId.AnimationType]
    if not animations then return maid end

    maid:Add2(function()
        for name, track in pairs(self.animations[petId]) do
            track:Destroy()
        end
        self.animations[petId] = nil
    end)
    self.animations[petId] = {
        idle = animator:LoadAnimation(animations.Idle),
        run = animator:LoadAnimation(animations.Run),
    }

    return maid
end

local TableUtils = Mod:find({"Table", "Utils"})
function CharPetsC:equipPet(petId, petData)
    local maid = Maid.new()

    local res = self:createPetModel(petId, petData)
    local petModel = res.petModel
    maid:Add2(res.maid)
    -- maid:Add2(self:weldPet(petModel))
    for _, desc in ipairs(petModel.Model:GetDescendants()) do
        if desc:IsA("BasePart") then
            desc.Anchored = false
        end
    end
    petModel:PivotTo(self.charParts.hrp.CFrame)
    petModel.Parent = self.PetsF
    maid:Add2(self:addAnimations(petId, petModel, petData))

    return maid
end

function CharPetsC:unequipPet(petId)
    self.movers[petId] = nil
    local pet = self.PetsF:FindFirstChild(petId)
    if not pet then return end
    pet:Destroy()
    self.pets[petId] = nil
end

function CharPetsC:handleGameStateEvents()
    self._maid:Add2(
        playerGameState:getEvent(S.Session, "Pets", "setPlayerEqPets"):Connect(function(petsGameState, action)
            if
                self.showPetsState == ShowPetsState.Show
                or (self.isCharLocal and (self.showPetsState == ShowPetsState.HideOthers))
            then
                local playerPets = petsGameState.players[tostring(self.player.UserId)]
                local maid = self._maid:Add2(Maid.new(), "EquipPets")
                maid:Add2(function()
                    for petId, Pet in pairs(self.pets) do
                        Pet:Destroy()
                    end
                    self.pets = {}
                end)
                for petId, petData in pairs(playerPets) do
                    maid:Add2(self:equipPet(petId, petData))
                end
                maid:Add2(self:repositionPetsWeld())
                maid:Add2(self:addConstraintsWeld())
            end
        end)
    )
end

function CharPetsC:equipAllPets()
    local petsGameState = playerGameState:get(S.Session, "Pets")
    local playerPets = petsGameState.players[tostring(self.player.UserId)]
    local maid = self._maid:Add2(Maid.new(), "EquipPets")
    maid:Add2(function()
        for petId, Pet in pairs(self.pets) do
            Pet:Destroy()
        end
        self.pets = {}
    end)
    for petId, petData in pairs(playerPets) do
        maid:Add2(self:equipPet(petId, petData))
    end
    maid:Add2(self:repositionPetsWeld())
    maid:Add2(self:addConstraintsWeld())
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharPetsC:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.player = Players:FindFirstChild(self.char.Name)
            if not self.player then return end

            self.isCharLocal = (self.char == localPlayer.Character)

            do
                local bindersData = {
                    {"CharParts", self.char},
                }
                if not BinderUtils.addBindersToTable(self, bindersData) then return end
            end
            local bindersData = {
                {"PlayerState", localPlayer},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end
            self.localPlayerState = self.playerState

            local petsGameState = playerGameState:get(S.Session, "Pets")
            local playerPets = petsGameState.players[tostring(self.player.UserId)]
            if not playerPets then return end

            self.rootAttach = ComposedKey.getFirstDescendant(self.char, {"HumanoidRootPart", "RootAttachment"})
            if not self.rootAttach then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=nil
    })
end

function CharPetsC:Destroy()
    self._maid:Destroy()
end

return CharPetsC