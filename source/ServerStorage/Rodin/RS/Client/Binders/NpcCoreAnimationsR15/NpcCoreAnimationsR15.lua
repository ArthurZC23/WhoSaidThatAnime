local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Cronos = Mod:find({"Cronos", "Cronos"})
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaShared = Mod:find({"Gaia", "Shared"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local CoreAnimationsData = Data.Animations.CoreAnimationsR15
local CoreConfig = CoreAnimationsData.config
local TableUtils = Mod:find({"Table", "Utils"})
local Functional = Mod:find({"Functional"})
local InstanceUtils = Mod:find({"InstanceUtils", "Utils"})
local CharUtils = Mod:find({"CharUtils", "CharUtils"})
local Debounce = Mod:find({"Debounce", "Debounce"})
local BinderUtils = Mod:find({"Binder", "Utils"})

local AnimationsData = Data.Animations.Animations
local CoreAnimationsFolders = AnimationsData.CoreR15

local RootF = script:FindFirstAncestor("NpcCoreAnimationsR15")
local ComponentsF = RootF:WaitForChild("Components")
local Components = {}

local NpcCoreAnimationsR15 = {}
NpcCoreAnimationsR15.__index = NpcCoreAnimationsR15
NpcCoreAnimationsR15.className = "NpcCoreAnimationsR15"
NpcCoreAnimationsR15.TAG_NAME = NpcCoreAnimationsR15.className

function NpcCoreAnimationsR15.new(npc)
    local self = {
        npc = npc,
        _maid = Maid.new(),
        lastTick = os.clock(),
        isBinded = true,

        pose = "Standing",

        jumpAnimTime = 0,

        currentAnimName = "",
        currentAnimInstance = nil,
        currentAnimTrack = nil,
        currentAnimKeyframeHandler = nil,
        currentAnimSpeed = 1.0,
        runAnimTrack = nil,
        runAnimKeyframeHandler = nil,
        animTable = {},

        toolAnim = "None",
        toolAnimName = "",
        toolAnimInstance = nil,
        toolAnimTrack = nil,
        toolAnimTime = 0,
        currentToolAnimKeyframeHandler = nil,
        AnimationSpeedDampeningObject = 1,
        HumanoidHipHeight = 2,
        EMOTE_TRANSITION_TIME = 0.1
    }
    setmetatable(self, NpcCoreAnimationsR15)

    if not self:getFields() then return end
    self:preloadCoreAnimations()
    self:setParameters()
    self:clearCoreAnimations()
    self:createAnimationsFolder()
    self:setInitialPoseToAnims()
    self:createSignals()
    self:configureAllAnimationSet()
    self:setHumanoidEvents()

    -- initialize to idle
    self:playAnimation("idle", 0.1)
    self.pose = "Standing"

    if not self:initComponents() then return end

    task.spawn(function()
        while self.npc.Parent and self.isBinded do
            self:move(os.clock())
            task.wait()
            -- print("Current pose: ", self.pose)
        end
    end)

    return self
end

function NpcCoreAnimationsR15:setParameters()
    local userNoUpdateOnLoopSuccess, userNoUpdateOnLoopValue = pcall(function() return UserSettings():IsUserFeatureEnabled("UserNoUpdateOnLoop") end)
    self.userNoUpdateOnLoop = userNoUpdateOnLoopSuccess and userNoUpdateOnLoopValue
    
    local userAnimateScaleRunSuccess, userAnimateScaleRunValue = pcall(function() return UserSettings():IsUserFeatureEnabled("UserAnimateScaleRun") end)
    self.userAnimateScaleRun = userAnimateScaleRunSuccess and userAnimateScaleRunValue
end

function NpcCoreAnimationsR15:getRigScale()
	if self.userAnimateScaleRun then
		return self.char:GetScale()
	else
		return 1
	end
end

local coreTracks = {}

function NpcCoreAnimationsR15:preloadCoreAnimations()
    for pose, animationsData in pairs(CoreAnimationsData.defaultCoreAnimations) do
        for _, data in ipairs(animationsData) do
            local animation = Instance.new("Animation")
            animation.AnimationId = data.id
            table.insert(self.coreTracks, self.charAnimations:LoadAnimation(animation))
        end
    end
    local animations = {
        -- AnimationsData.Movement.Run,
    }
    for i, animation in ipairs(animations) do
        table.insert(coreTracks, self.animator:LoadAnimation(animation))
    end
end

function NpcCoreAnimationsR15:initComponents()
    for cName, cClass in pairs(Components) do
        local obj = cClass.new(self)
        if obj then
            self[cName] = self._maid:Add(obj)
        else
            return false
        end
    end
    return true
end

function NpcCoreAnimationsR15:getPoseData(pose)
    local animationsData = self.poseToAnims[pose]
    local poseStyle = self.poseStyle[pose]
    return {
        animationsData = animationsData,
        poseStyle = poseStyle,
    }
end

function NpcCoreAnimationsR15:getPoseAnimSignal(pose)
    return self[("%sUpdateSE"):format(pose)]
end

function NpcCoreAnimationsR15:setPoseAnimations(pose, poseStyle, animationsData, kwargs)
    local poseAnims = self.animationsFolder[pose]
    InstanceUtils.clearChildrenWhichAre(poseAnims, "Animation")

    for i, data in ipairs(animationsData) do
        assert(data.id or data.animation, "Require Animation instance or animationId.")
        local animation
        if data.animation then
            animation = data.animation
        else
            animation = GaiaShared.create("Animation",
                {
                    AnimationId = data.id,
                }
            )
        end
        animation.Name = data.name or ("Animation%s"):format(i)
        local weight = GaiaShared.create("NumberValue",
            {
                Name = "Weight",
                Value = data.weight or 1,
            }
        )
        weight.Parent = animation
        animation.Parent = poseAnims
    end

    self.poseToAnims[pose] = animationsData
    self.poseStyle[pose] = poseStyle

    self[("%sUpdateSE"):format(pose)]:Fire({
        animationsData = animationsData,
        poseStyle = poseStyle,
        kwargs = kwargs,
    })
end

function NpcCoreAnimationsR15:removePoseAnimation(pose, animationId, kwargs)
    local poseAnims = self.animationsFolder[pose]
    InstanceUtils.getChildrenConditional(poseAnims, function(child)
        return child.AnimationId == animationId
    end)
end

function NpcCoreAnimationsR15:setInitialPoseToAnims()
    self.poseToAnims = TableUtils.deepCopy(CoreAnimationsData.defaultCoreAnimations)
    self.poseStyle = {}
    for pose in pairs(self.poseToAnims) do
        self.poseStyle[pose] = "Default"
    end
end

function NpcCoreAnimationsR15:createSignals()
    local eventsNames = Functional.map(TableUtils.getKeys(self.poseToAnims), function(pose)
        return ("%sUpdate"):format(pose)
    end)

    return self._maid:Add(GaiaShared.createBinderSignals(self, self.char, {
        events = eventsNames,
    }))
end

function NpcCoreAnimationsR15:clearCoreAnimations()
	for _, track in ipairs(coreTracks) do
		track:Stop(0)
		track:Destroy()
	end
end

function NpcCoreAnimationsR15:createAnimationsFolder()
    local previous = self.npc:FindFirstChild("CoreAnimations")
    if previous then previous:Destroy() end
    local coreAnimations = self.npc:GetAttribute("CoreAnimations") or "Default"
    self.animationsFolder = CoreAnimationsFolders[coreAnimations]:Clone()
    self.animationsFolder.Name = "CoreAnimations"
    self.animationsFolder.Parent = self.npc
end

function NpcCoreAnimationsR15:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            -- Need to wait for animator to avoid animations not replicating.
            local bindersData = {
                {"CharParts", self.npc},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end
            if not self.charParts then return end
            self.humanoid = self.charParts.humanoid
            self.animator = self.charParts.animator

            self.charEvents = self.npc
            if not self.charEvents then return end

            return true
        end,
        keepTrying=function()
            return self.npc.Parent
        end,
    })
    return ok
end

function NpcCoreAnimationsR15:configureAnimationSet(poseName, animationsData)
    -- This deals with animLoading inside the localScript
    -- This info is not static
    -- print("configureAnimationSet")
    local function _resetAnimTable()
        if (self.animTable[poseName] ~= nil) then
            for _, connection in pairs(self.animTable[poseName].connections) do
                connection:Disconnect()
            end
        end
        self.animTable[poseName] = {}
        self.animTable[poseName].count = 0
        self.animTable[poseName].totalWeight = 0
        self.animTable[poseName].connections = {}
    end
    local function _setConfig(config)
        --		print("Loading anims " .. poseName)
        table.insert(self.animTable[poseName].connections, config.ChildAdded:Connect(function(child) self:configureAnimationSet(poseName, animationsData) end))
        table.insert(self.animTable[poseName].connections, config.ChildRemoved:Connect(function(child) self:configureAnimationSet(poseName, animationsData) end))
        local idx = 1
        for _, childPart in pairs(config:GetChildren()) do
            if (childPart:IsA("Animation")) then
                local animation = childPart
                table.insert(self.animTable[poseName].connections, animation.Changed:Connect(function(property) self:configureAnimationSet(poseName, animationsData) end))
                self.animTable[poseName][idx] = {}
                self.animTable[poseName][idx].anim = animation
                local weightObject = animation:FindFirstChild("Weight")
                if (weightObject == nil) then
                    self.animTable[poseName][idx].weight = 1
                else
                    self.animTable[poseName][idx].weight = weightObject.Value
                end
                self.animTable[poseName].count = self.animTable[poseName].count + 1
                self.animTable[poseName].totalWeight = self.animTable[poseName].totalWeight + self.animTable[poseName][idx].weight
    --			print(poseName .. " [" .. idx .. "] " .. self.animTable[poseName][idx].anim.AnimationId .. " (" .. self.animTable[poseName][idx].weight .. ")")
                idx = idx + 1
            end
        end
    end
    local function _setProto()
        for idx, anim in pairs(animationsData) do
            self.animTable[poseName][idx] = {}
            self.animTable[poseName][idx].anim = Instance.new("Animation")
            self.animTable[poseName][idx].anim.Name = poseName
            self.animTable[poseName][idx].anim.AnimationId = anim.id
            self.animTable[poseName][idx].weight = anim.weight
            self.animTable[poseName].count = self.animTable[poseName].count + 1
            self.animTable[poseName].totalWeight = self.animTable[poseName].totalWeight + anim.weight
--			print(poseName .. " [" .. idx .. "] " .. anim.id .. " (" .. anim.weight .. ")")
        end
    end
    _resetAnimTable()

    -- check for config values
    local config = self.animationsFolder:FindFirstChild(poseName)
    if config then _setConfig(config) end

    -- fallback to defaults
    if (self.animTable[poseName].count <= 0) then _setProto() end

    -- TableUtils.print(self.animTable)
end

function NpcCoreAnimationsR15:configureAllAnimationSet()
local function update(child)
    local animationsData = self.poseToAnims[child.Name]
    if not animationsData then return end
    self:configureAnimationSet(child.Name, animationsData)
end

self.animationsFolder.ChildRemoved:Connect(update)
self.animationsFolder.ChildAdded:Connect(update)

for poseName, animationsData in pairs(self.poseToAnims) do
    self:configureAnimationSet(poseName, animationsData)
end
end

local smallButNotZero = 0.0001
function NpcCoreAnimationsR15:setRunSpeed(speed)
	local normalizedWalkSpeed = 0.5 -- established empirically using current `913402848` walk animation
	local normalizedRunSpeed  = 1
	local runSpeed = self:rootMotionCompensation(speed)

	local walkAnimationWeight = smallButNotZero
	local runAnimationWeight = smallButNotZero
	local walkAnimationTimewarp = runSpeed/normalizedWalkSpeed
	local runAnimationTimerwarp = runSpeed/normalizedRunSpeed

	if runSpeed <= normalizedWalkSpeed then
		walkAnimationWeight = 1
	elseif runSpeed < normalizedRunSpeed then
		local fadeInRun = (runSpeed - normalizedWalkSpeed)/(normalizedRunSpeed - normalizedWalkSpeed)
		walkAnimationWeight = 1 - fadeInRun
		runAnimationWeight  = fadeInRun
		walkAnimationTimewarp = 1
		runAnimationTimerwarp = 1
	else
		runAnimationWeight = 1
	end
	self.currentAnimTrack:AdjustWeight(walkAnimationWeight)
	self.runAnimTrack:AdjustWeight(runAnimationWeight)
	self.currentAnimTrack:AdjustSpeed(walkAnimationTimewarp)
	self.runAnimTrack:AdjustSpeed(runAnimationTimerwarp)
end

function NpcCoreAnimationsR15:setAnimationSpeed(speed)
	if self.currentAnim == "walk" then
			self:setRunSpeed(speed)
	else
		if speed ~= self.currentAnimSpeed then
			self.currentAnimSpeed = speed
			self.currentAnimTrack:AdjustSpeed(self.currentAnimSpeed)
		end
	end
end

function NpcCoreAnimationsR15:stopAllAnimations()
	local oldAnim = self.currentAnimName

	self.currentAnimName = ""
	self.currentAnimInstance = nil
	if (self.currentAnimKeyframeHandler ~= nil) then
		self.currentAnimKeyframeHandler:Disconnect()
	end

	if (self.currentAnimTrack ~= nil) then
		self.currentAnimTrack:Stop()
		self.currentAnimTrack:Destroy()
		self.currentAnimTrack = nil
	end
	return oldAnim
end

function NpcCoreAnimationsR15:getHeightScale()
    local humanoid = self.charParts.humanoid
	if humanoid then
		if not humanoid.AutomaticScalingEnabled then
			-- When auto scaling is not enabled, the rig scale stands in for
			-- a computed scale.
			return self:getRigScale()
		end
		
		local scale = self.charParts.humanoid.HipHeight / self.HumanoidHipHeight
        scale = 1 + (humanoid.HipHeight - self.HumanoidHipHeight) * self.AnimationSpeedDampeningObject / self.HumanoidHipHeight
		return scale
	end	
	return self:getRigScale()
end

function NpcCoreAnimationsR15:rootMotionCompensation(speed)
	local speedScaled = speed * 1.25
	local heightScale = self:getRigScale()
	local runSpeed = speedScaled / heightScale
	return runSpeed
end

function NpcCoreAnimationsR15:keyFrameReachedFunc(frameName)
	if (frameName == "End") then
		if self.currentAnim == "walk" then
			if self.userNoUpdateOnLoop == true then
				if self.runAnimTrack.Looped ~= true then
					self.runAnimTrack.TimePosition = 0.0
				end
				if self.currentAnimTrack.Looped ~= true then
					self.currentAnimTrack.TimePosition = 0.0
				end
			else
				self.runAnimTrack.TimePosition = 0.0
				self.currentAnimTrack.TimePosition = 0.0
			end
		else
			local repeatAnim = self.currentAnim or "idle"
			local animSpeed = self.currentAnimSpeed
			self:playAnimation(repeatAnim, 0.15)
			self:setAnimationSpeed(animSpeed)
		end
	end
end

function NpcCoreAnimationsR15:_sampleAnimation(animName)
    -- TableUtils.print(self.animTable)
    -- print(animName)
    local roll = math.random(1, self.animTable[animName].totalWeight)
    local idx = 1
    while (roll > self.animTable[animName][idx].weight) do
        roll = roll - self.animTable[animName][idx].weight
        idx = idx + 1
    end
    -- print(animName .. " " .. idx .. " [" .. origRoll .. "]")
    local anim = self.animTable[animName][idx].anim
    return anim
end

-- Preload animations
function NpcCoreAnimationsR15:playAnimation(animName, transitionTime)
    local newAnimation = self:_sampleAnimation(animName)

    local function _switchAnim(anim)
		if (self.currentAnimTrack ~= nil) then
			self.currentAnimTrack:Stop(transitionTime)
			self.currentAnimTrack:Destroy()
		end

        if (self.runAnimTrack ~= nil) then
			self.runAnimTrack:Stop(transitionTime)
			self.runAnimTrack:Destroy()
			if self.userNoUpdateOnLoop == true then
				self.runAnimTrack = nil
			end
		end

		self.currentAnimSpeed = 1.0
		-- load it to the humanoid; get AnimationTrack
		self.currentAnimTrack = self.animator:LoadAnimation(anim)
		self.currentAnimTrack.Priority = Enum.AnimationPriority.Core

		-- play the animation
		self.currentAnimTrack:Play(transitionTime)
		self.currentAnimName = animName
		self.currentAnimInstance = anim

		-- set up keyframe name triggers
		if (self.currentAnimKeyframeHandler ~= nil) then
			self.currentAnimKeyframeHandler:Disconnect()
		end
		self.currentAnimKeyframeHandler = self.currentAnimTrack.KeyframeReached:Connect(
            function (frameName)
                self:keyFrameReachedFunc(frameName)
            end
        )

        if animName == "walk" then
			local runAnimName = "run"
            local newRunAnimation = self:_sampleAnimation(runAnimName)

			self.runAnimTrack = self.charParts.humanoid:LoadAnimation(newRunAnimation)
			self.runAnimTrack.Priority = Enum.AnimationPriority.Core
			self.runAnimTrack:Play(transitionTime)
			
			if (self.runAnimKeyframeHandler ~= nil) then
				self.runAnimKeyframeHandler:Disconnect()
			end
			self.runAnimKeyframeHandler = self.runAnimTrack.KeyframeReached:Connect(
                function (frameName)
                    self:keyFrameReachedFunc(frameName)
                end
            )
		end

    end

	if (newAnimation ~= self.currentAnimInstance) then
        _switchAnim(newAnimation)
	end
end

function NpcCoreAnimationsR15:toolKeyFrameReachedFunc(frameName)
	if (frameName == "End") then
--		print("Keyframe : ".. frameName)	
		self:playToolAnimation(self.toolAnimName, 0.0, self.humanoid)
	end
end

function NpcCoreAnimationsR15:playToolAnimation(animName, transitionTime, priority)
    local newAnimation = self:_sampleAnimation(animName)

    local function _switchAnim(anim)
        if (self.toolAnimTrack ~= nil) then
            self.toolAnimTrack:Stop()
            self.toolAnimTrack:Destroy()
            transitionTime = 0
        end

        -- load it to the humanoid; get AnimationTrack
        self.toolAnimTrack = self.animator:LoadAnimation(anim)
        if priority then
            self.toolAnimTrack.Priority = priority
        end

        -- play the animation
        self.toolAnimTrack:Play(transitionTime)
        self.toolAnimName = animName
        self.toolAnimInstance = anim

        self.currentToolAnimKeyframeHandler = self.toolAnimTrack.KeyframeReached:Connect(function()
            self.toolKeyFrameReachedFunc() 
        end)
    end

    if (self.toolAnimInstance ~= newAnimation) then
        _switchAnim(newAnimation)
    end
end

function NpcCoreAnimationsR15:stopToolAnimations()
	local oldAnim = self.toolAnimName

	if (self.currentToolAnimKeyframeHandler ~= nil) then
		self.currentToolAnimKeyframeHandler:Disconnect()
	end

	self.toolAnimName = ""
	self.toolAnimInstance = nil
	if (self.toolAnimTrack ~= nil) then
		self.toolAnimTrack:Stop()
		self.toolAnimTrack:Destroy()
		self.toolAnimTrack = nil
	end

	return oldAnim
end

function NpcCoreAnimationsR15:onRunning(speed)
	local heightScale = if self.userAnimateScaleRun then self:getHeightScale() else 1
	local humanoid = self.charParts.humanoid
	local movedDuringEmote = humanoid.MoveDirection == Vector3.new(0, 0, 0)
	local speedThreshold = movedDuringEmote and (humanoid.WalkSpeed / heightScale) or 0.75
	if speed > speedThreshold * heightScale then
		local scale = 16.0
		self:playAnimation("walk", 0.2)
		self:setAnimationSpeed(speed / scale)
		self.pose = "Running"
	else
		-- if emoteNames[currentAnim] == nil and not currentlyPlayingEmote then
			self:playAnimation("idle", 0.2)
			self.pose = "Standing"
		-- end
	end
end

function NpcCoreAnimationsR15:onDied()
	self.pose = "Dead"
end

function NpcCoreAnimationsR15:onJumping()
	self:playAnimation("jump", 0.1)
	self.jumpAnimTime = CoreConfig.jumpAnimDuration
	self.pose = "Jumping"
end

function NpcCoreAnimationsR15:onClimbing(speed)
	if self.userAnimateScaleRun then
		speed /= self:getHeightScale()
	end
	local scale = 5.0
	self:playAnimation("climb", 0.1)
	self:setAnimationSpeed(speed / scale)
	self.pose = "Climbing"
end

function NpcCoreAnimationsR15:onGettingUp()
	self.pose = "GettingUp"
end

function NpcCoreAnimationsR15:onFreeFall()
	if (self.jumpAnimTime <= 0) then
		self:playAnimation("fall", CoreConfig.fallTransitionTime)
	end
	self.pose = "FreeFall"
end

function NpcCoreAnimationsR15:onFallingDown()
	self.pose = "FallingDown"
end

function NpcCoreAnimationsR15:onSeated()
	self.pose = "Seated"
end

function NpcCoreAnimationsR15:onPlatformStanding()
	self.pose = "PlatformStanding"
end

function NpcCoreAnimationsR15:onSwimming(speed)
	if self.userAnimateScaleRun then
		speed /= self:getHeightScale()
	end
	if speed > 1.00 then
		local scale = 10.0
		self:playAnimation("swim", 0.4)
		self:setAnimationSpeed(speed / scale)
		self.pose = "Swimming"
	else
		self:playAnimation("swimidle", 0.4)
		self.pose = "Standing"
	end
end

function NpcCoreAnimationsR15:getTool()
    return self.npc:FindFirstChildOfClass("Tool")
end

function NpcCoreAnimationsR15:getToolAnim(tool)
    local animStringValue = tool:FindFirstChild("toolanim")
    if not animStringValue then return end
    if animStringValue:IsA("StringValue") then return animStringValue end
end

function NpcCoreAnimationsR15:animateTool()
	if (self.toolAnim == "None") then
		self:playToolAnimation("toolnone", CoreConfig.toolTransitionTime, Enum.AnimationPriority.Idle)
		return
	end

	if (self.toolAnim == "Slash") then
		self:playToolAnimation("toolslash", 0, Enum.AnimationPriority.Action)
		return
	end

	if (self.toolAnim == "Lunge") then
		self:playToolAnimation("toollunge", 0, Enum.AnimationPriority.Action)
		return
	end
end

function NpcCoreAnimationsR15:move(timestamp)
  	local deltaTime = os.clock() - self.lastTick
  	self.lastTick = timestamp

    -- Count down on jumoAnimTime
  	if (self.jumpAnimTime > 0) then
  		self.jumpAnimTime = self.jumpAnimTime - deltaTime
  	end

	if (self.pose == "FreeFall" and self.jumpAnimTime <= 0) then
		self:playAnimation("fall", CoreConfig.fallTransitionTime)
	elseif (self.pose == "Seated") then
		self:playAnimation("sit", 0.5)
		return
	elseif (self.pose == "Running") then
		self:playAnimation("walk", 0.2)

    -- # Why there is Seated here?
	elseif (self.pose == "Dead" or self.pose == "GettingUp" or self.pose == "FallingDown" or self.pose == "Seated" or self.pose == "PlatformStanding") then
		self:stopAllAnimations()
	end

	-- Tool Animation handling
	-- local tool = self:getTool()
	-- if tool and tool:FindFirstChild("Handle") then

    --     -- -- This is the DRAW animation!
    --     --local animStringValueObject = self:getToolAnim(tool)
	-- 	-- if animStringValueObject then
	-- 	-- 	self.toolAnim = animStringValueObject.Value
	-- 	-- 	-- message recieved, delete StringValue
	-- 	-- 	animStringValueObject.Parent = nil
	-- 	-- 	self.toolAnimTime = self.lastTick + .3
	-- 	-- end

	-- 	if self.lastTick > self.toolAnimTime  then
	-- 		self.toolAnimTime = 0
	-- 		self.toolAnim = "None"
	-- 	end

	-- 	self:animateTool()
	-- else
	-- 	self:stopToolAnimations()
	-- 	self.toolAnim = "None"
	-- 	self.toolAnimInstance = nil
	-- 	self.toolAnimTime = 0
	-- end
end

function NpcCoreAnimationsR15:setHumanoidEvents()
    self._maid:Add(self.humanoid.Died:Connect(function() self:onDied() end))
    self._maid:Add(self.humanoid.Running:Connect(function(speed) self:onRunning(speed) end))
    self._maid:Add(self.humanoid.Jumping:Connect(function() self:onJumping() end))
    self._maid:Add(self.humanoid.Climbing:Connect(function(speed) self:onClimbing(speed) end))
    self._maid:Add(self.humanoid.GettingUp:Connect(function() self:onGettingUp() end))
    self._maid:Add(self.humanoid.FreeFalling:Connect(function() self:onFreeFall() end))
    self._maid:Add(self.humanoid.FallingDown:Connect(function() self:onFallingDown() end))
    self._maid:Add(self.humanoid.Seated:Connect(function() self:onSeated() end))
    self._maid:Add(self.humanoid.PlatformStanding:Connect(function() self:onPlatformStanding() end))
    self._maid:Add(self.humanoid.Swimming:Connect(function(speed) self:onSwimming(speed) end))
end

function NpcCoreAnimationsR15:Destroy()
    self._maid:Destroy()
    self.isBinded = false
    self:clearCoreAnimations()
end

return NpcCoreAnimationsR15