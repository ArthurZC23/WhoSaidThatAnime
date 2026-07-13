local EditInstance = {}
EditInstance.__index = EditInstance
EditInstance.className = "EditInstance"
EditInstance.TAG_NAME = EditInstance.className

function EditInstance.new(inst)
    task.defer(function()
        inst:Destroy()
    end)

    return
end

function EditInstance:Destroy()

end

return EditInstance