local Players  = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings

local localPlayer = Players.LocalPlayer

local function setAttributes()
    script:SetAttribute("PushForceMag", 1.5e3)
end
setAttributes()

local WaveC = {}
WaveC.__index = WaveC
WaveC.className = "Wave"
WaveC.TAG_NAME = WaveC.className

function WaveC.new(RootModel)
    local self = {
        _maid = Maid.new(),
        RootModel = RootModel,
    }
    setmetatable(self, WaveC)

    if not self:getFields() then return end
    self:handleView()
    self:handleToucheChar()

    return self
end

function WaveC:handleView(data)
    local function update()
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "View")
        local isSurfing = localPlayer:GetAttribute("isSurfing")
        if isSurfing then
            for _, desc in ipairs(self.Model:GetDescendants()) do
                if desc:IsA("BasePart") then
                    desc.Transparency = 1
                elseif desc:IsA("ParticleEmitter") then
                    desc.Enabled = false
                end
                self.Sfx:Pause()
                self.BillboardGui.Enabled = false
            end
            for _, desc in ipairs(self.Skeleton:GetDescendants()) do
                if desc:IsA("BasePart") then
                    desc.Transparency = 1
                elseif desc:IsA("ParticleEmitter") then
                    desc.Enabled = false
                end
            end
        else
            for _, desc in ipairs(self.Model:GetDescendants()) do
                if desc:IsA("BasePart") then
                    desc.Transparency = 0
                elseif desc:IsA("ParticleEmitter") then
                    desc.Enabled = true
                end
                self.Sfx:Resume()
                self.BillboardGui.Enabled = true
            end
            for _, desc in ipairs(self.Skeleton:GetDescendants()) do
                if desc:IsA("BasePart") then

                elseif desc:IsA("ParticleEmitter") then
                    desc.Enabled = true
                end
            end
        end
    end
    self._maid:Add(localPlayer:GetAttributeChangedSignal("isSurfing"):Connect(update))
    update()
end

function WaveC:validateCharTouch(data)
    if Data.Engine.Engine.gameConfig.blockSurf then return end
    if data.player:GetAttribute("isSurfing") then return end
    local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = data.player})
    if not playerState then return end

    local charState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharState", inst = data.char})
    if not charState then return end

    data.playerState = playerState
    data.charState = charState

    return true
end

local LocalDebounce = Mod:find({"Debounce", "Local"})
function WaveC:handleToucheChar()
    local maid = Maid.new()
    maid:Add2(self.Toucher.Touched:Connect(LocalDebounce.playerHrpCooldown(
        function(player, char)
            local data = {player = player, char = char}
            if not self:validateCharTouch(data) then return end
            local collSessionState = data.charState:get(S.Session, "Collectables")
            if next(collSessionState.grabs) then
                maid:Add2(self:surf(self.RootModel, data))
            else
                maid:Add2(self:damageChar(self.Toucher, data))
            end
        end,
        0.5
    )))
    return maid
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function WaveC:surf(KillerBlock, data)
    local maid = Maid.new()

    maid:Add2(WaitFor.BObj(data.char, "CharSurf"):andThen(function(charSurf)
        charSurf:start(KillerBlock, self.SurfAttachment)
    end))

    return maid
end

function WaveC:damageChar(Toucher, data)
    local maid = Maid.new()

    local damage = 1e15

    local dir = (Toucher.CFrame.LookVector + Vector3.new(0, 1, 0)).Unit
    local CharDamageWaveRE = ComposedKey.getEvent(data.char, "CharDamageWave")
    if not CharDamageWaveRE then return end
    CharDamageWaveRE:FireServer(damage, dir)

    return maid
end

function WaveC:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            self.Model = ComposedKey.getFirstDescendant(self.RootModel, {"Model"})
            if not self.Model then return end

            self.Skeleton  = ComposedKey.getFirstDescendant(self.RootModel, {"Skeleton"})
            if not self.Skeleton then return end

            self.Sfx = ComposedKey.getFirstDescendant(self.RootModel, {"Skeleton", "SRefSound", "WaterSfx"})
            if not self.Sfx then return end

            self.BillboardGui = ComposedKey.getFirstDescendant(self.RootModel, {"Skeleton", "SRefUi", "BillboardGui"})
            if not self.BillboardGui then return end

            self.Toucher = ComposedKey.getFirstDescendant(self.RootModel, {"Skeleton", "Toucher"})
            if not self.Toucher then return end

            self.SurfAttachment = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.RootModel, refName="SurfAttachment"})
            if not self.SurfAttachment then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
    })
    return ok
end

function WaveC:Destroy()
    self._maid:Destroy()
end

return WaveC