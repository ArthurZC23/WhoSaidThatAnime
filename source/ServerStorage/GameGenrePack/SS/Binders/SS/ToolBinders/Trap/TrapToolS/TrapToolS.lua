local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local GaiaShared = Mod:find({"Gaia", "Shared"})

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include
raycastParams.FilterDescendantsInstances = {workspace.Map}
if RunService:IsStudio() then
    table.insert(raycastParams.FilterDescendantsInstances, workspace.Studio)
end

local overlapParams = OverlapParams.new()
overlapParams.MaxParts = 0
overlapParams.FilterType = Enum.RaycastFilterType.Include
overlapParams.FilterDescendantsInstances = {workspace.Map}
if RunService:IsStudio() then
    table.insert(overlapParams.FilterDescendantsInstances, workspace.Studio)
end
overlapParams.CollisionGroup = "Default"

local TrapToolS = {}
TrapToolS.__index = TrapToolS
TrapToolS.className = "TrapTool"
TrapToolS.TAG_NAME = TrapToolS.className

function TrapToolS.new(Tool)
    local self = {
        Tool = Tool,
        _maid = Maid.new(),
    }
    setmetatable(self, TrapToolS)

    if not self:getFields() then return end
    self._maid:Add(self.tool:handleToolEvents(self))

    return self
end

local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
function TrapToolS:activated()
    if self.db then return end
    -- overlapParams.FilterDescendantsInstances = {CollectionService:GetTagged("TrapToucher")}
    -- local Parts = workspace:GetPartBoundsInBox(self.charParts.hrp.CFrame, Vector3.new(6, 10, 6), overlapParams)
    -- if next(Parts) then
    --     local NotificationStreamRE = ComposedKey.getAsync(ReplicatedStorage, {"Remotes", "Events", "NotificationStream"})
    --     NotificationStreamRE:FireClient(player, {
    --         Text = ("Cannot put traps close to each other!"),
    --     })
    --     return
    -- end



    local basicToolId = self.Tool:GetAttribute("BasicToolsId")
    local toolData = Data.Tools.BasicTools.BasicTools.idData[basicToolId]
    if #CollectionService:GetTagged((("Trap_%s"):format(self.player.UserId))) >= Data.Tools.BasicTools.BasicTools.maxQty["Trap"] then
        NotificationStreamRE:FireClient(self.player, {
            Text = ("Max number of traps reached!"),
        })
        return
    end

    local downDir = Vector3.new(0, -10, 0)
    local raycast = workspace:Raycast(self.charParts.hrp.Position, downDir, raycastParams)
    if not (raycast and raycast.Instance) then return false end

    self.db = true

    -- local rayHit = raycast.Instance
    -- print("[TrapToolS:handleTraps] 5", rayHit:GetFullName())
    local cfAngle = self.charParts.hrp.CFrame.Rotation

    local Trap = GaiaShared.clone(ReplicatedStorage.Assets.Models.Traps[toolData.trapModelId], {
        Parent = self.playerBase.BaseF
    })
    Trap:SetAttribute("BasicToolsId", basicToolId)
    local cf = cfAngle + raycast.Position + 3 * self.charParts.hrp.CFrame.LookVector
    Trap:PivotTo(cf)
    Trap.Skeleton.Toucher:AddTag("TrapToucher")

    local attributes = {}
    for _, plr in ipairs({self.player}) do
        attributes[tostring(plr.UserId)] = true
    end
    GaiaShared.setAttributeScope(Trap, "IgnorePlayers", attributes)

    Trap:AddTag(("Trap_%s"):format(self.player.UserId))
    Trap:AddTag("Trap")

    do
        local action = {
            name = "remove",
            aId = basicToolId,
            gearIdx = self.Tool:GetAttribute("gearIdx")
        }
        self.tool.playerState:set(S.Session, "Gear", action)
    end

    self.Tool:Destroy()
end

function TrapToolS:deactivated()

end

function TrapToolS:equip()

end

function TrapToolS:unequip()

end

function TrapToolS:getFields()
    local ok = WaitFor.GetAsync({
        getter=function()
            do
                local bindersData = {
                    {"Tool", self.Tool},
                }
                if not BinderUtils.addBindersToTable(self, bindersData) then return end
            end
            self.player = self.tool.player
            self.char = self.tool.char

            local bindersData = {
                {"PlayerBase", self.player},
                {"CharParts", self.char},
            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.Tool.Parent
        end,
        cooldown=1
    })
    return ok
end

function TrapToolS:Destroy()
    self._maid:Destroy()
end

return TrapToolS