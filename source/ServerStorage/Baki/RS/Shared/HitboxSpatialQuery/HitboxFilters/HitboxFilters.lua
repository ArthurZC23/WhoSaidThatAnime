local module = {}

function module.getMoreAligned(parts, ref)
    local moreAligned
    local bestDot = -math.huge
    for _, p in ipairs(parts) do
        local bCf = p:GetPivot()
        local delta = (ref.Position - bCf.Position).Unit
        local dot = delta:Dot(ref.CFrame.LookVector)
        if dot > bestDot then
            bestDot = dot
            moreAligned = p
        end
    end
    return moreAligned
end

return module