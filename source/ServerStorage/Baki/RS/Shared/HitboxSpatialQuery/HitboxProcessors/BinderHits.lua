local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, {"Sherlocks", "Shared", "Mod"}))
local Maid = Mod:find({"Maid"})
local Set = Mod:find({"DataStructures", "Set"})
local SignalE = Mod:find({"Signal", "Event"})
local Functional = Mod:find({"Functional"})
local BinderUtils = Mod:find({"Binder", "Utils"})

local BinderHits = {}
BinderHits.__index = BinderHits
BinderHits.className = "BinderHits"

function BinderHits.new(hitboxObj, binder)
    local self = {
        hitboxObj = hitboxObj,
        binder = binder,
        _maid = Maid.new(),
        hits = Set.new(),
    }
    setmetatable(self, BinderHits)

    self.signal = self._maid:Add(SignalE.new())

    return self
end

function BinderHits:processQuery(previousResult, newResult, acc)
    self.hits = Functional.filter(newResult, function(hitCandidate)
        local obj = BinderUtils.findFirstAncestor(self.binder, hitCandidate)
        return obj ~= nil
    end)
    self.signal:Fire(self)
end

function BinderHits:Connect(cb)
    self.signal:Connect(cb)
end

function BinderHits:Destroy()
    self._maid:Destroy()
end

return BinderHits