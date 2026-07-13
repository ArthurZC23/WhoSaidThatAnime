local ServerStorage = game:GetService("ServerStorage")

local Functional = require(ServerStorage.MegaPack.SS.Functional.RS.Shared.Functional)

local RootF = workspace.Studio.Pets.Prompt

local function weld(obj)
	local prev
	local parts = Functional.filter(obj:GetDescendants(), function(p)
		return
			p:IsA("BasePart") or
			p:IsA("MeshPart") or
			p:IsA("UnionOperation")
	end)
	for _, p in ipairs(parts) do
		if prev then
			local _weld = Instance.new("WeldConstraint")
			_weld.Part0 = prev
			_weld.Part1 = p
			_weld.Parent = prev
		end
		prev = p
	end
end

local function unweld(obj)
	for _, desc in ipairs(obj:GetDescendants()) do
        if desc:IsA("WeldConstraint") then
            desc:Destroy()
            continue
        end
        if not desc:IsA("BasePart") then continue end
        for _, joint in ipairs(desc:GetJoints()) do
            joint:Destroy()
        end
	end
end

for _, inst in ipairs(RootF:GetChildren()) do
    unweld(inst)
end

for _, PetEggF in ipairs(RootF:GetChildren()) do
    for _, EvolTypeF in ipairs(PetEggF:GetChildren()) do
		for _, PetModel in ipairs(EvolTypeF:GetChildren()) do
			weld(PetModel)
            for _, desc in ipairs(PetModel:GetDescendants()) do
                if not desc:IsA("BasePart") then continue end
                desc.Massless = true
                desc.CanCollide = false
                desc.CanTouch = false
                desc.CanQuery = false
            end
		end
	end
end

