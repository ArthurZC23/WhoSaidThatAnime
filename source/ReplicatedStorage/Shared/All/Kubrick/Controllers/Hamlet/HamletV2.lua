local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MegaPack = ReplicatedStorage.MegaPack

local Promise = require(MegaPack.Promise.Promise)

local RootFolder = script.Parent
local DialogueLoader = require(RootFolder.DialogueLoader)

local player = Players.LocalPlayer
local BindablesFolder = player.PlayerScripts:WaitForChild("Bindables")
local Events = BindablesFolder.Events
local Functions = BindablesFolder.Functions
local RenderDialogueBE = Events:WaitForChild("RenderDialogue")
local ClearDialogueBE = Events:WaitForChild("ClearDialogue")
local RenderDialogueBF = Functions:WaitForChild("RenderDialogue")

local GetDialogueDataRF = ReplicatedStorage.Remotes.Functions:WaitForChild("GetDialogueData")

local Hamlet = {}
Hamlet.__index = Hamlet

function Hamlet.new(scene)
    local self = {}
	setmetatable(self, Hamlet)
	local dialogueData

	if typeof(scene) == "string" then
		dialogueData = GetDialogueDataRF:InvokeServer(scene)
		self.sceneName = scene
	elseif typeof(scene) == "table" then
		dialogueData = scene
	else
		error(("scene has unsupported type %s."):format(typeof(scene)))
	end

	self.dialogues = DialogueLoader.load(dialogueData)
	
	self.currentDialogue = 1
	self.sceneName = self.dialogues[self.currentDialogue].kwargs.sceneName
	self.priority = self.dialogues[self.currentDialogue].kwargs.priority
	if not self.priority then
		error("Scene don't have a priority.")
	end
    return self
end

function Hamlet:sayLineYield()
    local line = self.dialogues[self.currentDialogue]
    RenderDialogueBF:Invoke(line)
    self.currentDialogue = self.currentDialogue + 1
end

function Hamlet:sayLine(extraKwargs)
	local line = self.dialogues[self.currentDialogue]
	for k, v in pairs(extraKwargs) do
		line.kwargs[k] = v
	end
    RenderDialogueBE:Fire(line)
    self.currentDialogue = self.currentDialogue + 1
end

function Hamlet:runScene()
    if not self.dialogues or #self.dialogues < 1 then
        error("Load non empty dialogue before running scene.", 2)
    end
    while self.currentDialogue <= #self.dialogues do
		self:sayLine({})
		if self.dialogues[self.currentDialogue - 1].kwargs.hold then
			Promise.delay(self.dialogues[self.currentDialogue - 1].kwargs.hold):await()
		end
    end
end

function Hamlet:runSceneYield()
	if not self.dialogues or #self.dialogues < 1 then
		error("Load non empty dialogue before running scene.", 2)
	end
	while self.currentDialogue <= #self.dialogues do
		self:sayLineYield({})
		if self.dialogues[self.currentDialogue - 1].kwargs.hold then
			Promise.delay(self.dialogues[self.currentDialogue - 1].kwargs.hold):await()
		end
	end
end

function Hamlet:clearDialogue()
	ClearDialogueBE:Fire()
end

function Hamlet:Destroy()
	ClearDialogueBE:Fire()
end

return Hamlet