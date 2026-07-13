local RunService = game:GetService("RunService")
local module = {}

module = {}

module.testSpawnAllTime = true
-- module.testSpawnOneTime = true
-- module.startScreen = true

module.combat = {
    showHitDetector = true,
}
module.gameConfig = {}
module.gameConfig = {
    -- blockSurf = true,
    killerBlockSpeed = 128,
    -- monsterKillOnFirstTouch = true,
    -- disableKillerBlockDamage = true,
    -- blockAutoKillerBlockSpawn = true,
    killerBlockSpawnInterval = 6,
    -- monsterSpawnId = "20",
    -- monsterSpeed = 128,

    -- monsterRushEventTimer = 10,

    -- speedOfferDelay = 12,
    -- initSpeedOfferDelay = 4,

    -- toolDuration = 6,

    blockStarterPack = true,
    -- blockAdminEvent = true,
    -- flashEventInterval = 10 * 60,
    -- flashEventRealWait = 1,
    -- flashEventSkipEventData = true,

    muteScream = true,

}

module.gameEvents = {
    -- intermissionTime = 10,
    -- intermissionTime = 2 * 60,
    -- gameEventDuartion = 1,
}

module.skipStartTutorial = true

module.friends = {
    allFriends = true,
}

module.noMusic = true

module.group = {
    areFakePlayersInGroup = true,
    mockRole = {
        ["925418276"] = "Owner",
        -- ["925418276"] = "Guest",
        ["-1"] = "Admin",
        ["-2"] = "Member",
    },
}

module.isUserPremium = true

module.gps = {
    -- useMockGps = true
    -- giveGpsForFreeOnPurchase = true,
    hasGps = {
        -- ["1675726965"] = {},
    },
}

module.camera = {
    ignoreCameraLock = false,
}

module.platform = {
    -- platform = "Console",
}

module.cases = {
    -- debugWithMultipleOpens = true,
}

module.waitFor = {
    -- alwaysUseDefault = true,
}

if not RunService:IsStudio() then
    module.combat = nil
    module.freeSpawn = false
    -- module.startScreen = true

    module.gps = {}

    module.gameConfig = {}
    module.gameEvents = {}

    module.skipStartTutorial = nil
    module.noMusic = nil
end

return module