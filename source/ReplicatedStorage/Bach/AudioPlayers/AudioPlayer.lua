local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local TableUtils = Mod:find({"Table", "Utils"})

local Ap = {}
Ap.className = "AudioPlauer"
Ap.__index = Ap

function Ap:play(sound, kwargs)
	kwargs = kwargs or {}
    local soundProps = kwargs.soundProps or {}
    TableUtils.setInstance(sound, soundProps)
    sound:Play()
end

function Ap:pause(sound, kwargs)
    kwargs = kwargs or {}
    local soundProps = kwargs.soundProps or {}
    TableUtils.setInstance(sound, soundProps)
    sound:Pause()
end

function Ap:resume(sound, kwargs)
    kwargs = kwargs or {}
    local soundProps = kwargs.soundProps or {}
    TableUtils.setInstance(sound, soundProps)
    sound:Resume()
end

function Ap:stop(sound, kwargs)
    kwargs = kwargs or {}
    local soundProps = kwargs.soundProps or {}
    TableUtils.setInstance(sound, soundProps)
    sound:Stop()
end

return Ap