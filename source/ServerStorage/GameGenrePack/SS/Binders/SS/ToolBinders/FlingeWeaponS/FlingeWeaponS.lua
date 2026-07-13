local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local TableUtils = Mod:find({"Table", "Utils"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local S = Data.Strings.Strings

local Promise = Mod:find({"Promise", "Promise"})

local function setAttributes()
    script:SetAttribute("cd", 0.5)
    script:SetAttribute("AttackSpeed", 1)
    script:SetAttribute("fx", 0.45e3)
    script:SetAttribute("fy", 0.45e3)
end
setAttributes()

local FlingeWeaponS = {}
FlingeWeaponS.__index = FlingeWeaponS
FlingeWeaponS.className = "FlingeWeapon"
FlingeWeaponS.TAG_NAME = FlingeWeaponS.className

function FlingeWeaponS.new(Tool)
    if not (Tool:IsDescendantOf(workspace) or Tool:FindFirstAncestor("Backpack")) then return end
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
    }
    setmetatable(self, FlingeWeaponS)

    if not self:getFields() then return end
    self:preloadAnimations()
    self:loadSounds()
    self:createRemotes()
    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

function FlingeWeaponS:preloadAnimations()
    self.tracks = {}
    local function update()
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateAnims")

        local Swing = Data.Animations.Animations.R15.Tools.Swing
        local animData = {
            {
                name = "Swing",
                anim = Swing,
                markerCbs = {},
            },
        }
        for i, aData in ipairs(animData) do
            local track = uMaid:Add2(self.charParts.animator:LoadAnimation(aData.anim))
            self.tracks[aData.name] = track
            uMaid:Add2(function()
                self.tracks[aData.name]:Stop()
                self.tracks[aData.name] = nil
            end)
            for _, markerData in ipairs(aData.markerCbs) do
                uMaid:Add(track:GetMarkerReachedSignal(markerData.event):Connect(function()
                    self[markerData.cb](self, markerData.kwargs)
                end))
            end
        end
    end
    update()
end

function FlingeWeaponS:loadSounds()
    self.sounds = {}
    for _, soundData in ipairs({
        {name = "Swing", sound = ReplicatedStorage.Assets.Sounds.Tools.Swing},
        {name = "Hit", sound = ReplicatedStorage.Assets.Sounds.Tools.Hit},
        -- {name = "Equip", sound = ReplicatedStorage.Assets.Sounds.Tools.Equip},
    }) do
        local sound = self._maid:Add2(soundData.sound:Clone())
        sound.Parent = self.handle
        self.sounds[soundData.name] = sound
    end
end

function FlingeWeaponS:setItemCFrame()
    local maid = Maid.new()
    self.handle.Anchored = false

    self.itemPart0 = ComposedKey.getFirstDescendant(self.char, {"RightHand"})
    self.attach0 = self.charAttachments.attachs["RightGripAttachment"]

    local GhostPart = maid:Add(GaiaShared.clone(ReplicatedStorage.Assets.Parts.GhostPart, {
        Anchored = false,
        Name = "ToolP",
        Parent = self.char,
    }))
    GhostPart:PivotTo(self.attach0.WorldCFrame)
    local attach1 = GaiaShared.create("Attachment", {
        Name = "A1",
        Parent = GhostPart,
    })

    GaiaShared.create("RigidConstraint", {
        Parent = GhostPart,
        Attachment0 = attach1,
        Attachment1 = self.attach0,
    })

    local motor = maid:Add(GaiaShared.create("Motor6D", {
        Part0 = GhostPart,
        Part1 = self.handle,
        C0 = CFrame.new(0, 0, 0),
        C1 = CFrame.new(0, 0, 0),
        Name = "ToolRoot",
        Parent = self.handle,
    }))
    maid:Add(function()
        motor:Destroy()
        self.Tool:PivotTo(self.Tool:GetPivot() + 1e3 * Vector3.yAxis)
    end)

    return maid
end

function FlingeWeaponS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.tool.tool, {
        events = {},
        functions = {},
    }))
