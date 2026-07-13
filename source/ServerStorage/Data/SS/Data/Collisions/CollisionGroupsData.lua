local module = {}

module.names = {
    ["Player"] = "Player",
    ["Npc"] = "Npc",
    ["CharCollision"] = "CharCollision",
    ["HitDetector"] = "HitDetector",
    ["Collectable"] = "Collectable",
    ["CollectableCollision"] = "CollectableCollision",
    ["NoCollision"] = "NoCollision",
    ["Regions"] = "Regions",
    ["Default"] = "Default",
}

module.canGroupCollide = {
    {"Player", "Default", true},
    {"Player", "Player", false},
    {"Player", "Npc", false},
    {"Player", "CharCollision", true},
    {"Player", "HitDetector", false},
    {"Player", "Collectable", false},
    {"Player", "CollectableCollision", false},
    {"Player", "NoCollision", false},
    {"Player", "Regions", false},

    {"Npc", "Default", true},
    {"Npc", "Npc", false},
    {"Npc", "CharCollision", true},
    {"Player", "HitDetector", false},
    {"Npc", "Collectable", false},
    {"Npc", "CollectableCollision", false},
    {"Npc", "NoCollision", false},
    {"Npc", "Regions", false},

    {"CharCollision", "Default", false},
    {"CharCollision", "CharCollision", false},
    {"CharCollision", "Collectable", false},
    {"Player", "HitDetector", false},
    {"CharCollision", "CollectableCollision", false},
    {"CharCollision", "NoCollision", false},
    {"CharCollision", "Regions", false},

    {"HitDetector", "Default", false},
    {"HitDetector", "HitDetector", true},
    {"HitDetector", "Collectable", false},
    {"HitDetector", "CollectableCollision", false},
    {"HitDetector", "NoCollision", false},
    {"HitDetector", "Regions", false},


    {"Collectable", "Default", true},
    {"Collectable", "Collectable", false},
    {"Collectable", "CollectableCollision", true},
    {"Collectable", "NoCollision", false},
    {"Collectable", "Regions", false},

    {"CollectableCollision", "Default", false},
    {"CollectableCollision", "CollectableCollision", false},
    {"Collectable", "NoCollision", false},
    {"Collectable", "Regions", false},

    {"NoCollision", "Default", false},
    {"NoCollision", "NoCollision", false},
    {"NoCollision", "Regions", false},

    {"Regions", "Default", false},
    {"Regions", "Regions", true},
}

return module