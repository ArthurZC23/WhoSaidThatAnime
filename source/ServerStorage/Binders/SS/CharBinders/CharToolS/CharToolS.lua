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
local TableUtils = Mod:find({"Table", "Utils"})
local PlayerUtils = Mod:find({"PlayerUtils", "PlayerUtils"})
local CollectablesUtils = Mod:find({"GameModules", "Collectables", "Shared", "Utils"})

local function setAttributes()

end
setAttributes()

local GaiaShared = Mod:find({"Gaia", "Shared"})
local RootToolF = GaiaShared.create("Folder", {
    Name = "Tools",
    Parent = ReplicatedStorage.Tmp,
})

local CharToolsS = {}
CharToolsS.__index = CharToolsS
CharToolsS.className = "CharTools"
CharToolsS.TAG_NAME = CharToolsS.className

function CharToolsS.new(char)
    local self = {
        char = char,
        _maid = Maid.new(),
        tools = {},
    }
    setmetatable(self, CharToolsS)

    if not self:getFields() then return end
    self:setPlayerNetwork()
    self:createRemotes()
    -- self:addStudioTools()
    -- self:handleBackpackSlots()
    -- self:addCharToolFolder()
    self:handleToolStash()
    self:handleEquipTool()
    -- self:addGear()

    return self
end


local Promise = Mod:find({"Promise", "Promise"})
function CharToolsS:handleBackpackSlots()
    local addCache = {}
    local removeCache = {}
    local numTools = 0
    local function add(backpackStoreState, action)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateSlots")
        table.insert(addCache, action.uid)
        numTools += 1
        local promise
        if numTools > Data.Backpack.Backpack.maxBackpackSlots then
            promise = Promise.delay(1)
        else
            promise = Promise.delay(1 / 60) -- Avoid several trigger at the same time
        end
        uMaid:Add2(promise:andThen(function()
            local backpackSessionState = self.charState:get(S.Session, "Backpack")
            local slots = backpackSessionState.slots
            for _, uid in ipairs(addCache) do
                table.insert(slots, uid)
            end
            do
                local _action = {
                    name = "setBackpackSlots",
                    slots = slots,
                }
                self.charState:set(S.Session, "Backpack", _action)
            end
            addCache = {}
        end))
    end

    local function remove(backpackStoreState, action)
        if self._maid.isDestroyed then return end
        local uMaid = self._maid:Add2(Maid.new(), "UpdateSlots")
        removeCache[action.uid] = true
        numTools -= 1
        local promise
        if numTools > Data.Backpack.Backpack.maxBackpackSlots then
            promise = Promise.delay(0.5)
        else
            promise = Promise.delay(1 / 60)
        end

        do
            local backpackSessionState = self.charState:get(S.Session, "Backpack")
            local slots = backpackSessionState.slots
            for i = 1, Data.Backpack.Backpack.maxBackpackSlots do
                if removeCache[slots[i]] then
                    promise = Promise.delay(1 / 60)
                    break
                end
            end
        end

        uMaid:Add2(promise:andThen(function()
            local backpackSessionState = self.charState:get(S.Session, "Backpack")
            local slots = backpackSessionState.slots
            local newSlots = {}
            for _, uid in ipairs(slots) do
                if removeCache[uid] then continue end
                table.insert(newSlots, uid)
            end
            -- for _, uid in ipairs(removeCache) do
            --     local idx = table.find(slots, uid)
            --     table.remove(slots, idx)
            -- end
            do
                local _action = {
                    name = "setBackpackSlots",
                    slots = newSlots,
                }
                self.charState:set(S.Session, "Backpack", _action)
            end
            removeCache = {}
        end))
    end

    local function initBackpackSlots(backpackStoreState)
        local slots = {}
        local orderedSlots = {}
        local unorderedSlots = {}
        for uid, toolStateData in pairs(backpackStoreState.st) do
            if toolStateData.lo then
                table.insert(orderedSlots, {uid, toolStateData.lo})
            else
                table.insert(unorderedSlots, {uid, Data.Backpack.Backpack.backpackSize + math.min(tonumber(uid), 100e3)})
            end
        end
        table.sort(orderedSlots, function(a, b)
            return a[2] < b[2]
        end)
        table.sort(unorderedSlots, function(a, b)
            return tonumber(a[1]) < tonumber(b[1])
        end)
        for i, data in ipairs(orderedSlots) do
            table.insert(slots, data[1])
        end
        for i, data in ipairs(unorderedSlots) do
            table.insert(slots, data[1])
        end
        numTools = #slots
        do
            local _action = {
                name = "setBackpackSlots",
                slots = slots,
            }
            self.charState:set(S.Session, "Backpack", _action)
        end
    end

    self._maid:Add2(self.playerState:getEvent(S.Stores, "Backpack", "remove"):Connect(remove))
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Backpack", "add"):Connect(add))
    local backpackStoreState = self.playerState:get(S.Stores, "Backpack")
    initBackpackSlots(backpackStoreState)
