local module = {}
module.idData = {
    -- ["EXP-5736435834342342780"] = {
    --     name = S.VipSub
    -- },
}

module.nameData = {}

for id, data in pairs(module.idData) do
    data.id = id
    module.nameData[data.name] = data
end

return module