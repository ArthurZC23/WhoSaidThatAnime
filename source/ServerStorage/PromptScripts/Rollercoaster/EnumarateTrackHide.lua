local Coaster = workspace.Wps.ChiBat

for _, child in ipairs(Coaster:GetChildren()) do
    local gui = child:FindFirstChild("RollercoasterNumber")
    if gui then
        gui:Destroy()
    end
    child.Transparency = 1
    child.CanCollide = false
    child.CastShadow = false
    child.Anchored = true
    child.CanTouch = false
    child.CanQuery = false
end