end

local RunService = game:GetService("RunService")
local Collisions = Mod:find({"Collisions"})
local CollisionsGroups = Data.Collisions.CollisionGroupsData
local EzRefUtils = Mod:find({"EzRef", "Utils"})

function FlingeWeaponS:createHitbox(kwargs)
    local maid = Maid.new()

    kwargs = kwargs or {}
    local props = kwargs.props or {}
    local cbs = kwargs.cbs or {}
    local clientOrServer
    if RunService:IsClient() then
        clientOrServer = "C"
    else
        clientOrServer = "S"
    end
    if props.Name then
        props.Name = (("%s%s"):format(props.Name, clientOrServer))
    end
    local proto = {
        Anchored = false,
        CanCollide = false,
        CanQuery = true,
        CanTouch = true,
        Color = Color3.fromRGB(255, 0, 255),
        Massless = true,
        Name = ("Hitbox_%s_%s"):format(self.char.Name, clientOrServer),
        Size = Vector3.new(4, 5, 3) * Vector3.new(2.5, 1, 2),
        Transparency = 1,
        CFrame = self.charParts.hrp.CFrame,
        Parent = self.char,
    }
    if props.CFrame then
        props.Position = props.CFrame.Position
    end
    TableUtils.complementRestrained(props, proto)
    self.hitboxPart = GaiaShared.create("Part", props)
    Collisions.setCollisionGroupRecursive(self.hitboxPart, CollisionsGroups.names.HitDetector)

    -- local A0 = self.charAttachments.attachs["RootAttachment"]
    -- local A1 = GaiaShared.create("Attachment", {
    --     Name = "A1",
    --     Parent = self.hitboxPart,
    -- })

    -- GaiaShared.create("RigidConstraint", {
    --     Parent = self.hitboxPart,
    --     Attachment0 = A1,
    --     Attachment1 = A0,
    -- })
    self.hitboxPart.CFrame = self.charParts.hrp.CFrame:ToWorldSpace(CFrame.new(0, -0.5, -0.5 * (self.hitboxPart.Size + self.charParts.hrp.Size).Z))
    GaiaShared.create("WeldConstraint", {
        Parent = self.hitboxPart,
        Part0 = self.hitboxPart,
        Part1 = self.charParts.hrp,
    })

    if Data.Engine.Engine.combat then
        if Data.Engine.Engine.combat.showHitDetector then
            self.hitboxPart.Transparency = 0.5
        end
    end

    -- local hitboxId = kwargs.hitboxId
    -- sifu.hitboxes[hitboxId] = self.hitboxPart

    for _, cb in ipairs(cbs) do
        cb(self.hitboxPart)
    end

    local charId = self.char:GetAttribute("uid")
    local hitboxEzId = kwargs.hitboxId or ("%s_%s"):format(self.hitboxPart.Name, charId)
    local removeEz = EzRefUtils.addEzRef(self.hitboxPart, hitboxEzId)
    maid:Add2(function()
        removeEz()
        self.hitboxPart:Destroy()
    end)

    return maid
end

warn("Here")
function FlingeWeaponS:equip()
    local maid = self._maid:Add2(Maid.new(), "Equip")
    -- self.sounds.Equip:Play()
    maid:Add(self:createHitbox())
end

function FlingeWeaponS:unequip()
    self._maid:Remove("Equip")
end

function FlingeWeaponS:attack()
    self.sounds.Swing:Play()
    self.tracks.Swing:Play(0, 1, script:GetAttribute("AttackSpeed"))
end

function FlingeWeaponS:blowFX()
	if self.hitSFXPlayied then return end
    self.hitSFXPlayied = true

    local Pitch = ComposedKey.getFirstDescendant(self.sounds.Hit, {"PitchSFX"})
    if Pitch then Pitch.Octave = 0.95 + 0.1 * Random.new():NextNumber() end
    self.sounds.Hit:Play()
end

