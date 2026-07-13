local module = {}

module.idData = {}

module.idData["1"] = {
    name = "patrol",
    npcType = "patrol",
    tags = {},
}

module.idData["2"] = {
    name = "ugcDummy",
    npcType = "ugcDummy",
    tags = {},
}

module.idData["3"] = {
    name = "ShopGear_1Seller",
    viewName = "Noob",
    npcType = "shopNpc",
    tags = {},
}

module.idData["4"] = {
    name = "NpcShopMutatorItems_1",
    viewName = "Noob",
    npcType = "shopNpc",
    tags = {},
}

module.nameData = {}

for id, data in pairs(module.idData) do
    data.id = id

    data.ui = data.ui or {}
    data.ui.cameraProps = data.ui.cameraProps or {}
    data.ui.cameraProps.upperPart = data.ui.cameraProps.upperPart or {
        CameraAngles = Vector3.new(0, 0, 0),
        CameraPosition = Vector3.new(0, 0, -1),
        CameraPositionOffset = Vector3.new(0, 1, -3),
    }

    module.nameData[data.name] = data
end

return module