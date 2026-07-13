local Items = workspace.Studio.Items

for i, item in ipairs(Items:GetChildren()) do
    for _, child in ipairs(item.Model:GetChildren()) do
        child.CanCollide = false
        child.CanTouch = false
        child.CanQuery = false
        child.Anchored = false
        child.CastShadow = false
    end
end



