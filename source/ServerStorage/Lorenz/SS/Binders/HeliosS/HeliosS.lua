local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Data = Mod:find({"Data", "Data"})
local SingletonsManager = Mod:find({"Singleton", "Manager"})


local HeliosS = {}
HeliosS.__index = HeliosS
HeliosS.className = "Helios"
HeliosS.TAG_NAME = HeliosS.className

function HeliosS.new()
    local self = {
        _maid = Maid.new(),
    }
    setmetatable(self, HeliosS)

    self:setLighting()
    -- self:startTimePassage()
    return self
end

local TableUtils = Mod:find({"Table", "Utils"})
function HeliosS:setLighting()
    local lightConfigName = "default"
    if Data.Engine.Engine.disableLights then lightConfigName = "Engine" end

    local LightingData = Data.Lighting.Lighting.nameData[lightConfigName]
    TableUtils.setInstance(Lighting, LightingData.props.Lighting)
    for _, inst in ipairs(Lighting:GetChildren()) do
        if LightingData.props[inst.Name] then
            TableUtils.setInstance(inst, LightingData.props[inst.Name])

        end
    end
    local skyName = LightingData.props.Sky
    if skyName then
        local Sky = self._maid:Add2(ServerStorage.Assets.Lighting.Skys[skyName]:Clone(), "Sky")
        Sky.Parent = Lighting
    end
    for i, desc in ipairs(workspace:GetDescendants()) do
        if not desc:IsA("Light") then continue end
        if desc:GetAttribute("LightDisabledStudio") then
            desc:SetAttribute("LightDisabledStudio", nil)
            desc.Enabled = true
        end
    end
end

-- Put on client if activate again
-- function HeliosS:startTimePassage()
--     local minutesAfterMidnight = LorenzData.startTimeInMin
--     Lighting:SetMinutesAfterMidnight(minutesAfterMidnight)
--     FastSpawn(function ()
--         while true do
--             Cronos.wait(LorenzData.realTimeStepInSeconds)
--             minutesAfterMidnight = (minutesAfterMidnight + LorenzData.robloxTimeStepInMinutes) % LorenzData.minutesInADay
--             workspace:SetAttribute("TimeOfDay", minutesAfterMidnight)
--         end
--     end)
-- end

function HeliosS:Destroy()
    self._maid:Destroy()
end

SingletonsManager.addSingleton(HeliosS.className, HeliosS.new())

return HeliosS