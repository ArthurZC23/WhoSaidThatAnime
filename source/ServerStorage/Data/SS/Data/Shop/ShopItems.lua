local module = {}

module.idData = {
    ["1"] = {
        name = "SpeedCoil",
        viewName = "Speed Coil",
        description = "OP Speed!",
        price = 5e3,
        toolType = "Coil",
        toolId = "1",

    },
    ["2"] = {
        name = "Gravity Coil",
        viewName = "Graivty Coil",
        description = "Jump Over the Worm!",
        price = 5e3,
        toolType = "Coil",
        toolId = "2",
    },
    -- ["3"] = {
    --     name = "Trap",
    --     viewName = "Trap",
    --     description = "Set Traps for others players!😈 ",
    --     price = 10e3,
    -- },
    -- ["4"] = {
    --     name = "GiantPotion",
    --     viewName = "Giant Potion",
    --     description = "Giant is not hurt by the worm and can fling other players!",
    --     price = 15e3,
    -- },
    -- ["5"] = {
    --     name = "RainbowCarpet",
    --     viewName = "Rainbow Carpet",
    --     description = "Fly!",
    --     price = nil,
    -- },
    -- ["6"] = {
    --     name = "Taser",
    --     viewName = "Taser",
    --     description = "Stun Players!",
    --     price = 15e3,
    -- },
    -- ["7"] = {
    --     name = "FriendRope",
    --     viewName = "Friend Rope",
    --     description = "Attach yourself to other player!",
    --     price = 10e3,
    -- },
    -- ["8"] = {
    --     name = "HealPotion",
    --     viewName = "Heal Potion",
    --     description = "Heal from damage!",
    --     price = 1e3,
    -- },
    -- ["9"] = {
    --     name = "WormRider",
    --     viewName = "Worm Rider",
    --     description = "Ride the Worm!",
    --     price = 50e3,
    -- },
    -- ["10"] = {
    --     name = "WormSlayer",
    --     viewName = "Worm Slayer",
    --     description = "Kill the Worm!",
    --     price = 1e6,
    -- },
    -- ["11"] = {
    --     name = "ForceField",
    --     viewName = "Force Field",
    --     description = "Invencible!",
    --     price = 5e2,
    -- },
    -- ["12"] = {
    --     name = "Flag",
    --     viewName = "Flag",
    --     description = "Put your mark on the map! (It stays on the map for 10 min even after you leave)",
    --     price = 50e3,
    -- },
}

module.nameData = {}

for id, data in pairs(module.idData) do
    data.id = id
    data.toolScope = "BasicTools"
    module.nameData[data.name] = data
    if not data.vpf then
        data.vpf = {}
        if data.toolType == "Slap" then
            data.vpf.CameraAngles = data.vpf.CameraAngles or Vector3.new(0, 0, 0.25 * math.pi)
            data.vpf.CameraPosition = data.vpf.CameraPosition or Vector3.new(-4, 0, 0)
            data.vpf.CameraPositionOffset = data.vpf.CameraPositionOffset or Vector3.new(0, 0, -1)
        elseif data.toolType == "Coil" then
            data.vpf.CameraAngles = data.vpf.CameraAngles or Vector3.new(0, 0, 0)
            data.vpf.CameraPosition = data.vpf.CameraPosition or Vector3.new(-2.5, 0, 0)
            data.vpf.CameraPositionOffset = data.vpf.CameraPositionOffset or Vector3.new(0, 0, 0)
        elseif data.toolType == "Trap" then
            data.vpf.CameraAngles = data.vpf.CameraAngles or Vector3.new(0, 0, 0)
            data.vpf.CameraPosition = data.vpf.CameraPosition or Vector3.new(0, 0, -2.4)
            data.vpf.CameraPositionOffset = data.vpf.CameraPositionOffset or Vector3.new(0, 0, 0)
        end
    end
end

return module