warn("Here")

--[[
    1. Remove all other waves while surfing - Ok
    1.1. - Remove Guis - Ok
    2. Add foam particles - Ok
    3.1. Jump to base - Ok
    3. Add board - Ok
    3.2. Animation - Ok
    3.4. Sfx - Ok
    3.5. Bigger surf tail - Ok
    3.3 Camera spring - Ok
    3.6 - Fix player touching on wave after releasing from previous wave - Ok
    3.7. Claim item - Ok
    3.9. Add movement
    6. Add stuff you can grab while surfing (move to the sides with keys, tocuh or lateral cotrol movements)
    3.10 Add cards
    3.8. Put on base
------------------------------------

]]--

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local CharUtils = Mod:find({"CharUtils", "CharUtils"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Promise = Mod:find({"Promise", "Promise"})
local Functional = Mod:find({"Functional"})
local BigBen = Mod:find({"Cronos", "BigBen"})

local function setAttributes()

end
setAttributes()

local CharSurfC = {}
CharSurfC.__index = CharSurfC
CharSurfC.className = "CharSurf"
CharSurfC.TAG_NAME = CharSurfC.className

function CharSurfC.new(char)
    local isLocalChar, player = CharUtils.isLocalChar(char)
    if not isLocalChar then return end

    local self = {
        player = player,
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharSurfC)

    if not self:getFields() then return end
    self:createAntiGravity()

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function CharSurfC:createAntiGravity()
    self.antiGravity = self._maid:Add2(GaiaShared.create("VectorForce", {
        Parent = self.char,
        ApplyAtCenterOfMass = true,
        Attachment0 = self.rootAttach,
        Enabled = false,
    }))
end

local camera = workspace.CurrentCamera
local TweenService = game:GetService("TweenService")
function CharSurfC:setCamera()
    local maid = self._maid:Add2(Maid.new(), "setCamera1")
    local tweenInfo = TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.InOut, 0, false, 0)
    local goal = {FieldOfView = 120}
    local tween = TweenService:Create(camera, tweenInfo, goal)
    tween:Play()

    camera.CameraType = Enum.CameraType.Scriptable

    maid:Add2(function()
        camera.CameraType = Enum.CameraType.Custom
        tween:Pause()
        tween:Destroy()
        camera.FieldOfView = 70
    end)

    maid:Add(BigBen.every(1, "Heartbeat", "frame", true):Connect(function()
        -- workspace.CurrentCamera.CFrame = cf0 - 12 * cf0.LookVector + 16 * cf0.UpVector + 4 * cf0.RightVector -- GREAT
        local cf0 = self.charParts.hrp.CFrame
        workspace.CurrentCamera.CFrame = cf0 - 14 * cf0.LookVector + 16 * cf0.UpVector + 4 * cf0.RightVector -- GREAT
    end))
end


local DisableGuisSE = SharedSherlock:find({"Bindable", "async"}, {root=ReplicatedStorage, signal="DisableGuis"})
function CharSurfC:setGuis()
    local maid = Maid.new()
    maid:Add2(function()
        DisableGuisSE:Fire("Enable")
    end)
    DisableGuisSE:Fire("Disable", "exceptions", {
        ["Surf"] = true,
    })

    return maid
end

local CollectionService = game:GetService("CollectionService")
local Bezier = Mod:find({"Math", "Bezier"})
function CharSurfC:start(KillerBlockProto, SurfAttachmentProto)
    local maid = self._maid:Add2(Maid.new(), "Start")

    self.player:SetAttribute("isSurfing", true)

    local KillerBlock = KillerBlockProto:Clone()
    for i, tag in ipairs(CollectionService:GetTags(KillerBlock)) do
        KillerBlock:RemoveTag(tag)
    end
    for _, desc in ipairs(KillerBlock.Model:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        desc.Transparency = 0.5
    end
    local BillboardGui = ComposedKey.getFirstDescendant(KillerBlock, {"Skeleton", "SRefUi", "BillboardGui"})
    if BillboardGui then
        BillboardGui.Enabled = false
    end
    local SRefVfx = ComposedKey.getFirstDescendant(KillerBlock, {"Skeleton", "SRefVfx"})
    if SRefVfx then
        for _, desc in ipairs(SRefVfx:GetDescendants()) do
            if not desc:IsA("ParticleEmitter") then continue end
            desc.Enabled = true
        end
    end
    local SurfAttachment = KillerBlock.Model.SurfPart.SurfAttachment
    local SRef = KillerBlock.Skeleton.SRef
    SRef.Anchored = true
    SRef.AlignPosition:Destroy()
    SRef.AlignOrientation:Destroy()
    local delta = self.P1.Position - KillerBlock:GetPivot().Position
    local dist = math.abs(delta.Z)
    local dir = delta.Unit

    local speed
    if dist < (224 - 47) then
        speed = dist / 2
    elseif dist < (360 - 47) then
        speed = dist / 3
    elseif dist < (554 - 47) then
        speed = dist / 5
    elseif dist < (841 - 47) then
        speed = dist / 8
    elseif dist < (1175 - 47) then
        speed = dist / 12
    else
        speed = dist / 14
    end

    KillerBlock.Name = "PlayerWave"
    KillerBlock.Parent = workspace.Tmp

    for _, desc in ipairs(KillerBlockProto.Model:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        desc.Transparency = 1
    end

    self._maid:Add2(KillerBlock.Destroying:Connect(function()
        self._maid:Remove("Start")
        -- self.charParts.hrp.Anchored = false
    end))

    self.charParts.hrp.Anchored = true
    -- self.totalMass = Functional.reduce(
    --     self.char:GetDescendants(),
    --     function(acc, desc)
    --         if desc:IsA("BasePart") and (not desc.Massless) then
    --             acc += desc.Mass
    --         end
    --         return acc
    --     end,
    --     {
    --         acc0 = 0,
    --     }
    -- )
    -- self.antiGravity.Force = Vector3.new(0, self.totalMass * workspace.Gravity, 0)

    maid:Add2(self:setGuis())
    self:setCamera()

    self.FoamParticle = maid:Add2(ReplicatedStorage.Assets.Particles.SurfFoam:Clone())
    self.FoamParticle.Parent = self.LeftFootAttachment

    local StartSurfRE = ComposedKey.getEvent(self.char, "StartSurf")
    if not StartSurfRE then return end
    local StopSurfRE = ComposedKey.getEvent(self.char, "StopSurf")
    if not StopSurfRE then return end
    local SurfJumpRE = ComposedKey.getEvent(self.char, "SurfJump")
    if not SurfJumpRE then return end

    maid:Add2(WaitFor.Get({
        getter=function()
            local Collectable = workspace.Tmp.CollectablesSurf:FindFirstChild(("SurfBoard_%s"):format(self.player.UserId))
            if not Collectable then return end
            for i, desc in ipairs(Collectable:GetDescendants()) do
                if desc:IsA("BasePart") and desc:GetAttribute("transpDefault") ~= 1 then
                    desc.Transparency = 0
                elseif desc:IsA("Trail") then
                    desc.Enabled = true
                elseif desc:IsA("ParticleEmitter") then
                    desc.Enabled = true
                end
            end
            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=1/60
    }))

    StartSurfRE:FireServer(SurfAttachment)

    local Bach = Mod:find({"Bach", "Bach"})
    -- Bach:play("Wind_1", Bach.SoundTypes.SfxGui)
    Bach:play("WaterSplash_1", Bach.SoundTypes.SfxGui)


    local idx = 0
    local conn = maid:Add(BigBen.every(1, "Stepped", "frame", true):Connect(function(_, timeStep)
        idx += 1
        KillerBlock:PivotTo(KillerBlock:GetPivot() + speed * timeStep * dir)
        local cf0 = SurfAttachment.WorldCFrame
        self.char:PivotTo(cf0)
        -- SyncPositionRE:FireServer(cf0)
        if idx % 10 == 0 then
            for _, desc in ipairs(self.char:GetDescendants()) do
                if not desc:IsA("BasePart") then continue end
                local transp = self.charProps.props[desc].inst["Transparency"]
                if desc:HasTag("Transparent") or desc:GetAttribute("transpDefault") == 1 then
                    desc.Transparency = 1
                else
                    desc.Transparency = 0
                end
            end
        end

        delta = self.P1.Position - KillerBlock:GetPivot().Position
        local zDelta = delta.Z
        if zDelta <= 5 then
            Bach:play("WaterSplash_2", Bach.SoundTypes.SfxGui)
        end
        if zDelta <= 0 then
            KillerBlock:Destroy()
        end
        -- camera.CFrame = CFrame.lookAt(
        --     cf0.Position
        --     + 8 * cf0.UpVector, cf0.Position
        --     + 32 * cf0.RightVector, cf0.Position
        --     + 16 * cf0.LookVector, cf0.Position
        -- )
    end))

    conn.awaitDisconnectPromise()
    :andThen(function()

        Bach:play("WindWhoosh_1", Bach.SoundTypes.SfxGui)
        SurfJumpRE:FireServer()
        return self:jumpToBase()
    end)
    :finally(function()
        StopSurfRE:FireServer()
        -- Bach:stop("Wind_1", Bach.SoundTypes.SfxGui)
        Bach:play("FinishSurf", Bach.SoundTypes.SfxGui)
        self:floorImpact()
        self._maid:Remove("setCamera1")
        -- self.totalMass = nil
        -- self.antiGravity.Force = Vector3.new(0, 0, 0)
        -- self.antiGravity.Enabled = false
    end)
end

function CharSurfC:floorImpact()
    -- Make balls in the send
    --  Can make other sculputres later
end

function CharSurfC:jumpToBase(SyncPositionRE)
    local p0 = self.charParts.hrp.Position
    local p2 = self.PlayerSRef.Position

    local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Quint, Enum.EasingDirection.In, 0, false, 0)
    local goal = {FieldOfView = 45}
    local tween = TweenService:Create(camera, tweenInfo, goal)
    tween:Play()

    local xHTotal = (p2 - p0) * Vector3.new(1, 0, 1)
    local dirH = xHTotal.Unit
    local tX = xHTotal.Magnitude
    local yChange = (p2 - p0).Y
    local theta = 0.25 * math.pi
    local charPos0 = self.charParts.hrp:GetPivot().Position
    local rotation = CFrame.lookAlong(charPos0, dirH).Rotation

    -- local p1 = 0.25 * (p0 + p2) + 80 * Vector3.new(0, 1, 0)
    -- local p3 = 0.75 * (p0 + p2) + 80 * Vector3.new(0, 1, 0)
    -- local bezier = Bezier.new("cubic", {p0, p1, p3, p2})
    -- local totalTime = 2

    local g = workspace.Gravity
    local term1 = g * (tX ^ 2)
    local term2 = 2 * (math.cos(theta) ^ 2)
    local term3 = tX * math.tan(theta) - yChange
    local v0 = math.sqrt(term1 / (term2 * term3))
    local totalTime = tX / (v0 * math.cos(theta))
    local x0 = charPos0 * Vector3.new(1, 0 , 1)
    local y0 = charPos0 * Vector3.yAxis

    -- self.charParts.hrp.Anchored = true

    local t = 0
    local conn
    conn = BigBen.every(1, "Stepped", "frame", true):Connect(function(_, timeStep)
        t += timeStep
        -- local _t = t / totalTime
        local _t = t
        local v0x = v0 * math.cos(theta)
        local v0y = v0 * math.sin(theta) - g * _t

        local vDir = (v0x * dirH + v0y * Vector3.yAxis).Unit

        local rH = v0 * _t * math.cos(theta)
        local rV = v0  * _t * math.sin(theta) - 0.5 * g * (_t ^ 2)
        local x = rH * dirH + x0
        local y = rV * Vector3.yAxis + y0
        -- self.char:PivotTo(rotation + x + y)
        local cf = CFrame.lookAlong(x + y, vDir)
        self.char:PivotTo(cf)
        -- SyncPositionRE:FireServer(cf)
        -- self.char:PivotTo(rotation + bezier.curve(_t))
        if _t > totalTime then
            tween:Pause()
            tween:Destroy()

            conn:Disconnect()
            conn = nil
            self.charParts.hrp.Anchored = false
            task.defer(function()
                self.charParts.hrp:PivotTo(self.charParts.hrp:GetPivot())
            end)
            task.delay(1, function()
                self.player:SetAttribute("isSurfing", nil)
            end)
        end
    end)

    return conn.awaitDisconnectPromise()
end

function CharSurfC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            if not self.TycoonArea then return end
            self.KillerBlockSpawn = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="KillerBlockSpawn"})
            if not self.KillerBlockSpawn then return end
            self.P1 = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.KillerBlockSpawn, refName="P1"})
            if not self.P1 then return end

            local bindersData = {
                {"PlayerState", self.player},
                {"CharState", self.char},
                {"CharParts", self.char},
                {"CharProps", self.char},
                {"PlayerGuis", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            self.rootAttach = ComposedKey.getFirstDescendant(self.char, {"HumanoidRootPart", "RootAttachment"})
            if not self.rootAttach then return end

            self.charSurfAttach = ComposedKey.getFirstDescendant(self.char, {"HumanoidRootPart", "RootAttachment"})
            if not self.charSurfAttach then return end

            self.LeftFootAttachment = ComposedKey.getFirstDescendant(self.char, {"LeftFoot", "LeftFootAttachment"})
            if not self.LeftFootAttachment then return end

            self.baseId = self.player:GetAttribute("baseId")
            if not self.baseId then return end

            self.BasesF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="Bases"})
            if not self.BasesF then return end
            self.BasesF = self.BasesF:FindFirstChild("Bases")
            if not self.BasesF then return end

            self.Base = ComposedKey.getFirstDescendant(self.BasesF, {self.baseId, "Base"})
            if not self.Base then return end

            self.PlayerSRef = ComposedKey.getFirstDescendant(self.Base, {"Skeleton", "PlayerSRef"})
            if not self.PlayerSRef then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=1
    })
    return ok
end

function CharSurfC:Destroy()
    self._maid:Destroy()
end

return CharSurfC