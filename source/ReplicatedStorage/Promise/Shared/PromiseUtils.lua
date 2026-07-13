local RootF = script:FindFirstAncestor("Shared")
local Promise = require(RootF:WaitForChild("Promise"))

local module = {}

function module.getCanceledPromise()
    local promise = Promise.defer(function() end)
    promise:cancel()
    print(promise:getStatus())
    return promise
end

function module.retryGenerator(times, cd)
    return function(callback, ...)
        assert(type(callback) == "function", "Parameter #1 to Promise.retry must be a function")
        assert(type(times) == "number", "Parameter #2 to Promise.retry must be a number")

        local args, length = {...}, select("#", ...)

        return Promise.resolve(callback(...)):catch(function(...)
            if times > 0 then
                task.wait(cd)
                return Promise.retry(callback, times - 1, unpack(args, 1, length))
            else
                return Promise.reject(...)
            end
        end)
    end
end

return module