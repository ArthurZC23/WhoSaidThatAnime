local RootF = workspace.Studio.Collectables.Collectables

for _, Head in ipairs(RootF:GetChildren()) do
    if not Head:IsA("Model") then continue end
    for _, HeadPiece in ipairs(Head.Model:GetChildren()) do
        if HeadPiece.Name == "Head" then continue end
        local Pp = HeadPiece.PrimaryPart
        for i, PrevAttach in ipairs(Pp:GetChildren()) do
            if not PrevAttach:IsA("Attachment") then continue end
            PrevAttach:Destroy()
        end

        local Attachment = Instance.new("Attachment")
        Attachment.Name = HeadPiece.Name
        Attachment.Parent = Pp
    end
end