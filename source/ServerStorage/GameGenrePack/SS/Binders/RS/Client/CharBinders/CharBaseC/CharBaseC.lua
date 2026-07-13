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
local Promise = Mod:find({"Promise", "Promise"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})

local CharBaseC = {}
CharBaseC.__index = CharBaseC
CharBaseC.className = "CharBase"
CharBaseC.TAG_NAME = CharBaseC.className

function CharBaseC.new(char)
    local isLocalChar, player = CharUtils.isLocalChar(char)
    if not isLocalChar then return end

    local self = {
        player = player,
        char = char,
        _maid = Maid.new(),
    }
    setmetatable(self, CharBaseC)

    if not self:getFields() then return end
    self:handleSteal()

    return self
end

local GaiaShared = Mod:find({"Gaia", "Shared"})
function CharBaseC:handleSteal()
    local Attachment = GaiaShared.create("Attachment", {
        Name = "BaseLandmark",
        Parent = self.PlayerSRef,
    })

    local function update(state)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateStealLandmark")
        if not state.stealing then return end
        uMaid:Add2(GaiaShared.clone(ReplicatedStorage.Assets.Beams.DirectionBeam, {
            Attachment0 = Attachment,
            Attachment1 = self.rootAttach,
            Parent = self.charParts.hrp,
        }))
    end
    self._maid:Add2(self.playerState:getEvent(S.Session, "Collectables", "stopSteal"):Connect(update))
    self._maid:Add2(self.playerState:getEvent(S.Session, "Collectables", "startSteal"):Connect(update))
    local state = self.playerState:get(S.Session, "Collectables")
    update(state)
end

function CharBaseC:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
                {"CharState", self.char},
                {"CharParts", self.char},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            self.rootAttach = ComposedKey.getFirstDescendant(self.char, {"HumanoidRootPart", "RootAttachment"})
            if not self.rootAttach then return end

            self.baseId = self.player:GetAttribute("baseId")
            if not self.baseId then return end

            self.TycoonArea = SharedSherlock:find({"EzRef", "GetSync"}, {inst=workspace, refName="TycoonArea"})
            if not self.TycoonArea then return end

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

function CharBaseC:Destroy()
    self._maid:Destroy()
end

return CharBaseC