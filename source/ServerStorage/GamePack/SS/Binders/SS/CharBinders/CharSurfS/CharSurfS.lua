local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local TableUtils = Mod:find({"Table", "Utils"})
local PlayerUtils = Mod:find({"PlayerUtils", "PlayerUtils"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local Collisions = Mod:find({"Collisions"})
local CollisionsGroups = Data.Collisions.CollisionGroupsData
local Promise = Mod:find({"Promise", "Promise"})

local function setAttributes()

end
setAttributes()

local CharSurfS = {}
CharSurfS.__index = CharSurfS
CharSurfS.className = "CharSurf"
CharSurfS.TAG_NAME = CharSurfS.className

function CharSurfS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharSurfS)

    if not self:getFields() then return end
    self:createRemotes()
    self:loadAnimations()
    self:setPlayerNetwork()
    self:handleSurf()
    -- self:handleWeldCharToWave()

    return self
end

function CharSurfS:loadAnimations()
    self.tracks = {}
    local Animations = Data.Animations.Animations.R15.Actions
    local animData = {
        {
            name = "Surf",
            anim = Animations.Surf,
            markerCbs = {},
        },
        {
            name = "LieOnBoard",
            anim = Animations.LieOnBoard,
            markerCbs = {},
        },
        {
            name = "SpinOnBoard",
            anim = Animations.SpinOnBoard,
            markerCbs = {},
        },
    }
    for i, aData in ipairs(animData) do
        local track = self._maid:Add2(self.charParts.animator:LoadAnimation(aData.anim))
        self.tracks[aData.name] = track
        for _, markerData in ipairs(aData.markerCbs) do
            self._maid:Add(track:GetMarkerReachedSignal(markerData.event):Connect(function()
                self[markerData.cb](self, markerData.kwargs)
            end))
        end
    end

    -- task.delay(5, function()
    --     print("LieOnBoard")
    --     self.tracks.LieOnBoard:Play()
    -- end)
end

function CharSurfS:playAnimation()
    local maid = Maid.new()

    maid:Add2(function()
        self.tracks.Surf:Stop()
    end)
    self.tracks.Surf:Play()

    return maid
end

function CharSurfS:setSurfboard(assetData)
    local maid = Maid.new()

    local res = {maid = maid}

    local Collectable = maid:Add2(assetData.Model:Clone())
    res.Collectable = Collectable
    Collisions.setCollisionGroupRecursive(Collectable, CollisionsGroups.names.Collectable)
    Collectable:ScaleTo(1.5)
    self.CollectableBoard = Collectable
    self.CollectableBoardPp = Collectable.PrimaryPart
    maid:Add2(function()
        self.CollectableBoard = nil
        self.CollectableBoardPp = nil
        self.CharSurfBoardConstraint = nil
    end)

    -- self.collectableUtils:setMutators(Collectable, collState.mutators)
    local SurfBoard = Collectable.SurfBoard
    local Attach0 = maid:Add2(GaiaShared.create("Attachment", {
        Parent = self.charParts.hrp,
    }))
    local ySize = 0.5 * self.charParts.hrp.Size.Y + self.charParts.leftUpperLeg.Size.Y + self.charParts.leftLowerLeg.Size.Y - 1
    local Attach1 = SurfBoard.AttachmentSurf
    Attach0.WorldCFrame = self.charSurfAttach.WorldCFrame + Vector3.new(0, -ySize, 0)
    Collectable:PivotTo(Attach0.WorldCFrame)

    local Humanoid = Collectable:FindFirstChild("Humanoid")
    if Humanoid then
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
        Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        Humanoid.PlatformStand = true
    end

    for i, desc in ipairs(Collectable:GetDescendants()) do
        if desc:IsA("BasePart") then
            desc.CanCollide = false
            desc.Massless = true
            desc.Anchored = false
            desc.Transparency = 1
        elseif desc:IsA("Trail") then
            desc.Enabled = false
        elseif desc:IsA("ParticleEmitter") then
            desc.Enabled = false
        end
    end

    self.CharSurfBoardConstraint = GaiaShared.create("RigidConstraint", {
        Attachment0 = Attach0,
        Attachment1 = Attach1,
        Parent = Collectable,
    })

    Collectable.Name = ("SurfBoard_%s"):format(self.player.UserId)
    Collectable.Parent = workspace.Tmp.CollectablesSurf

    return res
end

function CharSurfS:handleSurf()
    self.network:Connect(self.StartSurfRE.OnServerEvent, function(player, SurfAttachment)
        local maid = self._maid:Add2(Maid.new(), "Surf")

        self.maidSurf = maid

        maid:Add2(Promise.delay(60):andThen(function()
            self._maid:Remove(Maid.new(), "Surf")
        end))

        maid:Add2(function()
            self.maidSurf = nil
            do
                local action = {
                    name = "stopSurf",
                }
                self.charState:set(S.Session, "Collectables", action)
            end
        end)

        local grabs = self.charState:get(S.Session, "Collectables").grabs
        local idx = #grabs
        local assetId = grabs[idx].id
        local mu = grabs[idx].mu
        local assetData = Data.Collectables.Collectables.idData[assetId]

        maid:Add2(self:playAnimation())
        local res = self:setSurfboard(assetData)
        maid:Add2(res.maid)

        maid:Add2(function()
            task.delay(0.5, function()
                for _, desc in ipairs(self.char:GetDescendants()) do
                    if not desc:IsA("BasePart") then continue end
                    local prop = self.charProps.props[desc]
                    if not prop then continue end
                    prop:removeCause("Transparency", "Surf", 1)
                end
            end)
        end)
        for _, desc in ipairs(self.char:GetDescendants()) do
            if not desc:IsA("BasePart") then continue end
            local prop = self.charProps.props[desc]
            if not prop then continue end
            -- desc.Transparency = 1
            prop:set("Transparency", "Surf", 1)
        end

        do
            local action = {
                name = "startSurf",
            }
            self.charState:set(S.Session, "Collectables", action)
        end
    end)

    self.network:Connect(self.SurfJumpRE.OnServerEvent, function()
        self.tracks.Surf:Stop()
        self.tracks.LieOnBoard:Play(nil, nil, 2)
        self.maidSurf:Add2(Promise.fromEvent(self.tracks.LieOnBoard.Stopped)
        :andThen(function()
            if self.CharSurfBoardConstraint then
                self.CharSurfBoardConstraint.Enabled = false
            end
            if self.CollectableBoard then
                self.maidSurf:Add2(GaiaShared.create("WeldConstraint", {
                    Parent =self.CollectableBoardPp,
                    Part0 = self.charParts.upperTorso,
                    Part1 = self.CollectableBoardPp,
                }))
            end
            self.maidSurf:Add2(function()
                self.tracks.SpinOnBoard:Stop()
            end)
            self.tracks.SpinOnBoard:Play(nil, nil, 2)
        end))



        -- Remove foam particles
        -- Stop when surf maid is destroy
        -- Keep track of direction in client
        -- Add jump sfx
        -- add landing sfx and rocket vfx
    end)

    self.network:Connect(self.StopSurfRE.OnServerEvent, function(player, SurfAttachment)
        self._maid:Remove("Surf")
    end)
end

function CharSurfS:handleWeldCharToWave()
    self.network:Connect(self.WeldCharToWaveRE.OnServerEvent, function(player, SurfAttachment)
        self.RigidConstraint = self._maid:Add2(GaiaShared.create("RigidConstraint", {
            Parent = self.charParts.hrp,
            Attachment0 = SurfAttachment,
            Attachment1 = self.charSurfAttach,
        }))
    end)
end

function CharSurfS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.char, {
        events = {"StartSurf", "StopSurf", "SurfJump"},
        functions = {},
    }))
end

function CharSurfS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharSurfS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.player = PlayerUtils:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            self.rootJoint = ComposedKey.getFirstDescendant(self.char, {"LowerTorso", "Root"})
            if not self.rootJoint then return end

            local bindersData = {
                {"CharParts", self.char},
                {"CharState", self.char},
                {"CharProps", self.char},
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            self.charSurfAttach = ComposedKey.getFirstDescendant(self.char, {"HumanoidRootPart", "RootAttachment"})
            if not self.charSurfAttach then return end

            self.WaistRigAttachment = ComposedKey.getFirstDescendant(self.char, {"UpperTorso", "WaistRigAttachment"})
            if not self.WaistRigAttachment then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=nil
    })
end

function CharSurfS:Destroy()
    self._maid:Destroy()
end

return CharSurfS