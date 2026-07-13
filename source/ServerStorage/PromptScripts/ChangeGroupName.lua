local namesData = {
    {
		oldNames = {"Blue Yacht Studio"},
        newName = "Shampoo Games"
    },
    {
		oldNames = {"BlueYachtStudio"},
		newName = "ShampooGames"
    },
}

for _, desc in ipairs(game:GetDescendants()) do
    if not (desc:IsA("TextLabel") or desc:IsA("TextButton")) then continue end
    for _, data in ipairs(namesData) do
        for _, oldN in ipairs(data.oldNames) do
            local text = desc.Text
            desc.Text = string.gsub(text, oldN, data.newName)
        end
    end
end