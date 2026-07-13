local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, { "Sherlocks", "Shared", "Mod" }))
local Maid = Mod:find({ "Maid" })
local SharedSherlock = Mod:find({ "Sherlocks", "Shared" })
local BinderUtils = Mod:find({ "Binder", "Utils" })
local Data = Mod:find({ "Data", "Data" })
local WaitFor = Mod:find({ "WaitFor", "WaitFor" })
local TableUtils = Mod:find({ "Table", "Utils" })
local CharUtils = Mod:find({ "CharUtils", "CharUtils" })
local S = Data.Strings.Strings

local function setAttributes() end
setAttributes()

local MutatorItemC = {}
MutatorItemC.__index = MutatorItemC
MutatorItemC.className = "MutatorItem"
MutatorItemC.TAG_NAME = MutatorItemC.className

function MutatorItemC.new(Tool)
	if not (Tool:IsDescendantOf(workspace) or Tool:FindFirstAncestor("Backpack")) then
		return
	end
	local self = {
		Tool = Tool,
		_maid = Maid.new(),
	}
	setmetatable(self, MutatorItemC)
	if not self:getTool() then
		return
	end

	local isLocalChar = CharUtils.isLocalChar(self.char)
	if not isLocalChar then
		return
	end

	if not self:getFields() then
		return
	end
	self._maid:Add(self.tool:handleToolEvents(self))

	return self
end

function MutatorItemC:enableBaseMutateZone()
	local maid = Maid.new()

	maid:Add2(function()
		for _, desc in ipairs(self.MutateFaceZone:GetDescendants()) do
			if desc:IsA("BasePart") then
				desc.Transparency = 1
				continue
			end
			if desc:IsA("BillboardGui") then
				desc.Enabled = false
				continue
			end
		end
		self.MutateFaceZoneProximityPrompt.Enabled = false
	end)
	for _, desc in ipairs(self.MutateFaceZone:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.Transparency = 0
			continue
		end
		if desc:IsA("BillboardGui") then
			desc.Enabled = true
			continue
		end
	end

	self.MutateFaceZoneProximityPrompt.Enabled = true
	maid:Add2(self.MutateFaceZoneProximityPrompt.Triggered:Connect(function()
        local Tool = self.char:FindFirstChildOfClass("Tool")
        if not Tool then return end
        local toolUid = Tool:GetAttribute("backpackUid")
		do
			local action = {
				name = "startChooseCollectableToMutate",
				value = true,
				toolUid = toolUid,
			}
			self.playerState:set(S.LocalSession, "Mutators", action)
		end
	end))

	return maid
end

function MutatorItemC:equip()
	local maid = self._maid:Add2(Maid.new(), "Equip")
	maid:Add2(function()
		self.player:SetAttribute("hasMutatorItem", nil)
	end)
	self.player:SetAttribute("hasMutatorItem", true)

	maid:Add2(self:enableBaseMutateZone())
end

function MutatorItemC:unequip()
	self._maid:Remove("Equip")
end

function MutatorItemC:activated() end

function MutatorItemC:deactivated() end

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer

function MutatorItemC:getFields()
	return WaitFor.GetAsync({
		getter = function()
			do
				local bindersData = {
					{ "CharParts", self.char },
					{ "PlayerState", localPlayer },
				}
				if not BinderUtils.addBindersToTable(self, bindersData) then
					return
				end
			end

			self.TycoonArea = SharedSherlock:find({ "EzRef", "GetSync" }, { inst = workspace, refName = "TycoonArea" })
			if not self.TycoonArea then
				return
			end

			self.BasesF = SharedSherlock:find({ "EzRef", "GetSync" }, { inst = self.TycoonArea, refName = "Bases" })
			if not self.BasesF then
				return
			end
			self.BasesF = self.BasesF:FindFirstChild("Bases")
			if not self.BasesF then
				return
			end

			local baseState = self.playerState:get(S.Session, "Bases")
			self.baseId = baseState.base
			if not self.baseId then
				return
			end

			self.Base = ComposedKey.getFirstDescendant(self.BasesF, { self.baseId, "Base" })
			if not self.Base then
				return
			end

			self.MutateFaceZone = SharedSherlock:find(
				{ "EzRef", "GetSync" },
				{ inst = self.Base, refName = "MutateFaceZone" }
			)
			if not self.MutateFaceZone then
				return
			end

			self.MutateFaceZoneProximityPrompt = SharedSherlock:find(
				{ "EzRef", "GetSync" },
				{ inst = self.Base, refName = "MutateFaceZoneProximityPrompt" }
			)
			if not self.MutateFaceZoneProximityPrompt then
				return
			end

			return true
		end,
		keepTrying = function()
			return self.Tool.Parent
		end,
		cooldown = 1,
	})
end

function MutatorItemC:getTool()
	return WaitFor.GetAsync({
		getter = function()
			do
				local bindersData = {
					{ "Tool", self.Tool },
				}
				if not BinderUtils.addBindersToTable(self, bindersData) then
					return
				end
			end
			self.char = self.tool.char
			self.handle = self.tool.handle
			self.player = self.tool.player

			return true
		end,
		keepTrying = function()
			return self.Tool.Parent
		end,
		cooldown = 1,
	})
end

function MutatorItemC:Destroy()
	self._maid:Destroy()
end

return MutatorItemC