end


function CharToolsS:addStudioTools()
    if not RunService:IsStudio() then return end
    local tools = {

    }
    for _, toolProto in ipairs(tools) do
        local tool = ReplicatedStorage.Assets.Tools[toolProto]:Clone()
        tool.Parent = self.player.Backpack
    end
end

function CharToolsS:addCharToolFolder()
    self.ToolF = self._maid:Add2(GaiaShared.create("Folder", {
        Name = ("%s"):format(self.player.UserId),
        Parent = RootToolF,
    }))
end

function CharToolsS:_getTool_Crate(backpackStoreState, uid, toolStateData)
    local assetData = Data.Collectables.Collectables.idData[toolStateData.aId]
    local Tool = assetData.CrateTool:Clone()
    Tool.Name = assetData.crateToolName
    Tool:AddTag("Tool")
    Tool:AddTag("ToolBasicWeld")
    Tool:SetAttribute("backpackUid", uid)
    for _, tag in ipairs(assetData.crateToolTags) do
        Tool:AddTag(tag)
    end
    return Tool
end

function CharToolsS:_getTool_BasicTool(backpackStoreState, uid, toolStateData)
    local assetData = Data.Tools.BasicTools.idData[toolStateData.tId]
    local Tool = assetData.Tool:Clone()
    Tool.Name = assetData.viewName
    Tool:AddTag("Tool")
    Tool:AddTag("ToolBasicWeld")
    Tool:SetAttribute("backpackUid", uid)
    for _, tag in ipairs(assetData.tags) do
        Tool:AddTag(tag)
    end
    return Tool
end

function CharToolsS:getCollectableName(collData, toolStateData)
    return collData.viewName
end

function CharToolsS:_getTool_Collectables(backpackStoreState, uid, toolStateData)
    local aId = toolStateData.aId
    local assetData = Data.Collectables.Collectables.idData[aId]
    local Model = assetData.Model:Clone()
    for _, desc in ipairs(Model:GetDescendants()) do
        if not desc:IsA("BasePart") then continue end
        desc.Anchored = false
        desc.CanCollide = false
        desc.CastShadow = false
        desc.Massless = true
    end
    local Tool = Data.Collectables.Collectables.ToolProto:Clone()
    Tool.Handle.RigidConstraint.Attachment1 = Model.SRefTool.Attachment
    Model:PivotTo(Tool.Handle.CFrame - Model.SRefTool.Attachment.CFrame.Position)
    Model.Parent = Tool
    -- Tool:ScaleTo(toolStateData.s)
    Tool.Name = CollectablesUtils.getCollectableName(assetData, toolStateData)
    Tool:SetAttribute("backpackUid", uid)
    Tool:SetAttribute("aId", aId)
    Tool:SetAttribute("playerId", self.player.UserId)
    Tool:AddTag("Tool")
    Tool:AddTag("ToolBasicWeld")
    Tool:AddTag("ToolBasicAnimation")
    -- Tool:AddTag("CollectableMutatorsTool")
    -- Tool:AddTag("CollectableMutators")
    Tool:AddTag("CollectableTool")
    for i, tag in ipairs(assetData.tags) do
        Tool:AddTag(tag)
    end
    if toolStateData.eq then
        task.defer(function()
            self.charParts.humanoid:EquipTool(Tool)
        end)
    end
    return Tool
