print("\n\n\n")

local RootF = workspace.Studio.Collectables.Collectables

for _, Head in ipairs(RootF:GetChildren()) do
    if not Head:IsA("Model") then continue end
    local HeadHeadPiece = Head.Model.Head
    local HeadPart = HeadHeadPiece.Head
    for _, child in ipairs(HeadHeadPiece.Head:GetChildren()) do
        if not child:IsA("Attachment") then continue end
        if not Head.Model:FindFirstChild(child.Name) then continue end
        child:Destroy()
    end
    for _, HeadPiece in ipairs(Head.Model:GetChildren()) do
        if HeadPiece == HeadHeadPiece then continue end
        local Pp = HeadPiece.PrimaryPart
        local Attachment = Pp[HeadPiece.Name]

        local HeadAttachment = Instance.new("Attachment")
        HeadAttachment.Name = HeadPiece.Name
        HeadAttachment.Parent = HeadPart

        task.delay(1, function()
            HeadAttachment.WorldCFrame = Attachment.WorldCFrame
        end)
    end
end