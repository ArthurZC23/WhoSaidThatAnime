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
local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})

local function setAttributes()

end
setAttributes()

local PlayerTutorialsS = {}
PlayerTutorialsS.__index = PlayerTutorialsS
PlayerTutorialsS.className = "PlayerTutorials"
PlayerTutorialsS.TAG_NAME = PlayerTutorialsS.className

function PlayerTutorialsS.new(player)
    local self = {
        player = player,
        _maid = Maid.new(),
        tutorialsSteps = {},
    }
    setmetatable(self, PlayerTutorialsS)

    if Data.Engine.Engine.skipStartTutorial then return end
    if not self:getFields() then return end
    self:createRemotes()
    self:setPlayerNetwork()
    self:handleTutorialNextStep()
    self:handleTutorials()

    return self
end

function PlayerTutorialsS:handleTutorialNextStep()
    self.network:Connect(self.RequestTutorialNextStepRE.OnServerEvent, function(player, tutorialId, tutorialStep)
        if not self.tutorialsSteps[tutorialId] then return end

        local currentStep = self.tutorialsSteps[tutorialId]
        if currentStep ~= tutorialStep then return end

        local nextStep = tostring(tonumber(currentStep) + 1)
        self.tutorialsSteps[tutorialId] = nextStep

        local currentStepData = Data.Tutorials.Tutorials.idData[tutorialId].steps[currentStep]
        local nextStepData = Data.Tutorials.Tutorials.idData[tutorialId].steps[nextStep]

        for _, tag in ipairs(currentStepData.charTags) do
            do
                local action = {
                    name = "removeTag",
                    tag = tag,
                }
                self.playerState:set(S.Session, "CharTags", action)
            end
        end

        for _, tag in ipairs(currentStepData.playerTags) do
            self.player:RemoveTag(tag)
        end

        if nextStepData then
            self.player:SetAttribute(("Tutorial%s"):format(tutorialId), nextStep)
            for _, tag in ipairs(nextStepData.charTags) do
                do
                    local action = {
                        name = "addTag",
                        tag = tag,
                    }
                    self.playerState:set(S.Session, "CharTags", action)
                end
            end

            for _, tag in ipairs(nextStepData.playerTags) do
                self.player:AddTag(tag)
            end
        else
            self.player:SetAttribute(("Tutorial%s"):format(tutorialId), nil)
            do
                local action = {
                    name = "finishTutorial",
                    tutorialId = tutorialId,
                }
                self.playerState:set(S.Stores, "Tutorials", action)
            end
        end
    end)
end

function PlayerTutorialsS:handleTutorials()
    local function update(state, action)
        if self._maid.isDestroyed then return end
        self._maid:Remove(("Tutorial_%s"):format(action.tutorialId))
    end
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Tutorials", "finishTutorial"):Connect(update))

    local playerTutorialState = self.playerState:get(S.Stores, "Tutorials")
    for id, data in pairs(Data.Tutorials.Tutorials.idData) do
        if playerTutorialState.f[id] then continue end
        self:startTutorial(id, data)
    end
end

function PlayerTutorialsS:startTutorial(id, data)
    self.tutorialsSteps[id] = "1"
    self.player:SetAttribute(("Tutorial%s"):format(id), "1")
    local stepData = data.steps[self.tutorialsSteps[id]]
    for _, tag in ipairs(stepData.charTags) do
        do
            local action = {
                name = "addTag",
                tag = tag,
            }
            self.playerState:set(S.Session, "CharTags", action)
        end
    end

    for _, tag in ipairs(stepData.playerTags) do
        self.player:AddTag(tag)
    end
end

function PlayerTutorialsS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.player, {
        events = {"RequestTutorialNextStep"},
        functions = {},
    }))
end

function PlayerTutorialsS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function PlayerTutorialsS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
        cooldown=nil
    })
end

function PlayerTutorialsS:Destroy()
    self._maid:Destroy()
end

return PlayerTutorialsS