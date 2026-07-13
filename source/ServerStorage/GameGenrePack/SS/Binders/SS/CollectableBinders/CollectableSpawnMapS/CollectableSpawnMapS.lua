warn("Refactor stolen to be charState")

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local GaiaShared = Mod:find({"Gaia", "Shared"})
local BigBen = Mod:find({"Cronos", "BigBen"})
local Cronos = Mod:find({"Cronos", "Cronos"})

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local function setAttributes()

end
setAttributes()

local CollectableSpawnMapS = {}
CollectableSpawnMapS.__index = CollectableSpawnMapS
CollectableSpawnMapS.className = "CollectableSpawnMap"
CollectableSpawnMapS.TAG_NAME = CollectableSpawnMapS.className

function CollectableSpawnMapS.new(RootModel)
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, CollectableSpawnMapS)

    if not self:getFields() then return end
    self:createRemotes()
    self:setNetworkOwner()
    self:setSaleInterface()

    Debris:AddItem(self.RootModel, self.duration)

    return self
end

function CollectableSpawnMapS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.RootModel, {
        events = {},
        functions = {},
    }))
end

function CollectableSpawnMapS:setNetworkOwner()
    self._maid:Add(BigBen.every(30, "Heartbeat", "time_", true):Connect(function()
        self.Pp:SetNetworkOwner(nil)
    end))
end

function CollectableSpawnMapS:setSaleInterface()
    self:addProximityPrompt()
    self:handleGrabRequest()
end

function CollectableSpawnMapS:addProximityPrompt()
    self.proxPrompt = self._maid:Add2(GaiaShared.create("ProximityPrompt", {
        Parent = self.attach,
        ClickablePrompt = true,
        Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton,
        GamepadKeyCode = Enum.KeyCode.ButtonX,
        KeyboardKeyCode = Enum.KeyCode.E,
        MaxActivationDistance = 20,
        ActionText = "Grab!",
        HoldDuration = 0.25,
        RequiresLineOfSight = false,
    }))
end

function CollectableSpawnMapS:handleGrabRequest()
    self._maid:Add2(self.proxPrompt.Triggered:Connect(function(player)
        local playerState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerState", inst = player})
        if not playerState then return end

        local playerBase = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "PlayerBase", inst = player})
        if not playerBase then return end

        local char = player.Character
        if not (char and char.Parent) then return end
        local charState = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CharState", inst = char})
        if not charState then return end

        local hasSpace = self.collectableUtils:playerHasCollectableSpaceInTycoon(playerState)
        if not hasSpace then return end

        local collectablesPlayerSessionState = playerState:get(S.Session, "Collectables")
        local collectablesCharSessionState = charState:get(S.Session, "Collectables")
        local baseState = playerState:get(S.Stores, "Bases")
        local isStealing = collectablesPlayerSessionState.stealing
        -- local maxGrabs = baseState.grab
        local maxGrabs = 1
        local numGrabs = #collectablesCharSessionState.grabs
        if numGrabs >= maxGrabs then
            NotificationStreamRE:FireClient(playerState.player, {
                Text = (("Already at max capacity!"):format(Data.Collectables.Collectables.viewName)),
            })
            return
        end
        if isStealing then
            NotificationStreamRE:FireClient(playerState.player, {
                Text = (("Cannot grab while stealing!"):format(Data.Collectables.Collectables.viewName)),
            })
            return
        end

        self._maid:Remove("GrabRequest")
        self.proxPrompt.Enabled = false

        local dur = self.t1 - Cronos:getTime()
        do
            local action = {
                name = "startGrab",
                id = self.collectableId,
                mu = {},
                dur = dur,
                lvl = self.RootModel:GetAttribute("lvl"),
            }
            charState:set(S.Session, "Collectables", action)
        end

        print("Destroy")
        self.RootModel:Destroy()

    end), "GrabRequest")
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CollectableSpawnMapS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local Devices = ReplicatedStorage.Devices
            self.collectableUtils = SharedSherlock:find({"Binders", "getInstObj"}, {tag = "CollectableUtils", inst = Devices.CollectableUtils})
            if not self.collectableUtils then return end

            self.collectableId = self.RootModel:GetAttribute("CollectableId")
            if not self.collectableId then return end

            self.t1 = self.RootModel:GetAttribute("t1")
            if not self.t1 then return end

            self.duration = self.RootModel:GetAttribute("duration")
            if not self.duration then return end

            self.Pp = self.RootModel.PrimaryPart
            if not self.Pp then return end

            self.attach = ComposedKey.getFirstDescendant(self.Pp, {"RootAttachment"})
            if not self.attach then return end

            -- self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            -- if not self.TycoonArea then return end

            -- self.BasesF = SharedSherlock:find({"EzRef", "GetSync"}, {inst=self.TycoonArea, refName="Bases"})
            -- if not self.BasesF then return end
            -- self.BasesF = self.BasesF:FindFirstChild("Bases")
            -- if not self.BasesF then return end

            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            -- self.MutatorsF = ComposedKey.getFirstDescendant(self.RootModel, {"Attributes", "Mutators"})
            -- if not self.MutatorsF then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
        cooldown=nil
    })
end

function CollectableSpawnMapS:Destroy()
    self._maid:Destroy()
end

return CollectableSpawnMapS