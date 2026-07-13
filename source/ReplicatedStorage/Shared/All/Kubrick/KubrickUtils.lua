local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Promise = require(ReplicatedStorage.MegaPack.Promise.Promise)

local module = {}

function module.groupKeyframesByTime(tracks)
    local keyframeDataByTime = {}
    for _, track in ipairs(tracks) do
        local keyframes = track.keyframes
        for _, kf in ipairs(keyframes) do
            if not keyframeDataByTime[tostring(kf.time_)] then
                keyframeDataByTime[tostring(kf.time_)] = {}
            end
            table.insert(keyframeDataByTime[tostring(kf.time_)], {kf=kf, object=track.object})
        end
    end
    return keyframeDataByTime
end

function module.runKeyframes(keyframeDataByTime, timeScale)
    local promises = {}
    for timeStr, kfData in pairs(keyframeDataByTime) do
        local t = tonumber(timeStr)/timeScale
        local prom = Promise.delay(t)
            :andThen(
                function ()
                    for _, data in ipairs(kfData) do
                        data.kf.method(data.object, data.kf:getArgsTuple())
                    end
                end
            )
        table.insert(promises, prom)
    end
    return promises
end

return module