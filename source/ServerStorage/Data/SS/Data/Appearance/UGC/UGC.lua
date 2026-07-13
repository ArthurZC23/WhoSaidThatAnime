local module = {
    _serverOnly = true,
}

module.ugc = {}

-- -- German Shep waist side
-- module.ugc["1"] = {
--     uri = "14756796379",
-- }

-- -- Chi waist side
-- module.ugc["2"] = {
--     uri = "14783574934",
-- }

-- -- Cavalier King Charles Spaniel waist side
-- module.ugc["3"] = {
--     uri = "14840705013",
-- }

-- -- -- Blue Heeler waist side
-- -- module.ugc["4"] = {
-- --     uri = "14938135008",
-- -- }

-- -- Chi Bat back
-- module.ugc["5"] = {
--     uri = "15016355474",
-- }

-- -- Chi Mummy waist side
-- module.ugc["6"] = {
--     uri = "15040415080",
-- }

-- -- Wolf Head Hat
-- module.ugc["7"] = {
--     uri = "15082030743",
-- }

-- -- Wolf Ears Hat
-- module.ugc["8"] = {
--     uri = "15082026257",
-- }

local validationSet = {}
for id, data in pairs(module.ugc) do
    if validationSet[data.uri] ~= nil then
        warn(("Asset %s is repeated."):format(data.uri))
    end
    validationSet[data.uri] = true
end

return module