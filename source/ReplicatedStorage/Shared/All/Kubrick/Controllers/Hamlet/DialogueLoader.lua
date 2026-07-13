local RootFolder = script.Parent
local Dialogue = require(RootFolder.Dialogue)

local module = {}

function module.load(dialoguesData)
    local dialogues = {}
    for _, data in ipairs(dialoguesData) do
        local dialogueObj = Dialogue.new(data.text, data.props, data.kwargs)
        table.insert(dialogues, dialogueObj)
    end
    return dialogues
end

return module