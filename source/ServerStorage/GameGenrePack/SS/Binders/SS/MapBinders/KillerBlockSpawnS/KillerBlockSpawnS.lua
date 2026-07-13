local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
local Promise = Mod:find({"Promise", "Promise"})
local TableUtils = Mod:find({"Table", "Utils"})
local Data = Mod:find({"Data", "Data"})
local Sampler = Mod:find({"Math", "Sampler"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local S = Data.Strings.Strings
local Bach = Mod:find({"Bach", "Bach"})
local TimeUnits = Data.Date.TimeUnits
local IdUtils = Mod:find({"Id", "Utils"})
local monsterIdGen = IdUtils.createNumIdGenerator()

local function setAttributes()
    script:SetAttribute("PushForceMag", 1.5e3)
end
setAttributes()

local KillerBlockSpawnS = {}
KillerBlockSpawnS.__index = KillerBlockSpawnS
KillerBlockSpawnS.className = "KillerBlockSpawn"
KillerBlockSpawnS.TAG_NAME = KillerBlockSpawnS.className

function KillerBlockSpawnS.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
        samplers = {
            rarity = Sampler.new(),
        },
        autoSpawn =  true,
    }
    setmetatable(self, KillerBlockSpawnS)

    if not self:getFields() then return end
    self:runKillerBlockSpawn()

    return self
end

function KillerBlockSpawnS:spawnKillerBlock(assetId, kwargs)
    kwargs = kwargs or {}
    local maid = Maid.new()

    local assetData = Data.Map.Waves.nameData[assetId]
    local KillerBlock = maid:Add2(assetData.Model:Clone())
    for _, desc in ipairs(KillerBlock.Model:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        desc.Color = assetData.waveColor
    end
    local _gui = KillerBlock.Skeleton.SRefUi.BillboardGui
    _gui.TextLabel.Text = assetData.viewName
    _gui.Emoji.Text = assetData.emoji
    _gui.TextLabel.UIGradient.Color = assetData.uiGradient
    KillerBlock:SetAttribute("uid", monsterIdGen())

    maid:Add(BigBen.every(1, "Heartbeat", "time_", true):Connect(function()
        for _, desc in ipairs(KillerBlock:GetDescendants()) do
            if not desc:IsA("BasePart") then continue end
            desc:SetNetworkOwner(nil)
        end
    end))
    local Toucher = KillerBlock.Skeleton.Toucher
    local SRef = KillerBlock.Skeleton.SRef
    self:move(SRef, Toucher, assetData)
    KillerBlock:AddTag("Wave")
    KillerBlock:PivotTo(self.P0:GetPivot())
    KillerBlock.Parent = workspace.Tmp

    KillerBlock.Skeleton.SRefSound.WaterSfx:Play()

    Promise.fromEvent(Toucher.Touched, function(hit)
        return hit == self.P1
    end)
    :timeout(60)
    :finally(function()
        maid:Destroy()
    end)
end

local Cronos = Mod:find({"Cronos", "Cronos"})
function KillerBlockSpawnS:runKillerBlockSpawn()
    local random = Random.new()
    if Data.Engine.Engine.gameConfig.blockAutoKillerBlockSpawn then return end

    local intervals = {
        -- ["slow"] = {20, 30},
        -- ["normal"] = {5, 20},
        -- ["fast"] = {5, 10},

        ["slow"] = {10, 20},
        ["normal"] = {6, 10},
        ["fast"] = {3, 5},
    }

    local interval = intervals["normal"]
    local lastFastInterval = -math.huge
    local randomInterval = Random.new()
    local intervalDuration = 0

    self._maid:Add(BigBen.every(
        function()
            return Data.Engine.Engine.gameConfig.killerBlockSpawnInterval or random:NextInteger(interval[1], interval[2])
        end,
        "Heartbeat", "time_", true):Connect(function(_, timeStep)
            if not self.autoSpawn then return end
            -- print("Interval", interval[1], interval[2])
            intervalDuration += timeStep
            local assetId = self:sampleAssetId()
            self:spawnKillerBlock(assetId)
            local t0 = Cronos:getTime()
            if t0 - lastFastInterval > 5 * 60 and interval == intervals["normal"] then
                if randomInterval:NextNumber() < 0.1 then
                    intervalDuration = 0
                    interval = intervals["fast"]
                end
            end
            if interval == intervals["fast"] then
                if intervalDuration >= 0.5 * 60 then
                    intervalDuration = 0
                    interval = intervals["slow"]
                end
            end
            if interval == intervals["slow"] then
                if intervalDuration >= 0.5 * 60 then
                    intervalDuration = 0
                    interval = intervals["normal"]
                end
            end

        end)
    )
end

function KillerBlockSpawnS:sampleAssetId(kwargs)
    kwargs = kwargs or {rarityOdds = "rarityOdds"}
    if Data.Engine.Engine.gameConfig.monsterSpawnId then return Data.Engine.Engine.gameConfig.monsterSpawnId end
    local rarityArray, oddsArray = TableUtils.breakKeyValInSyncedArrays(Data.Map.Waves[kwargs.rarityOdds])
    -- self.samplers.rarity:testSampler(rarityArray, oddsArray)
    local sampleIdx = self.samplers.rarity:sampleDiscrete(oddsArray)
    local assetId = rarityArray[sampleIdx]
    -- print("assetId", assetId)
    return assetId
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function KillerBlockSpawnS:rideWorm(KillerBlock, Toucher, player, char, assetData)
    local maid = Maid.new()

    local uid = KillerBlock:GetAttribute("uid")
    char:SetAttribute("isRidenWorm", uid)
    KillerBlock:SetAttribute("isBeenRiden", true)

    local rootAttach = ComposedKey.getFirstDescendant(char, {"HumanoidRootPart", "RootAttachment"})
    if not rootAttach then return end

    local AMount = SharedSherlock:find({"EzRef", "GetSync"}, {inst=KillerBlock, refName="AMount"})
    local RigidConstraint = GaiaShared.create("RigidConstraint", {
        Parent = AMount.Parent,
        Attachment0 = AMount,
        Attachment1 = rootAttach,
    })

    local conn = KillerBlock.Destroying:Connect(function()
        char:SetAttribute("isRidenWorm", nil)
        KillerBlock:SetAttribute("isBeenRiden", nil)
        RigidConstraint:Destroy()
    end)

    maid:Add2(function()
        task.delay(10, function()
            conn:Disconnect()
            conn = nil
        end)
    end)

    return maid
end

function KillerBlockSpawnS:move(SRef, Toucher, assetData)
    -- -- SRef.AlignPosition.RigidityEnabled = false
    -- SRef.AlignPosition.MaxVelocity = Data.Engine.Engine.gameConfig.monsterSpeed or assetData.speed
    -- print("MaxVelocity: ", SRef.AlignPosition.MaxVelocity)
    -- SRef.AlignPosition.Attachment1 = self.P1Attach
    -- SRef.AlignOrientation.Attachment1 = self.P1Attach

    SRef.AlignPosition.Enabled = false
    Toucher.LinearVelocity.Enabled = true
    local speed = assetData.speed
    if Data.Engine.Engine.gameConfig.killerBlockSpeed then
        speed = Data.Engine.Engine.gameConfig.killerBlockSpeed
    end
    Toucher.LinearVelocity.VectorVelocity = Vector3.new(0, 0.01, -speed)
end

function KillerBlockSpawnS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            self.P0 = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="P0"})
            if not self.P0 then return end

            self.P1 = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="P1"})
            if not self.P1 then return end

            self.P1Attach = ComposedKey.getFirstDescendant(self.P1, {"Attachment"})
            if not self.P1Attach then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
    })
    return ok
end

function KillerBlockSpawnS:Destroy()
    self._maid:Destroy()
end

return KillerBlockSpawnS