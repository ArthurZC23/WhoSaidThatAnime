local Coaster = workspace.Wps.ChiBat

for _, child in ipairs(Coaster:GetChildren()) do
    local gui = child:FindFirstChild("RollercoasterNumber")
    if gui then
        gui:Destroy()
    end
    child.Transparency = 0
end
