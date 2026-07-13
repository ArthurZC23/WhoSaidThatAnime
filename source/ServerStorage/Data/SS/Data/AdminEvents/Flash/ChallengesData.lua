local RunService = game:GetService("RunService")

local module = {
    ["1"] = {
        playerTags = {},
        charTags = {"CharTeleportAdmEvent", "CharAppleFlashAdmEvent"},
        deviceTags = {"AppleFlashAdmEvent"},
    },
    ["2"] = {
        playerTags = {},
        charTags = {"CharTeleportAdmEvent", },
        deviceTags = {"MonsterChaseAdmEvent"},
    },
    ["3"] = {
        playerTags = {},
        charTags = {"CharTeleportAdmEvent", "CharWeaponAdmEvent", },
        deviceTags = {"BossAdmEvent"},
    },
}

return module