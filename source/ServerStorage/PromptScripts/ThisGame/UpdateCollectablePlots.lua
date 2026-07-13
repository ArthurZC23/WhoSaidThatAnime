local ServerStorage = game:GetService("ServerStorage")

local BasesData = require(ServerStorage.Data.SS.Data.Bases.Bases:Clone())

local CollectablesF = workspace.Studio.Bases.Base.Base.Floors.F1.Collectables.Collectables
local CollectableProto = CollectablesF.Collectable_1

for i = 2, BasesData.maxNumPositions do
    local Collectable = CollectablesF[("Collectable_%s"):format(tostring(i))]
    local OldModel = Collectable.Model
    local OldSkeleton = Collectable.Skeleton
    local NewModel = CollectableProto.Model:Clone()
    local NewSkeleton = CollectableProto.Skeleton:Clone()
    NewModel:PivotTo(OldModel:GetPivot())
    NewSkeleton:PivotTo(OldSkeleton:GetPivot())
    NewModel.Parent = Collectable
    NewSkeleton.Parent = Collectable
    OldModel:Destroy()
    OldSkeleton:Destroy()
end