end

function CharToolsS:getTool(backpackStoreState, uid, toolStateData)
    -- toolStateData needs to have the info to build the tool
    local _typeId = toolStateData._t
    local typeName = Data.Tools.ToolsTypes.idData[_typeId].name
    return self[("_getTool_%s"):format(typeName)](self, backpackStoreState, uid, toolStateData)
end

function CharToolsS:handleToolStash()
    local function add(backpackStoreState, action)
        local uid = action.uid
        local maid = self._maid:Add2(Maid.new(), ("Tool_%s"):format(action.uid))
        local toolStateData = backpackStoreState.st[uid]
        local Tool = maid:Add2(self:getTool(backpackStoreState, uid, toolStateData))
        maid:Add2(function()
            self.tools[uid] = nil
        end)
        self.tools[uid] = Tool
        Tool.Parent = self.Backpack
    end

    local function change(backpackStoreState, action)

    end

    local function remove(backpackStoreState, action)
        self._maid:Remove(("Tool_%s"):format(action.uid))
    end

    self._maid:Add2(self.playerState:getEvent(S.Stores, "Backpack", "add"):Connect(add))
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Backpack", "setBackpack"):Connect(change))
    self._maid:Add2(self.playerState:getEvent(S.Stores, "Backpack", "remove"):Connect(remove))
    local state = self.playerState:get(S.Stores, "Backpack")
    for toolUid, toolData in pairs(state.st) do
        add(state, {
            uid = toolUid,
            data= toolData,
        })
    end
end

function CharToolsS:handleEquipTool()
    self.network:Connect(self.EquipToolRE.OnServerEvent, function(player, toolUid)
        local backpackStoreState = self.playerState:get(S.Stores, "Backpack")
        local backpackSessionState = self.charState:get(S.Session, "Backpack")
        if backpackSessionState.eq == toolUid then
            self._maid:Remove("EquipTool")
            return
        end
        local maid = self._maid:Add2(Maid.new(), "EquipTool")
        local Tool = self.tools[toolUid]

        maid:Add2(function()
            do
                local action = {
                    name = "uneq",
                }
                self.charState:set(S.Session, "Backpack", action)
            end
            self.charParts.humanoid:UnequipTools(Tool)
        end)

        do
            local action = {
                name = "eq",
                uid = toolUid,
            }
            self.charState:set(S.Session, "Backpack", action)
        end
        self.charParts.humanoid:EquipTool(Tool)
    end)
end

function CharToolsS:createRemotes()
    self._maid:Add(GaiaServer.createBinderRemotes(self, self.char, {
        events = {"EquipTool"},
        functions = {},
    }))
end

function CharToolsS:setPlayerNetwork()
    self.network = self._maid:Add(PlayerNetwork.new(self.player))
    self.network:addDebounce({
        args={self.player, 0.1},
    })
end

local WaitFor = Mod:find({"WaitFor", "WaitFor"})
function CharToolsS:getFields()
    return WaitFor.GetAsync({
        getter=function()
            self.player = PlayerUtils:GetPlayerFromCharacter(self.char)
            if not self.player then return end

            self.Backpack = ComposedKey.getFirstDescendant(self.player, {"Backpack"})
            if not self.Backpack then return end

            local bindersData = {
                {"CharParts", self.char},
                {"CharState", self.char},
                {"CharProps", self.char},
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            return true
        end,
        keepTrying=function()
            return self.char.Parent
        end,
        cooldown=nil
    })
end

function CharToolsS:Destroy()
    self._maid:Destroy()
end

return CharToolsS