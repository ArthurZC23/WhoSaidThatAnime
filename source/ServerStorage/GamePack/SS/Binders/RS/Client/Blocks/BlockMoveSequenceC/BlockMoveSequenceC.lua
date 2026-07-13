local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local BinderUtils = Mod:find({"Binder", "Utils"})

local BlockMoveSequenceC = {}
BlockMoveSequenceC.__index = BlockMoveSequenceC
BlockMoveSequenceC.className = "BlockMoveSequence"
BlockMoveSequenceC.TAG_NAME = BlockMoveSequenceC.className

function BlockMoveSequenceC.new(RootModel)
    if not RootModel:FindFirstAncestor("Workspace") then return end
    local self = {
        RootModel = RootModel,
        _maid = Maid.new(),
    }
    setmetatable(self, BlockMoveSequenceC)

    if not self:getFields() then return end
    self:startSequence()

    return self
end

local TweenService = game:GetService("TweenService")
function BlockMoveSequenceC:startSequence()
    local Sequence = self.RootModel.Skeleton.Sequence
    local SequenceChildren = Sequence:GetChildren()
    local PP = self.RootModel.Model.PrimaryPart
    while true do
        for i = 1, #SequenceChildren do
            local SequenceBlock = Sequence[i]
            local duration = SequenceBlock:GetAttribute("duration")
            if not duration then error("") end
            local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0)
            local goal = {
                CFrame = SequenceBlock.CFrame,
            }
            local tween = TweenService:Create(PP, tweenInfo, goal)
            tween:Play()
            tween.Completed:Wait()
        end
    end
end



function BlockMoveSequenceC:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()
            local bindersData = {

            }
            if not BinderUtils.addBindersToTable(self, bindersData) then return end

            return true
        end,
        keepTrying=function()
            return self.RootModel.Parent
        end,
    })
    return ok
end

function BlockMoveSequenceC:Destroy()
    self._maid:Destroy()
end

return BlockMoveSequenceC