local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local S = Data.Strings.Strings
local PlayerNetwork = Mod:find({"Network", "PlayerNetwork"})
local SharedSherlock = Mod:find({"Sherlocks", "Shared"})
local GaiaServer = Mod:find({"Gaia", "Server"})
local TableUtils = Mod:find({"Table", "Utils"})
local BinderUtils = Mod:find({"Binder", "Utils"})
local Cronos = Mod:find({"Cronos", "Cronos"})
local WaitFor = Mod:find({"WaitFor", "WaitFor"})
local Promise = Mod:find({"Promise", "Promise"})

local binderGameState = SharedSherlock:find({"Binders", "getBinder"}, {tag="GameState"})
local gameState = SharedSherlock:find({"Binders", "waitForGameToBind"}, {binder=binderGameState, inst=game})

local PlayerThumbnailsS = {}
PlayerThumbnailsS.__index = PlayerThumbnailsS
PlayerThumbnailsS.className = "PlayerThumbnails"
PlayerThumbnailsS.TAG_NAME = PlayerThumbnailsS.className

function PlayerThumbnailsS.new(player)
    local self = {
        _maid = Maid.new(),
        player = player,
    }
    setmetatable(self, PlayerThumbnailsS)

    if not self:getFields() then return end

    self:getPlayerThumbnails()

    return self
end

function PlayerThumbnailsS:getPlayerThumbnails()
    self._maid:Add2(Promise.try(function()
        local thumbs = {}
        do
            local thumb = Players:GetUserThumbnailAsync(
                self.player.UserId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size352x352
            )
            thumbs["HS352"] = thumb
        end
        return thumbs
    end)
    :andThen(function(thumbs)
        self._maid:Add2(function()
            local allThumbs = gameState:get(S.Session, "PlayerThumbnails").thumbs
            allThumbs[self.player.Name] = nil
            do
                local action = {
                    name = "setThumbnails",
                    thumbs = allThumbs,
                }
                gameState:set(S.Session, "PlayerThumbnails", action)
            end
        end)
        local allThumbs = gameState:get(S.Session, "PlayerThumbnails").thumbs
        allThumbs[self.player.Name] = thumbs
        do
            local action = {
                name = "setThumbnails",
                thumbs = allThumbs,
            }
            gameState:set(S.Session, "PlayerThumbnails", action)
        end
    end))
end

function PlayerThumbnailsS:getFields()
    local ok = SharedSherlock:find({"WaitFor", "Val"}, {
        getter=function()


            local bindersData = {
                {"PlayerState", self.player},
            }
            if not BinderUtils.addBindersToTable(self, bindersData, {_debug = nil}) then return end

            return true
        end,
        keepTrying=function()
            return self.player.Parent
        end,
    })
    return ok
end

function PlayerThumbnailsS:Destroy()
    self._maid:Destroy()
end

return PlayerThumbnailsS