local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local localPlayer = Players.LocalPlayer

local Bach = require(ReplicatedStorage.Bach.Bach)
local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Data = Mod:find({"Data", "Data"})

local soundtracks = workspace.Audio.Soundtracks.Default:GetChildren()

local gameSoundtrack = workspace:GetAttribute("Soundtrack")
localPlayer:SetAttribute("Soundtrack", gameSoundtrack)
if Data.Engine.Engine.noMusic then return end
Bach:play(
    soundtracks[Random.new():NextInteger(1, #soundtracks)],
    Bach.SoundTypes.Soundtrack,
    {soundtrackType = gameSoundtrack}
)