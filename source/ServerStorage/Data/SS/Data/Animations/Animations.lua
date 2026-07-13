local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local TableUtils = Mod:find({"Table", "Utils"})

local Assets = ReplicatedStorage.Assets
local Animations = Assets.Animations

local module = {
    CoreR6 = {
        Default = Animations.CoreR6.Default,
    },
    CoreR15 = {
        Default = Animations.CoreR15.Default,
    },
    R15 = {
        Actions = {
            Grab = Animations.R15.Actions["113430791092152"],
            Steal = Animations.R15.Actions["73640825647983"],
            Surf = Animations.R15.Actions["95443476021562"],
            LieOnBoard = Animations.R15.Actions["135022934657856"],
            SpinOnBoard = Animations.R15.Actions["112164531843719"],
        },
        Emotes = {
        },
        Tools = {
            Hold = Animations.R15.Tools["90562411649791"],
            Swing = Animations.R15.Tools["139587820943325"],
            SitAction = Animations.R15.Tools["126337867909058"],
        },
    },
}

-- if RunService:IsStudio() then
--     local animSet = {}
--     local anims = TableUtils.getDesc(module)
--     for i, animation in ipairs(anims) do
--         if animSet[animation] then warn(("Animation %s is repeating."):format(animation:GetFullName())) end
--         animSet[animation] = true
--     end
-- end

module.animationsById = {}
for _, desc in ipairs(Animations:GetDescendants()) do
    if not desc:IsA("Animation") then continue end
    module.animationsById[desc.AnimationId] = desc
end

return module