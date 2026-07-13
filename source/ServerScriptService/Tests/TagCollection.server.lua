-- local CollectionService = game:GetService("CollectionService")
-- local RunService = game:GetService("RunService")

-- if not RunService:IsStudio() then return end

-- local TAG = "_Tag"
-- local event = CollectionService:GetInstanceAddedSignal(TAG)

-- task.wait(5)

-- event:Connect(function(inst)
--     print("[Server] Add tag to", inst:GetFullName())
-- end)

-- print("[Server] Test")
-- local part = workspace.Studio.BaseParts.APart:Clone()

-- -- Doesn't print
-- -- CollectionService:AddTag(part, TAG)

-- task.wait(1)

-- CollectionService:AddTag(part, TAG)
-- part.Parent = workspace.Tmp

-- task.defer(function()
--     task.defer(function()
--         part.Parent = nil
--     end)
-- end)
