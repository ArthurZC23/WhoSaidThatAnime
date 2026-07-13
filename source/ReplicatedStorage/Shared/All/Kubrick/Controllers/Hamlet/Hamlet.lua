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
	elseif typeof(scene) == "table" then
		dialogueData = scene
	else
		error(("scene has unsupported type %s."):format(typeof(scene)))
	end
    self.dialogues = DialogueLoader.load(dialogueData)
	self.currentDialogue = 1
	self.char = player.Character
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

function Hamlet:clearDialogue()
	ClearDialogueBE:Fire()
end

function Hamlet:runScene()
    if not self.dialogues or #self.dialogues < 1 then
        error("Load non empty dialogue before running scene.", 2)
    end
	while self.currentDialogue <= #self.dialogues and self.char.Parent do
		self:sayLine({})
		if self.dialogues[self.currentDialogue - 1].kwargs.hold then
			Promise.delay(self.dialogues[self.currentDialogue - 1].kwargs.hold):await()
		end
    end
end

function Hamlet:runSceneYield()
	-- Need to do this for in game dialogue don't mess up with monster grab
	Promise.try(function()
		if not self.dialogues or #self.dialogues < 1 then
			error("Load non empty dialogue before running scene.", 2)
		end
		while self.currentDialogue <= #self.dialogues and self.char.Parent do
			self:sayLineYield({})
			if self.dialogues[self.currentDialogue - 1].kwargs.hold then
				Promise.delay(self.dialogues[self.currentDialogue - 1].kwargs.hold):await()
			end
		end
		self:clearDialogue()
	end)	
end

function Hamlet:Destroy()
	self:clearDialogue()
end

return Hamlet