local HitboxSpatialQuery = Mod:find({"HitDetection", "SpatialQuery", "SpatialQuery"})
local HitboxProcessors = Mod:find({"HitDetection", "SpatialQuery", "HitboxProcessors"})
function FlingeWeaponS:handleHitbox(kwargs)
    local maid = Maid.new()
    kwargs = kwargs or {}

    local hitbox = maid:Add2(HitboxSpatialQuery.new(self.hitboxPart, {
        spatialQueryMethod = "GetPartsInPart",
        overlapParamsProps = {
            FilterDescendantsInstances = {workspace.PlayersCharacters:GetChildren()},
            FilterType = kwargs.FilterType or Enum.RaycastFilterType.Include,
            -- CollisionGroup = CollisionsGroups.names.HitDetector,
        },
        debug = kwargs.debug or {},
        owner = self.char,
    }))

    local processor = HitboxProcessors.HrpHit.new(hitbox)
    if kwargs.addProcessorCriteria then
        processor[kwargs.addProcessorCriteria.name](processor, kwargs.addProcessorCriteria)
    end
    processor:Touched("FirstTouch", function(hrps)
        for hit in pairs(hrps) do
            local char = hit.Parent
            if char == self.char then return end

            local player = Players:GetPlayerFromCharacter(char)
            if not player then return end
    
            -- print("[handleTouch] 4", chars[char])
            -- if chars[char] then return end

            local charParts = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharParts", inst = char})
            if not charParts then return end

            local charState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharState", inst = char})
            if not charState then return end

            local basicToolId = self.Tool:GetAttribute("BasicToolsId")
            local toolData = Data.Tools.BasicTools.BasicTools.idData[basicToolId]
            local slapPower = toolData.slapPower

            self:blowFX(hit)
            local dirH = ((charParts.hrp.Position - self.charParts.hrp.Position) * Vector3.new(1, 0, 1)).Unit
            local force =
                toolData.slapPowerX * script:GetAttribute("fx") * dirH
                + toolData.slapPowerY * script:GetAttribute("fy") * Vector3.yAxis
            local duration = 2
            do
                local action = {
                    name = "ragdollFlinge",
                    force = force,
                    dur = duration,
                    iframes = 3,
                }
                charState:set(S.Session, "Baki", action)
            end
            Promise.delay(duration):finally(function()
                do
                    local action = {
                        name = "enableTool",
                        value = true,
                    }
                    charState:set(S.Session, "Tools", action)
                end
            end)
            do
                local action = {
                    name = "enableTool",
                    value = false,
                }
                charState:set(S.Session, "Tools", action)
            end
        end
    end)
    hitbox:addQueryProcessor(processor)
    hitbox:queryEachTick("Heartbeat", "frame", 1)

    return maid
end

function FlingeWeaponS:activated()
    if self.active then return end
    self.active = true
    -- warn("Here")
    local maid = self._maid:Add2(Maid.new(), "Active")
    maid:Add2(function()
        self.active = nil
    end)
    maid:Add2(Promise.delay(3):andThen(function()
        self.active = nil
        self._maid:Remove("Active")
    end))

    Promise.try(function()
        self.hitSFXPlayied = false
        self:attack()
        maid:Add2(self:handleHitbox())
        task.wait(script:GetAttribute("cd"))
    end)
    :catch(function(err)
        warn(tostring(err))
    end)
    :finally(function()
        self._maid:Remove("Active")
    end)
end

function FlingeWeaponS:deactivated()

end

function FlingeWeaponS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            do
                local bindersData = {
                    {"Tool", self.Tool},
                }
                if not BinderUtils.addBindersToTable(self, bindersData) then return end
            end
            self.char = self.tool.char
            self.handle = self.tool.handle

            do
                local bindersData = {
                    {"CharParts", self.char},
                    {"CharProps", self.char},
                    {"CharAttachments", self.char},
                }
                if not BinderUtils.addBindersToTable(self, bindersData) then return end
            end

            return true
        end,
        keepTrying=function()
            return self.Tool.Parent
        end,
        cooldown=1
    })
end

function FlingeWeaponS:Destroy()
    self._maid:Destroy()
end

return FlingeWeaponS