local RuntimeDelete = {}
RuntimeDelete.__index = RuntimeDelete
RuntimeDelete.TAG_NAME = "RuntimeDelete"

function RuntimeDelete.new(inst)
    task.defer(function()
        inst:Destroy()
    end)
end

function RuntimeDelete:Destroy()

end

return RuntimeDelete